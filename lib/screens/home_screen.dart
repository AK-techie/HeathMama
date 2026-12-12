import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';

import '../providers/health_provider.dart';
import '../widgets/dashboard_card.dart';
import 'records_screen.dart';
import 'appointments_screen.dart';
import 'add_record_screen.dart';
import 'profile_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatelessWidget {
  final String email;

  const HomeScreen({
    super.key,
    required this.email,
  });

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const LoginScreen();
    }

    return ChangeNotifierProvider(
      key: ValueKey(user.uid),
      create: (_) => HealthProvider(user.uid),
      child: DashboardScreen(email: email),
    );
  }
}

class DashboardScreen extends StatefulWidget {
  final String email;

  const DashboardScreen({
    super.key,
    required this.email,
  });

  @override
  State<DashboardScreen> createState() =>
      _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int selectedIndex = 0;

  Future<void> logout() async {
    try {
      await FirebaseAuth.instance.signOut();

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => const LoginScreen(),
        ),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to log out'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final health = context.watch<HealthProvider>();

    final records = health.records;
    final appointments = health.appointments;

    final screens = [
      buildDashboard(health),

      RecordsScreen(
        records: records,
        onAdd: health.addRecord,
        onEdit: (index, record) {
          health.updateRecord(
            records[index]['id']!,
            record,
          );
        },
        onDelete: (index) {
          health.deleteRecord(
            records[index]['id']!,
          );
        },
      ),

      AppointmentsScreen(
        appointments: appointments,
        onAdd: health.addAppointment,
        onEdit: (index, appointment) {
          health.updateAppointment(
            appointments[index]['id']!,
            appointment,
          );
        },
        onDelete: (index) {
          health.deleteAppointment(
            appointments[index]['id']!,
          );
        },
      ),

      ProfileScreen(
        email: widget.email,
        recordCount: records.length,
        appointmentCount: appointments.length,
        onLogout: logout,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('HeathMama'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),

      body: Column(
        children: [
          if (health.isLoading)
            const LinearProgressIndicator(),

          if (health.errorMessage != null)
            Padding(
              padding: const EdgeInsets.all(10),
              child: Text(
                health.errorMessage!,
                style: const TextStyle(color: Colors.red),
              ),
            ),

          Expanded(
            child: screens[selectedIndex],
          ),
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
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.medical_services),
            label: 'Records',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today),
            label: 'Appointments',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget buildDashboard(HealthProvider health) {
    final name =
        FirebaseAuth.instance.currentUser?.displayName;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Welcome, ${name ?? 'User'}',
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 10),

        const Text(
          'Manage your health information',
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey,
          ),
        ),

        const SizedBox(height: 15),

        Row(
          children: [
            Icon(
              health.syncStatus == 'Synced'
                  ? Icons.cloud_done
                  : Icons.cloud_sync,
              color: health.errorMessage != null
                  ? Colors.red
                  : Colors.teal,
            ),

            const SizedBox(width: 8),

            Text(health.syncStatus),
          ],
        ),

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
              MaterialPageRoute(
                builder: (context) =>
                    const AddRecordScreen(),
              ),
            );

            if (mounted && result is Map<String, String>) {
              health.addRecord(result);
            }
          },
        ),

        DashboardCard(
          title: 'Appointments',
          subtitle:
              '${health.appointments.length} appointments',
          icon: Icons.calendar_today,
          onTap: () {
            setState(() {
              selectedIndex = 2;
            });
          },
        ),

        DashboardCard(
          title: 'My Profile',
          subtitle: 'View your account information',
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