import 'package:material_ui/material_ui.dart';

import '../models/timeline_entry.dart';
import '../screens/report_viewer_screen.dart';

class TimelineCard extends StatelessWidget {
  final TimelineEntry entry;
  final bool isLast;

  const TimelineCard({super.key, required this.entry, required this.isLast});

  String _formattedDate(BuildContext context) {
    final date = entry.date;
    if (date == null) return 'Date unavailable';

    final day = '${date.day}/${date.month}/${date.year}';
    if (!entry.isAppointment) return day;

    final time = TimeOfDay.fromDateTime(date).format(context);
    return '$day • $time';
  }

  Widget _buildDetails(BuildContext context) {
    final data = entry.data;
    final title = entry.isAppointment
        ? data['doctor'] ?? 'Appointment'
        : data['title'] ?? 'Health record';
    final category = data['category'] ?? '';
    final hospital = data['hospital'] ?? '';
    final description =
        (entry.isAppointment ? data['reason'] : data['notes']) ?? '';
    final fileName = data['attachmentName'] ?? '';
    final fileData = data['attachmentData'] ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _formattedDate(context),
          style: TextStyle(
            color: Colors.teal.shade800,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        if (category.isNotEmpty) Text('Category: $category'),
        if (hospital.isNotEmpty) Text(hospital),
        if (description.isNotEmpty) Text(description),
        if (fileName.isNotEmpty && fileData.isNotEmpty)
          TextButton.icon(
            icon: Icon(
              fileName.toLowerCase().endsWith('.pdf')
                  ? Icons.picture_as_pdf
                  : Icons.image,
            ),
            label: const Text('View Report'),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ReportViewerScreen(
                    fileName: fileName,
                    fileData: fileData,
                  ),
                ),
              );
            },
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        if (!isLast)
          PositionedDirectional(
            start: 19,
            top: 20,
            bottom: 0,
            width: 2,
            child: ColoredBox(color: Colors.teal.shade200),
          ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: Colors.teal,
              child: Icon(
                entry.isAppointment
                    ? Icons.calendar_today
                    : Icons.medical_services,
                semanticLabel: entry.isAppointment
                    ? 'Appointment'
                    : 'Health record',
                color: Colors.white,
                size: 21,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Card(
                margin: const EdgeInsets.only(bottom: 16),
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.teal.shade100),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: _buildDetails(context),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
