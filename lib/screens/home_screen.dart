import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/health_provider.dart';
import '../widgets/dashboard_card.dart';
import '../widgets/health_storage_status.dart';
import 'health_timeline_screen.dart';
import 'records_screen.dart';
import 'appointments_screen.dart';
import 'add_record_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final health = context.watch<HealthProvider>();

    if (!health.isReady) {
      return Scaffold(
        body: Center(
          child: health.isLoading
              ? const CircularProgressIndicator()
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(health.errorMessage ?? 'Unable to open local data'),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: health.load,
                      child: const Text('Try again'),
                    ),
                  ],
                ),
        ),
      );
    }

    final records = health.records;
    final appointments = health.appointments;

    final screens = [
      buildDashboard(health),

      RecordsScreen(
        records: records,
        onAdd: health.addRecord,
        onEdit: (index, record) {
          health.updateRecord(records[index]['id']!, record);
        },
        onDelete: (index) {
          health.deleteRecord(records[index]['id']!);
        },
      ),

      AppointmentsScreen(
        appointments: appointments,
        onAdd: health.addAppointment,
        onEdit: (index, appointment) {
          health.updateAppointment(appointments[index]['id']!, appointment);
        },
        onDelete: (index) {
          health.deleteAppointment(appointments[index]['id']!);
        },
      ),

      ProfileScreen(
        recordCount: records.length,
        appointmentCount: appointments.length,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('HealthMama'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),

      body: Column(
        children: [
          if (health.errorMessage != null)
            Padding(
              padding: const EdgeInsets.all(10),
              child: Text(
                health.errorMessage!,
                style: const TextStyle(color: Colors.red),
              ),
            ),

          Expanded(child: screens[selectedIndex]),
        ],
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        selectedItemColor: Colors.teal,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,

        onTap: (index) {
          setState(() {
            selectedIndex = index;
          });
        },

        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
            icon: Icon(Icons.medical_services),
            label: 'Records',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today),
            label: 'Appointments',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  Widget buildDashboard(HealthProvider health) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Welcome',
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
        ),

        const SizedBox(height: 10),

        const Text(
          'Manage your health information',
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),

        const SizedBox(height: 15),

        const HealthStorageStatus(),

        const SizedBox(height: 20),

        DashboardCard(
          title: 'Health Records',
          subtitle: '${health.records.length} saved records',
          icon: Icons.medical_services,
          onTap: () {
            setState(() {
              selectedIndex = 1;
            });
          },
        ),

        DashboardCard(
          title: 'Add Health Record',
          subtitle: 'Create a new medical record',
          icon: Icons.add_circle,
          onTap: () async {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AddRecordScreen()),
            );

            if (mounted && result is Map<String, String>) {
              health.addRecord(result);
            }
          },
        ),

        DashboardCard(
          title: 'Appointments',
          subtitle: '${health.appointments.length} appointments',
          icon: Icons.calendar_today,
          onTap: () {
            setState(() {
              selectedIndex = 2;
            });
          },
        ),

        DashboardCard(
          title: 'Health Timeline',
          subtitle: 'View records and appointments by date',
          icon: Icons.timeline,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const HealthTimelineScreen(),
              ),
            );
          },
        ),

        DashboardCard(
          title: 'My Profile',
          subtitle: 'View your health summary',
          icon: Icons.person,
          onTap: () {
            setState(() {
              selectedIndex = 3;
            });
          },
        ),
      ],
    );
  }
}
