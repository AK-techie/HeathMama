import 'package:flutter/material.dart';

class AddRecordScreen extends StatefulWidget {
  final Map<String, String>? record;

const AddRecordScreen({
  super.key,
  this.record,
});

  @override
  State<AddRecordScreen> createState() =>
      _AddRecordScreenState();
}

class _AddRecordScreenState extends State<AddRecordScreen> {
  final formKey = GlobalKey<FormState>();

  String title = '';
  String category = '';
  String notes = '';

  DateTime date = DateTime.now();
  @override
void initState() {
  super.initState();

  if (widget.record != null) {
    final parts = widget.record!['date']!.split('/');

    date = DateTime(
      int.parse(parts[2]),
      int.parse(parts[1]),
      int.parse(parts[0]),
    );
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
  widget.record == null
      ? 'Add Health Record'
      : 'Edit Health Record',
),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Form(
          key: formKey,

          child: Column(
            children: [
              TextFormField(
                initialValue: widget.record?['title'],
                decoration: const InputDecoration(
                  labelText: 'Record Title',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter record title';
                  }
                  return null;
                },
                onSaved: (value) => title = value!.trim(),
              ),

              const SizedBox(height: 20),

              TextFormField(
                initialValue: widget.record?['category'],
                decoration: const InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter category';
                  }
                  return null;
                },
                onSaved: (value) => category = value!.trim(),
              ),

              const SizedBox(height: 20),

              TextFormField(
                initialValue: widget.record?['notes'],
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Medical Notes',
                  border: OutlineInputBorder(),
                ),
                onSaved: (value) => notes = value ?? '',
              ),

              const SizedBox(height: 20),

              ListTile(
                leading: const Icon(Icons.calendar_today),
                title: Text(
                  '${date.day}/${date.month}/${date.year}',
                ),
                onTap: () async {
                  final selectedDate = await showDatePicker(
                    context: context,
                    initialDate: date,
                    firstDate: DateTime(1900),
                    lastDate: DateTime.now(),
                  );

                  if (selectedDate != null && mounted) {
                    setState(() {
                      date = selectedDate;
                    });
                  }
                },
              ),

              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: () {
                  if (formKey.currentState!.validate()) {
                    formKey.currentState!.save();

                    Navigator.pop(context, {
                      'title': title,
                      'category': category,
                      'notes': notes,
                      'date':
                          '${date.day}/${date.month}/${date.year}',
                    });
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: const Text('Save Record'),
              ),
            ],
          ),
        ),
      ),  
    );
  }
}
