import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import '../data/health_cloud.dart';
import '../data/local_store.dart';

class HealthProvider extends ChangeNotifier {
  HealthProvider({
    this.directory,
    this.factory,
    this.cloud,
    this.autoSync = true,
  });

  final String? directory;
  final DatabaseFactory? factory;
  final HealthCloud? cloud;
  final bool autoSync;
  final _store = LocalStore();
  Map<String, HealthItem> _items = {};
  final conflicts = <String, HealthItem>{};
  Future<void> _writes = Future.value();
  late final Future<void> closed;
  Timer? _retry;
  bool _disposed = false;
  bool _retryNeeded = false;
  bool syncing = false;
  String? syncError;
  DateTime? lastSync;
  bool get usesSqlite => _store.usesSqlite;
  int get pending => _items.values.where((item) => item.pending).length;

  List<Map<String, String>> records = [];
  List<Map<String, String>> appointments = [];
  bool isReady = false;
  bool isLoading = false;
  String? errorMessage;

  String get storageStatus {
    if (errorMessage != null) return 'Storage error';
    if (isLoading) return 'Loading data';
    if (cloud == null) return 'Saved on this device';
    if (conflicts.isNotEmpty) return 'Sync conflict · Review in Profile';
    if (syncing) return 'Syncing · $pending pending';
    if (syncError != null) return '$syncError · $pending pending';
    if (pending > 0) return 'Saved locally · $pending pending';
    return lastSync == null ? 'Saved on this device' : 'Synced with Firebase';
  }

  Future<void> load() async {
    if (isLoading || isReady) return;
    isLoading = true;
    errorMessage = null;
    _refresh();
    try {
      _items = await _store.open(directory, factory);
      _rebuild();
      isReady = true;
    } catch (_) {
      errorMessage = 'Unable to open health data on this device';
    } finally {
      isLoading = false;
      _refresh();
    }
    if (isReady && autoSync && cloud != null && !_disposed) {
      _retry = Timer.periodic(const Duration(seconds: 30), (_) {
        if (syncError != null || pending > conflicts.length) unawaited(sync());
      });
      unawaited(sync());
    }
  }

  void _rebuild() {
    List<Map<String, String>> entries(String kind) => [
      for (final item in _items.values)
        if (item.kind == kind && item.data != null)
          {...item.data!, 'id': item.id},
    ];
    records = entries('records');
    appointments = entries('appointments');
  }

  // Serialize only local work. Network calls never block dashboard edits.
  Future<void> _queue(Future<void> Function() action) {
    final result = _writes.then((_) => action());
    _writes = result.catchError((Object _) {});
    return result;
  }

  Future<void> _save(HealthItem item) async {
    await _store.save(item);
    _items[item.key] = item;
    _rebuild();
    _refresh();
  }

  Future<void> _edit(String kind, String? id, Map<String, String>? data) async {
    try {
      await _queue(() async {
        final old = _items['$kind/$id'];
        if (id != null && old?.data == null) {
          throw StateError('Entry no longer exists');
        }
        errorMessage = null;
        await _save(
          HealthItem(
            kind,
            id ?? newId(),
            data == null ? null : ({...?old?.data, ...data}..remove('id')),
            base: old?.base,
          ),
        );
      });
      if (autoSync) unawaited(sync());
    } catch (_) {
      errorMessage = 'Unable to save changes on this device';
      _refresh();
    }
  }

  Future<void> addRecord(Map<String, String> data) =>
      _edit('records', null, data);
  Future<void> updateRecord(String id, Map<String, String> data) =>
      _edit('records', id, data);
  Future<void> deleteRecord(String id) => _edit('records', id, null);
  Future<void> addAppointment(Map<String, String> data) =>
      _edit('appointments', null, data);
  Future<void> updateAppointment(String id, Map<String, String> data) =>
      _edit('appointments', id, data);
  Future<void> deleteAppointment(String id) => _edit('appointments', id, null);

  Future<void> sync() async {
    final remote = cloud;
    if (!isReady || remote == null || _disposed) return;
    if (syncing) {
      _retryNeeded = true;
      return;
    }
    syncing = true;
    syncError = null;
    _refresh();
    const limit = Duration(seconds: 20);
    try {
      final uid = await remote.connect().timeout(limit);
      if (_disposed) return;
      await _queue(() => _store.bind(uid));
      if (_store.owner != uid) {
        syncError = 'Sync paused · Account changed';
        return;
      }
      final changes = _items.values.where((i) => i.pending).toList();
      for (final sent in changes) {
        if (_disposed) return;
        if (conflicts.containsKey(sent.key)) continue;
        try {
          final result = await remote.push(sent).timeout(limit);
          if (_disposed) return;
          await _queue(() async {
            final current = _items[sent.key]!;
            if (result.revision == sent.revision) {
              // An edit made during upload stays pending.
              await _save(current.withBase(sent.revision));
            } else {
              conflicts[sent.key] = result;
            }
          });
        } on TimeoutException {
          rethrow;
        } catch (_) {
          syncError = 'Sync failed';
        }
      }
      if (lastSync == null || changes.isEmpty || conflicts.isNotEmpty) {
        final incoming = await remote.fetch().timeout(limit);
        if (_disposed) return;
        await _queue(() async {
          for (final item in incoming) {
            final current = _items[item.key];
            if (current?.pending == true) {
              if (conflicts.containsKey(item.key)) conflicts[item.key] = item;
            } else if (current?.revision != item.revision) {
              await _save(item);
            }
          }
        });
      }
      if (syncError == null && conflicts.isEmpty) lastSync = DateTime.now();
    } catch (_) {
      syncError = 'Offline or sync failed';
    } finally {
      syncing = false;
      _refresh();
      if (_retryNeeded && syncError == null) unawaited(sync());
      _retryNeeded = false;
    }
  }

  HealthItem localVersion(String key) => _items[key]!;

  Future<void> resolve(String key, {required bool useDevice}) async {
    if (syncing) return;
    try {
      await _queue(() async {
        final remote = conflicts[key]!;
        final local = _items[key]!;
        await _save(
          useDevice
              ? HealthItem(
                  local.kind,
                  local.id,
                  local.data,
                  base: remote.revision,
                )
              : remote,
        );
        conflicts.remove(key);
        errorMessage = null;
        _refresh();
      });
      if (autoSync) unawaited(sync());
    } catch (_) {
      errorMessage = 'Unable to save changes on this device';
      _refresh();
    }
  }

  void _refresh() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _retry?.cancel();
    closed = _writes.then((_) => _store.close());
    super.dispose();
  }
}
