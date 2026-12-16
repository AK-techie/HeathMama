import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

const collections = ['records', 'appointments'];
final _random = Random.secure();
String newId() =>
    base64Url.encode(List.generate(18, (_) => _random.nextInt(256)));

class HealthItem {
  final String kind, id, revision;
  final String? base;
  final Map<String, String>? data;

  HealthItem(this.kind, this.id, this.data, {this.base, String? revision})
    : revision = revision ?? newId();

  String get key => '$kind/$id';
  bool get pending => base != revision;

  HealthItem withBase(String version) =>
      HealthItem(kind, id, data, base: version, revision: revision);

  // A null payload marks a deletion without retaining the report.
  Map<String, dynamic> toJson() => {'revision': revision, 'data': data};

  factory HealthItem.read(String key, Map json, {bool remote = false}) {
    final parts = key.split('/');
    final String revision = json['revision'];
    if (parts.length != 2 ||
        !collections.contains(parts.first) ||
        !json.containsKey('data')) {
      throw const FormatException('Invalid health entry');
    }
    return HealthItem(
      parts.first,
      parts.last,
      json['data'] == null ? null : Map<String, String>.from(json['data']),
      base: remote ? revision : json['base'],
      revision: revision,
    );
  }
}

class LocalStore {
  Database? _db;
  Box<String>? _box;
  String? owner;
  bool get usesSqlite => _db != null;

  Future<Map<String, HealthItem>> open(
    String? directory,
    DatabaseFactory? factory,
  ) async {
    final path = kIsWeb
        ? null
        : directory ?? (await getApplicationSupportDirectory()).path;
    final Map<String, String> rows;
    if (factory != null ||
        (!kIsWeb &&
            directory == null &&
            defaultTargetPlatform == TargetPlatform.android)) {
      final db = _db = await (factory ?? databaseFactory).openDatabase(
        '$path/health.db',
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: (db, _) => db.execute(
            'CREATE TABLE items (key TEXT PRIMARY KEY, value TEXT NOT NULL)',
          ),
        ),
      );
      rows = {
        for (final row in await db.query('items'))
          row['key'] as String: row['value'] as String,
      };
    } else {
      final box = _box = await Hive.openBox<String>(
        'health_offline',
        path: path,
      );
      rows = box.toMap().cast<String, String>();
    }
    owner = rows['owner'];
    final items = {
      for (final row in rows.entries)
        if (row.key.contains('/'))
          row.key: HealthItem.read(row.key, jsonDecode(row.value)),
    };
    if (!rows.containsKey('imported')) {
      for (final kind in collections) {
        final old = await Hive.openBox<Map>(
          kind == 'records' ? 'health_records' : kind,
          path: path,
        );
        for (final entry in old.toMap().entries) {
          final item = HealthItem(
            kind,
            'local_${entry.key}',
            Map<String, String>.from(entry.value)..remove('id'),
          );
          if (!items.containsKey(item.key)) {
            await save(item);
            items[item.key] = item;
          }
        }
      }
      await _put('imported', '1');
    }
    return items;
  }

  Future<void> bind(String uid) async {
    if (owner == null) {
      await _put('owner', uid);
      owner = uid;
    }
  }

  Future<void> save(HealthItem item) =>
      _put(item.key, jsonEncode({...item.toJson(), 'base': item.base}));

  Future<void> _put(String key, String value) async {
    if (_db == null) {
      await _box!.put(key, value);
    } else {
      await _db!.insert('items', {
        'key': key,
        'value': value,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
  }

  Future<void> close() async => _db?.close();
}
