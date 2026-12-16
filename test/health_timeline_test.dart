import 'package:flutter_test/flutter_test.dart';
import 'package:healthmama/models/timeline_entry.dart';
import 'package:healthmama/providers/health_provider.dart';
import 'package:healthmama/screens/health_timeline_screen.dart';
import 'package:healthmama/screens/home_screen.dart';
import 'package:healthmama/screens/report_viewer_screen.dart';
import 'package:healthmama/widgets/timeline_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class _TestHealth extends HealthProvider {
  void refresh() => notifyListeners();
}

void main() {
  late _TestHealth health;

  setUp(() {
    health = _TestHealth()..isReady = true;
    addTearDown(health.dispose);
  });

  Widget app(Widget screen) => ChangeNotifierProvider<HealthProvider>.value(
    value: health,
    child: MaterialApp(home: screen),
  );

  test('sorts both date formats by day and time, with unknown dates last', () {
    final entries = [
      TimelineEntry.record({'date': '31/12/2024'}),
      TimelineEntry.appointment({'date': '2025-01-02T09:30:00.000'}),
      TimelineEntry.record({'date': '31/2/2025'}),
      TimelineEntry.record({'date': '2/1/2025'}),
      TimelineEntry.appointment({'date': '2025-01-02T16:00:00.000'}),
      TimelineEntry.appointment({}),
    ]..sort(TimelineEntry.newestFirst);

    expect(entries.map((entry) => entry.date), [
      DateTime(2025, 1, 2, 16),
      DateTime(2025, 1, 2, 9, 30),
      DateTime(2025, 1, 2),
      DateTime(2024, 12, 31),
      null,
      null,
    ]);
  });

  testWidgets('dashboard opens a live timeline with all three filters', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    health.records = [
      {'title': 'Older record', 'date': '9/2/2025'},
      {
        'title': 'Latest record',
        'date': '1/3/2025',
        'category': 'Test category',
      },
    ];
    health.appointments = [
      {
        'doctor': 'Test doctor',
        'hospital': 'Example clinic',
        'reason': 'Example visit',
        'date': '2025-02-15T09:30:00.000',
      },
    ];
    await tester.pumpWidget(app(const HomeScreen()));
    await tester.ensureVisible(find.text('Health Timeline'));
    await tester.tap(find.text('Health Timeline'));
    await tester.pumpAndSettle();

    List<String?> titles() => tester
        .widgetList<TimelineCard>(find.byType(TimelineCard))
        .map((card) => card.entry.data['title'] ?? card.entry.data['doctor'])
        .toList();

    expect(titles(), ['Latest record', 'Test doctor', 'Older record']);
    expect(health.records.first['title'], 'Older record');
    expect(find.text('Category: Test category'), findsOneWidget);
    expect(find.text('Example clinic'), findsOneWidget);
    expect(find.text('Example visit'), findsOneWidget);
    expect(find.textContaining('15/2/2025'), findsOneWidget);
    expect(find.textContaining('9:30'), findsOneWidget);
    expect(find.byIcon(Icons.calendar_today), findsOneWidget);
    expect(find.byIcon(Icons.medical_services), findsNWidgets(2));

    await tester.tap(find.text('Records'));
    await tester.pumpAndSettle();
    expect(titles(), ['Latest record', 'Older record']);
    await tester.tap(find.text('Appointments'));
    await tester.pumpAndSettle();
    expect(titles(), ['Test doctor']);

    health.appointments = [];
    health.refresh();
    await tester.pump();
    expect(find.text('Saved on this device'), findsOneWidget);
    expect(find.text('No appointments yet'), findsOneWidget);
    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    expect(titles(), ['Latest record', 'Older record']);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Saved on this device'), findsOneWidget);
  });

  testWidgets('handles loading, empty, local data and error states', (
    tester,
  ) async {
    health.isLoading = true;
    await tester.pumpWidget(app(const HealthTimelineScreen()));
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.text('No records or appointments yet'), findsNothing);

    health.isLoading = false;
    health.refresh();
    await tester.pump();
    expect(find.text('No records or appointments yet'), findsOneWidget);

    health.records = [
      {'title': 'Local record', 'date': 'unknown'},
    ];
    health.refresh();
    await tester.pump();
    expect(find.text('Saved on this device'), findsOneWidget);
    expect(find.text('Date unavailable'), findsOneWidget);
    expect(find.text('View Report'), findsNothing);

    health.errorMessage = 'Unable to save changes on this device';
    health.refresh();
    await tester.pump();
    expect(find.text('Storage error'), findsOneWidget);
    expect(find.text('Unable to save changes on this device'), findsOneWidget);
    expect(find.text('Local record'), findsOneWidget);
  });

  testWidgets('opens an image and handles a damaged PDF in the report viewer', (
    tester,
  ) async {
    const png =
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=';
    health.records = [
      {
        'date': '1/5/2025',
        'attachmentName': 'sample.png',
        'attachmentData': png,
      },
      {
        'date': '1/4/2025',
        'attachmentName': 'sample.pdf',
        'attachmentData': '!!',
      },
    ];
    await tester.pumpWidget(app(const HealthTimelineScreen()));
    await tester.tap(find.byIcon(Icons.image));
    await tester.pumpAndSettle();
    final viewer = tester.widget<ReportViewerScreen>(
      find.byType(ReportViewerScreen),
    );
    expect(viewer.fileName, 'sample.png');
    expect(viewer.fileData, png);
    expect(find.byType(InteractiveViewer), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.picture_as_pdf));
    await tester.pumpAndSettle();
    expect(find.text('sample.pdf'), findsOneWidget);
    expect(find.text('Unable to open report'), findsOneWidget);
  });
}
