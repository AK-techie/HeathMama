import 'dart:io';
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:healthmama/data/health_cloud.dart';
import 'package:healthmama/data/local_store.dart';
import 'package:healthmama/providers/health_provider.dart';

class TestCloud implements HealthCloud {
  String uid = 'anonymous';
  bool offline = true;
  bool loseReply = false;
  Completer<void>? delay;
  final docs = <String, HealthItem>{};

  @override
  Future<String> connect() async {
    if (offline) throw StateError('Offline');
    return uid;
  }

  @override
  Future<List<HealthItem>> fetch() async => docs.values.toList();

  @override
  Future<HealthItem> push(HealthItem item) async {
    final prior = docs[item.key];
    if (prior != null && prior.revision != item.base) return prior;
    final saved = docs[item.key] = item.withBase(item.revision);
    if (loseReply) throw StateError('Disconnected');
    await delay?.future;
    return saved;
  }
}

void main() {
  sqfliteFfiInit();
  late Directory dir;
  late TestCloud server;
  late HealthProvider health;
  Future<void> open() async {
    health = HealthProvider(
      directory: dir.path,
      factory: databaseFactoryFfi,
      cloud: server,
      autoSync: false,
    );
    await health.load();
    expect(health.isReady, isTrue);
    expect(health.usesSqlite, isTrue);
  }

  Future<void> close() async {
    health.dispose();
    await health.closed;
    await Hive.close();
  }

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('health_offline_');
    server = TestCloud();
  });
  tearDown(() async {
    await close();
    await dir.delete(recursive: true);
  });

  test(
    'SQLite preserves offline changes, reports and deletions across retries',
    () async {
      final old = await Hive.openBox<Map>('health_records', path: dir.path);
      await old.add({'title': 'Sample', 'attachmentData': 'JVBERi0xLjQ='});
      await open();
      final id = health.records.single['id']!;
      await health.updateRecord(id, {'title': 'Sample edit'});
      await health.addAppointment({'doctor': 'Dr Example'});
      await health.sync();
      expect(health.syncError, isNotNull);
      expect(health.pending, 2);
      await close();
      await open();
      expect(health.records.single['attachmentData'], 'JVBERi0xLjQ=');
      expect(health.records.single['title'], 'Sample edit');
      server.offline = false;
      server.loseReply = true;
      await health.sync();
      expect(health.pending, 2);
      server.loseReply = false;
      await health.sync();
      expect(health.pending, 0);
      expect(server.docs.length, 2);
      await health.deleteRecord(id);
      await close();
      await open();
      expect(health.records, isEmpty);
      expect(health.pending, 1);
      await health.sync();
      expect(server.docs['records/$id']!.data, isNull);
      expect(health.pending, 0);
      server.uid = 'different';
      await health.deleteAppointment(health.appointments.single['id']!);
      await health.sync();
      expect(health.pending, 1);
      expect(server.docs.values.where((d) => d.data != null).length, 1);
    },
  );

  test(
    'concurrent changes require a choice and edits during upload survive',
    () async {
      await open();
      server.offline = false;
      await health.addRecord({'title': 'Sample'});
      final id = health.records.single['id']!;
      final key = 'records/$id';
      server.delay = Completer();
      final syncing = health.sync();
      while (server.docs.isEmpty) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      await health.updateRecord(id, {'title': 'Updated'});
      server.delay!.complete();
      await syncing;
      expect(health.pending, 1);
      await health.sync();
      expect(server.docs[key]!.data!['title'], 'Updated');
      server.docs[key] = HealthItem(
        'records',
        id,
        {'title': 'Remote'},
        base: 'a',
        revision: 'a',
      );
      await health.deleteRecord(id);
      await health.sync();
      expect(health.conflicts.keys, [key]);
      await health.resolve(key, useDevice: false);
      expect(health.records.single['title'], 'Remote');
      await health.updateRecord(id, {'title': 'Local'});
      server.docs[key] = HealthItem(
        'records',
        id,
        null,
        base: 'b',
        revision: 'b',
      );
      await health.sync();
      await health.resolve(key, useDevice: true);
      await health.sync();
      expect(server.docs[key]!.data!['title'], 'Local');
      expect(health.pending, 0);
    },
  );
}
