import 'package:flutter/material.dart';
import 'add_record_screen.dart';

class RecordsScreen extends StatelessWidget {
  final List<Map<String, String>> records;
  final ValueChanged<Map<String, String>> onAdd;

  const RecordsScreen({
    super.key,
    required this.records,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Health Records',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          const Text('Manage your medical history'),

          const SizedBox(height: 20),

          Expanded(
            child: records.isEmpty
                ? const Center(
                    child: Text('No health records yet'),
                  )
                : ListView.builder(
                    itemCount: records.length,
                    itemBuilder: (context, index) {
                      final record = records[index];

                      return Card(
                        child: ListTile(
                          leading: const Icon(
                            Icons.medical_services,
                            color: Colors.teal,
                          ),
                          title: Text(record['title']!),
                          subtitle: Text(
                            '${record['category']}\n'
                            '${record['date']}\n'
                            '${record['notes']}',
                          ),
                        ),
                      );
                    },
                  ),
          ),

          ElevatedButton.icon(
            onPressed: () async {
              final record =
                  await Navigator.push<Map<String, String>>(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      const AddRecordScreen(),
                ),
              );

              if (record != null && context.mounted) {
                onAdd(record);
              }
            },
            icon: const Icon(Icons.add),
            label: const Text('Add Record'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.teal,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 50),
            ),
          ),
        ],
      ),
    );
  }
}