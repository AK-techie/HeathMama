import 'package:material_ui/material_ui.dart';

class AddAppointmentScreen extends StatefulWidget {
  final Map<String, String>? appointment;

  const AddAppointmentScreen({
    super.key,
    this.appointment,
  });

  @override
  State<AddAppointmentScreen> createState() =>
      _AddAppointmentScreenState();
}

class _AddAppointmentScreenState
    extends State<AddAppointmentScreen> {
  final formKey = GlobalKey<FormState>();

  String doctor = '';
  String hospital = '';
  String reason = '';

  DateTime date = DateTime.now();
  TimeOfDay time = TimeOfDay.now();

  @override
  void initState() {
    super.initState();

    if (widget.appointment != null) {
      final savedDate = DateTime.parse(
        widget.appointment!['date']!,
      );

      date = savedDate;
      time = TimeOfDay.fromDateTime(savedDate);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.appointment == null
              ? 'Add Appointment'
              : 'Edit Appointment',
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
                initialValue: widget.appointment?['doctor'],
                decoration: const InputDecoration(
                  labelText: 'Doctor Name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter doctor name';
                  }
                  return null;
                },
                onSaved: (value) => doctor = value!.trim(),
              ),

              const SizedBox(height: 20),

              TextFormField(
                initialValue: widget.appointment?['hospital'],
                decoration: const InputDecoration(
                  labelText: 'Hospital / Clinic',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter hospital name';
                  }
                  return null;
                },
                onSaved: (value) => hospital = value!.trim(),
              ),

              const SizedBox(height: 20),

              TextFormField(
                initialValue: widget.appointment?['reason'],
                decoration: const InputDecoration(
                  labelText: 'Reason for Visit',
                  border: OutlineInputBorder(),
                ),
                onSaved: (value) => reason = value ?? '',
              ),

              const SizedBox(height: 20),

              ListTile(
                leading: const Icon(Icons.calendar_today),
                title: Text(
                  '${date.day}/${date.month}/${date.year}',
                ),
                onTap: () async {
                  final selected = await showDatePicker(
                    context: context,
                    initialDate: date,
                    firstDate: DateTime(1900),
                    lastDate: DateTime(2100),
                  );

                  if (selected != null && mounted) {
                    setState(() {
                      date = selected;
                    });
                  }
                },
              ),

              ListTile(
                leading: const Icon(Icons.access_time),
                title: Text(time.format(context)),
                onTap: () async {
                  final selected = await showTimePicker(
                    context: context,
                    initialTime: time,
                  );

                  if (selected != null && mounted) {
                    setState(() {
                      time = selected;
                    });
                  }
                },
              ),

              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: () {
                  if (formKey.currentState!.validate()) {
                    formKey.currentState!.save();

                    final appointmentDate = DateTime(
                      date.year,
                      date.month,
                      date.day,
                      time.hour,
                      time.minute,
                    );

                    Navigator.pop(context, {
                      'doctor': doctor,
                      'hospital': hospital,
                      'reason': reason,
                      'date': appointmentDate.toIso8601String(),
                    });
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: Text(
                  widget.appointment == null
                      ? 'Save Appointment'
                      : 'Update Appointment',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}