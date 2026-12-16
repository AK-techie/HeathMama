import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:healthmama/providers/health_provider.dart';
import 'package:hive_ce/hive_ce.dart';

void main() {
  test(
    'local changes and reports survive closing and reopening storage',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'healthmama_test_',
      );
      addTearDown(() async {
        await Hive.close();
        await directory.delete(recursive: true);
      });

      Future<HealthProvider> open() async {
        final health = HealthProvider(directory: directory.path);
        await health.load();
        expect(health.isReady, isTrue);
        expect(health.errorMessage, isNull);
        return health;
      }

      var health = await open();
      expect(health.records, isEmpty);
      expect(health.appointments, isEmpty);
      await health.addRecord({
        'title': 'Example record',
        'date': '7/5/2025',
        'attachmentName': 'example.pdf',
        'attachmentData': 'JVBERi0xLjQ=',
      });
      await health.addAppointment({
        'doctor': 'Example doctor',
        'date': '2025-05-08T10:00:00.000',
      });
      final record = health.records.single;
      final visit = health.appointments.single;
      await Future.wait([
        health.updateRecord(record['id']!, {'title': 'Edited'}),
        health.updateAppointment(visit['id']!, {'reason': 'Review'}),
      ]);
      health.dispose();
      await Hive.close();

      health = await open();
      expect(health.records.single, {...record, 'title': 'Edited'});
      expect(health.appointments.single, {...visit, 'reason': 'Review'});
      await health.deleteRecord(record['id']!);
      await health.updateRecord(record['id']!, {'title': 'Deleted'});
      expect(health.errorMessage, isNotNull);
      expect(health.records, isEmpty);
      await health.deleteAppointment(visit['id']!);
      expect(health.errorMessage, isNull);
      health.dispose();
      await Hive.close();

      health = await open();
      expect(health.records, isEmpty);
      expect(health.appointments, isEmpty);
      health.dispose();
    },
  );
}
