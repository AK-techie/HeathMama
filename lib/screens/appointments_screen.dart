import 'package:material_ui/material_ui.dart';
import 'add_appointment_screen.dart';

class AppointmentsScreen extends StatelessWidget {
  final List<Map<String, String>> appointments;

  final ValueChanged<Map<String, String>> onAdd;
  final void Function(int, Map<String, String>) onEdit;
  final ValueChanged<int> onDelete;

  const AppointmentsScreen({
    super.key,
    required this.appointments,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Appointments',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          const Text('Manage your medical visits'),

          const SizedBox(height: 20),

          Expanded(
            child: appointments.isEmpty
                ? const Center(
                    child: Text('No appointments yet'),
                  )
                : ListView.builder(
                    itemCount: appointments.length,
                    itemBuilder: (context, index) {
                      final appointment = appointments[index];

                      final date = DateTime.parse(
                        appointment['date']!,
                      );

                      final time = TimeOfDay.fromDateTime(date)
                          .format(context);

                      return Card(
                        child: ListTile(
                          leading: const Icon(
                            Icons.calendar_today,
                            color: Colors.teal,
                          ),
                          title: Text(appointment['doctor']!),
                          subtitle: Text(
                            '${appointment['hospital']}\n'
                            '${date.day}/${date.month}/${date.year}\n'
                            '$time\n'
                            '${appointment['reason']}',
                          ),

                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(
                                  Icons.edit,
                                  color: Colors.teal,
                                ),
                                onPressed: () async {
                                  final updated =
                                      await Navigator.push<
                                          Map<String, String>>(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          AddAppointmentScreen(
                                        appointment: appointment,
                                      ),
                                    ),
                                  );

                                  if (updated != null &&
                                      context.mounted) {
                                    onEdit(index, updated);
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
                                    builder: (context) =>
                                        AlertDialog(
                                      title: const Text(
                                        'Delete Appointment',
                                      ),
                                      content: const Text(
                                        'Delete this appointment?',
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(
                                                  context, false),
                                          child:
                                              const Text('Cancel'),
                                        ),
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(
                                                  context, true),
                                          child:
                                              const Text('Delete'),
                                        ),
                                      ],
                                    ),
                                  );

                                  if (confirm == true &&
                                      context.mounted) {
                                    onDelete(index);
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),

          ElevatedButton.icon(
            onPressed: () async {
              final appointment =
                  await Navigator.push<Map<String, String>>(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      const AddAppointmentScreen(),
                ),
              );

              if (appointment != null && context.mounted) {
                onAdd(appointment);
              }
            },
            icon: const Icon(Icons.add),
            label: const Text('Add Appointment'),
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