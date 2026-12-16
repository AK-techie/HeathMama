import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/timeline_entry.dart';
import '../providers/health_provider.dart';
import '../widgets/health_storage_status.dart';
import '../widgets/timeline_card.dart';

enum _TimelineFilter {
  all('All', 'No records or appointments yet'),
  records('Records', 'No health records yet'),
  appointments('Appointments', 'No appointments yet');

  const _TimelineFilter(this.label, this.emptyMessage);

  final String label;
  final String emptyMessage;
}

class HealthTimelineScreen extends StatefulWidget {
  const HealthTimelineScreen({super.key});

  @override
  State<HealthTimelineScreen> createState() => _HealthTimelineScreenState();
}

class _HealthTimelineScreenState extends State<HealthTimelineScreen> {
  _TimelineFilter filter = _TimelineFilter.all;

  @override
  Widget build(BuildContext context) {
    final health = context.watch<HealthProvider>();
    final entries = [
      if (filter != _TimelineFilter.appointments)
        ...health.records.map(TimelineEntry.record),
      if (filter != _TimelineFilter.records)
        ...health.appointments.map(TimelineEntry.appointment),
    ]..sort(TimelineEntry.newestFirst);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Health Timeline'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (health.isLoading) const LinearProgressIndicator(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const HealthStorageStatus(),
                  if (health.errorMessage != null)
                    Text(
                      health.errorMessage!,
                      style: const TextStyle(color: Colors.red),
                    ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final option in _TimelineFilter.values)
                        ChoiceChip(
                          label: Text(option.label),
                          selected: filter == option,
                          showCheckmark: false,
                          selectedColor: Colors.teal.shade700,
                          backgroundColor: Colors.white,
                          labelStyle: TextStyle(
                            color: filter == option
                                ? Colors.white
                                : Colors.teal.shade800,
                          ),
                          onSelected: (_) => setState(() => filter = option),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            if (entries.isEmpty &&
                !health.isLoading &&
                health.errorMessage == null)
              Expanded(child: Center(child: Text(filter.emptyMessage)))
            else
              Expanded(
                child: ListView.builder(
                  key: ValueKey(filter),
                  padding: const EdgeInsets.all(16),
                  itemCount: entries.length,
                  itemBuilder: (context, index) => TimelineCard(
                    entry: entries[index],
                    isLast: index == entries.length - 1,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
