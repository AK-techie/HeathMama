import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:file_selector/file_selector.dart';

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

  final titleController = TextEditingController();
  final categoryController = TextEditingController();
  final notesController = TextEditingController();

  DateTime selectedDate = DateTime.now();

  String attachmentName = '';
  String attachmentData = '';
  bool selectingFile = false;

  @override
  void initState() {
    super.initState();

    final record = widget.record;

    if (record != null) {
      titleController.text = record['title'] ?? '';
      categoryController.text = record['category'] ?? '';
      notesController.text = record['notes'] ?? '';

      attachmentName = record['attachmentName'] ?? '';
      attachmentData = record['attachmentData'] ?? '';

      final parts = (record['date'] ?? '').split('/');

      if (parts.length == 3) {
        final day = int.tryParse(parts[0]);
        final month = int.tryParse(parts[1]);
        final year = int.tryParse(parts[2]);

        if (day != null && month != null && year != null) {
          selectedDate = DateTime(year, month, day);
        }
      }
    }
  }

  String get formattedDate =>
      '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}';

  Future<void> selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (mounted && date != null) {
      setState(() {
        selectedDate = date;
      });
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> selectAttachment() async {
    setState(() {
      selectingFile = true;
    });

    try {
      final file = await openFile(
        acceptedTypeGroups: const [
          XTypeGroup(
            label: 'Medical reports',
            extensions: ['pdf', 'jpg', 'jpeg', 'png'],
          ),
        ],
      );

      if (!mounted || file == null) return;

      final size = await file.length();

      if (!mounted) return;

      if (size > 500 * 1024) {
        showMessage('Please select a file below 500 KB');
        return;
      }

      final extension =
          file.name.split('.').last.toLowerCase();

      if (!['pdf', 'jpg', 'jpeg', 'png'].contains(extension)) {
        showMessage('Unsupported file type');
        return;
      }

      final bytes = await file.readAsBytes();

      if (!mounted) return;

      if (bytes.isEmpty || bytes.length > 500 * 1024) {
        showMessage('Invalid file size');
        return;
      }

      setState(() {
        attachmentName = file.name;
        attachmentData = base64Encode(bytes);
      });
    } catch (e) {
      if (mounted) {
        showMessage('Unable to select file');
      }
    } finally {
      if (mounted) {
        setState(() {
          selectingFile = false;
        });
      }
    }
  }

  void saveRecord() {
    if (!formKey.currentState!.validate()) return;

    Navigator.pop(context, {
      'title': titleController.text.trim(),
      'category': categoryController.text.trim(),
      'notes': notesController.text.trim(),
      'date': formattedDate,
      'attachmentName': attachmentName,
      'attachmentData': attachmentData,
    });
  }

  @override
  void dispose() {
    titleController.dispose();
    categoryController.dispose();
    notesController.dispose();
    super.dispose();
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
        padding: const EdgeInsets.all(24),

        child: Form(
          key: formKey,

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,

            children: [
              TextFormField(
                controller: titleController,
                maxLength: 100,
                decoration: const InputDecoration(
                  labelText: 'Record Title',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter a record title';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 15),

              TextFormField(
                controller: categoryController,
                maxLength: 80,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter a category';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 15),

              TextFormField(
                controller: notesController,
                maxLines: 4,
                maxLength: 2000,
                decoration: const InputDecoration(
                  labelText: 'Medical Notes',
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 15),

              OutlinedButton.icon(
                onPressed: selectDate,
                icon: const Icon(Icons.calendar_today),
                label: Text(formattedDate),
              ),

              const SizedBox(height: 25),

              const Text(
                'Medical Report',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              OutlinedButton.icon(
                onPressed: selectingFile
                    ? null
                    : selectAttachment,
                icon: const Icon(Icons.attach_file),
                label: Text(
                  attachmentName.isEmpty
                      ? 'Attach Medical Report'
                      : 'Replace Medical Report',
                ),
              ),

              const Text(
                'PDF, JPG or PNG - Maximum 500 KB',
                style: TextStyle(color: Colors.grey),
              ),

              if (attachmentName.isNotEmpty)
                Card(
                  child: ListTile(
                    leading: const Icon(
                      Icons.description,
                      color: Colors.teal,
                    ),

                    title: Text(attachmentName),

                    trailing: IconButton(
                      icon: const Icon(
                        Icons.close,
                        color: Colors.red,
                      ),
                      onPressed: () {
                        setState(() {
                          attachmentName = '';
                          attachmentData = '';
                        });
                      },
                    ),
                  ),
                ),

              const SizedBox(height: 25),

              ElevatedButton(
                onPressed: selectingFile ? null : saveRecord,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: const Text('Save Health Record'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}