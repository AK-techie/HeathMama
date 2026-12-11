import 'package:flutter/material.dart';

class RecordsScreen extends StatelessWidget {
  const RecordsScreen({super.key});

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

          const Card(
            child: ListTile(
              leading: Icon(
                Icons.medical_services,
                color: Colors.teal,
              ),
              title: Text('General Checkup'),
              subtitle: Text('10 December 2026'),
            ),
          ),

          const Card(
            child: ListTile(
              leading: Icon(
                Icons.description,
                color: Colors.teal,
              ),
              title: Text('Blood Test'),
              subtitle: Text('8 December 2026'),
            ),
          ),
        ],
      ),
    );
  }
}