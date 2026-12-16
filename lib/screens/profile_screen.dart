import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/health_provider.dart';
import '../data/local_store.dart';

class ProfileScreen extends StatelessWidget {
  final int recordCount;
  final int appointmentCount;

  const ProfileScreen({
    super.key,
    required this.recordCount,
    required this.appointmentCount,
  });

  @override
  Widget build(BuildContext context) {
    final health = context.watch<HealthProvider>();
    String describe(HealthItem item) {
      if (item.data == null) return 'Deleted';
      return item.data!.entries
          .where((e) => e.key != 'attachmentData' && e.value.isNotEmpty)
          .map((e) => e.value)
          .join(' · ');
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),

      child: Column(
        children: [
          const Text(
            'My Profile',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 25),

          const CircleAvatar(
            radius: 45,
            backgroundColor: Colors.teal,
            child: Icon(Icons.storage, size: 50, color: Colors.white),
          ),

          const SizedBox(height: 25),

          Card(
            child: ListTile(
              leading: const Icon(Icons.devices, color: Colors.teal),
              title: Text(
                health.usesSqlite ? 'SQLite on this device' : 'Local storage',
              ),
              subtitle: const Text(
                'Records, appointments and attachments are saved locally.',
              ),
            ),
          ),
          if (health.cloud != null) ...[
            Card(
              child: ListTile(
                leading: const Icon(Icons.cloud_sync, color: Colors.teal),
                title: const Text('Anonymous Firebase sync'),
                subtitle: Text(
                  [
                    health.storageStatus,
                    if (health.lastSync != null)
                      'Last sync: ${health.lastSync.toString().split('.').first}',
                    'Clearing app data can remove access to anonymous backups.',
                  ].join('\n'),
                ),
                trailing: IconButton(
                  tooltip: 'Sync now',
                  onPressed: health.syncing ? null : health.sync,
                  icon: const Icon(Icons.refresh),
                ),
              ),
            ),
            for (final conflict in health.conflicts.entries)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text(
                        'Choose which version to keep for ${conflict.value.kind}',
                      ),
                      Text(
                        'Device: ${describe(health.localVersion(conflict.key))}',
                      ),
                      Text('Cloud: ${describe(conflict.value)}'),
                      Wrap(
                        children: [
                          for (final device in [true, false])
                            TextButton(
                              onPressed: health.syncing
                                  ? null
                                  : () => health.resolve(
                                      conflict.key,
                                      useDevice: device,
                                    ),
                              child: Text(
                                device ? 'Keep device' : 'Keep cloud',
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ],
          Card(
            child: ListTile(
              leading: const Icon(Icons.medical_services, color: Colors.teal),
              title: const Text('Health Records'),
              trailing: Text('$recordCount'),
            ),
          ),

          Card(
            child: ListTile(
              leading: const Icon(Icons.calendar_today, color: Colors.teal),
              title: const Text('Appointments'),
              trailing: Text('$appointmentCount'),
            ),
          ),
        ],
      ),
    );
  }
}
