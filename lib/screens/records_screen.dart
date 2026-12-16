import 'package:material_ui/material_ui.dart';
import 'add_record_screen.dart';
import 'report_viewer_screen.dart';

class RecordsScreen extends StatelessWidget {
  final List<Map<String, String>> records;

  final void Function(Map<String, String>) onAdd;
  final void Function(int, Map<String, String>) onEdit;
  final void Function(int) onDelete;

  const RecordsScreen({
    super.key,
    required this.records,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: records.isEmpty
          ? const Center(
              child: Text('No health records available'),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(15),
              itemCount: records.length,

              itemBuilder: (context, index) {
                final record = records[index];

                final attachmentName =
                    record['attachmentName'] ?? '';

                final attachmentData =
                    record['attachmentData'] ?? '';

                return Card(
                  margin: const EdgeInsets.only(bottom: 15),

                  child: Padding(
                    padding: const EdgeInsets.all(15),

                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,

                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.medical_services,
                              color: Colors.teal,
                            ),

                            const SizedBox(width: 10),

                            Expanded(
                              child: Text(
                                record['title'] ?? '',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        Text(
                          'Category: ${record['category'] ?? ''}',
                        ),

                        Text(
                          'Date: ${record['date'] ?? ''}',
                        ),

                        const SizedBox(height: 8),

                        Text(record['notes'] ?? ''),

                        if (attachmentName.isNotEmpty &&
                            attachmentData.isNotEmpty)
                          TextButton.icon(
                            icon: const Icon(Icons.picture_as_pdf),
                            label: const Text('View Report'),

                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      ReportViewerScreen(
                                    fileName: attachmentName,
                                    fileData: attachmentData,
                                  ),
                                ),
                              );
                            },
                          ),

                        const Divider(),

                        Row(
                          mainAxisAlignment:
                              MainAxisAlignment.end,

                          children: [
                            IconButton(
                              icon: const Icon(
                                Icons.edit,
                                color: Colors.teal,
                              ),

                              onPressed: () async {
                                final result =
                                    await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        AddRecordScreen(
                                      record: record,
                                    ),
                                  ),
                                );

                                if (result is Map<String, String>) {
                                  onEdit(index, result);
                                }
                              },
                            ),

                            IconButton(
                              icon: const Icon(
                                Icons.delete,
                                color: Colors.red,
                              ),

                              onPressed: () async {
                                final confirm =
                                    await showDialog<bool>(
                                  context: context,

                                  builder: (context) {
                                    return AlertDialog(
                                      title:
                                          const Text('Delete Record'),

                                      content: const Text(
                                        'Are you sure you want to delete this record?',
                                      ),

                                      actions: [
                                        TextButton(
                                          onPressed: () {
                                            Navigator.pop(
                                              context,
                                              false,
                                            );
                                          },
                                          child: const Text('Cancel'),
                                        ),

                                        TextButton(
                                          onPressed: () {
                                            Navigator.pop(
                                              context,
                                              true,
                                            );
                                          },
                                          child: const Text('Delete'),
                                        ),
                                      ],
                                    );
                                  },
                                );

                                if (confirm == true) {
                                  onDelete(index);
                                }
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,

        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddRecordScreen(),
            ),
          );

          if (result is Map<String, String>) {
            onAdd(result);
          }
        },

        child: const Icon(Icons.add),
      ),
    );
  }
}