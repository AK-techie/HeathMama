import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:healthmama/main.dart';
import 'package:healthmama/providers/health_provider.dart';
import 'package:healthmama/data/health_cloud.dart';
import 'package:healthmama/data/local_store.dart';
import 'package:healthmama/screens/home_screen.dart';
import 'package:hive_ce/hive_ce.dart';

class RecoveringCloud implements HealthCloud {
  bool online = false;
  final uploaded = <String>{};
  @override
  Future<String> connect() async {
    if (!online) throw StateError('Offline');
    return 'sample';
  }

  @override
  Future<List<HealthItem>> fetch() async => [];
  @override
  Future<HealthItem> push(HealthItem item) async {
    uploaded.add(item.key);
    return item.withBase(item.revision);
  }
}

void main() {
  testWidgets('first launch offline retries automatically without a login', (
    tester,
  ) async {
    addTearDown(Hive.close);
    await Hive.openBox<String>('health_offline', bytes: Uint8List(0));
    await Hive.openBox<Map>('health_records', bytes: Uint8List(0));
    await Hive.openBox<Map>('appointments', bytes: Uint8List(0));
    final cloud = RecoveringCloud();
    final health = HealthProvider(directory: '.', cloud: cloud);
    await health.load();
    expect(health.isReady, isTrue);
    await health.addAppointment({'doctor': 'Example'});
    await tester.pump();
    expect(health.pending, 1);
    expect(health.syncError, isNotNull);
    cloud.online = true;
    await tester.pump(const Duration(seconds: 31));
    expect(health.pending, 0);
    expect(cloud.uploaded.length, 1);
    expect(health.syncError, isNull);
    health.dispose();
    await health.closed;
  });
  testWidgets('welcome leads to the dashboard and profile without login', (
    tester,
  ) async {
    addTearDown(Hive.close);
    await Hive.openBox<String>('health_offline', bytes: Uint8List(0));
    await Hive.openBox<Map>('health_records', bytes: Uint8List(0));
    await Hive.openBox<Map>('appointments', bytes: Uint8List(0));
    await tester.pumpWidget(const MyApp(storageDirectory: '.'));
    await tester.pumpAndSettle();

    expect(find.text('Hello Akshan'), findsOneWidget);
    expect(find.text('HealthMama'), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    expect(find.text('Get Started'), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Saved on this device'), findsOneWidget);
    expect(find.text('Health Records'), findsOneWidget);
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('My Profile'), findsOneWidget);
    expect(find.text('0'), findsNWidgets(2));
    expect(find.text('Logout'), findsNothing);
    expect(find.text('Email Address'), findsNothing);
  });
}
