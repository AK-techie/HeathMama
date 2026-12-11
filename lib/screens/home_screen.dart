import '../widgets/dashboard_card.dart';
import 'add_record_screen.dart';

import 'package:flutter/material.dart';

import 'appointments_screen.dart';
import 'login_screen.dart';
import 'profile_screen.dart';
import 'records_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.email});

  final String email;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;
  final List<Map<String, String>> records = [];
  List<Map<String, String>>? appointments = [];

  @override
  Widget build(BuildContext context) {
    // Hot reload can keep a State that predates the appointments field.
    final appointmentList = appointments ??= [];

    return Scaffold(
      backgroundColor: Colors.white,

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

      appBar: AppBar(
        title: const Text('HeathMama'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
      ),

      body: selectedIndex == 2
          ? AppointmentsScreen(
              appointments: appointmentList,

              onAdd: (appointment) {
                setState(() {
                  appointmentList.add(appointment);
                });
              },

              onEdit: (index, appointment) {
                setState(() {
                  appointmentList[index] = appointment;
                });
              },

              onDelete: (index) {
                setState(() {
                  appointmentList.removeAt(index);
                });
              },
            )
          : selectedIndex == 1
          ? RecordsScreen(
              records: records,

              onAdd: (record) {
                setState(() {
                  records.add(record);
                });
              },

              onEdit: (index, record) {
                setState(() {
                  records[index] = record;
                });
              },

              onDelete: (index) {
                setState(() {
                  records.removeAt(index);
                });
              },
            )
          : selectedIndex == 3
          ? ProfileScreen(
              email: widget.email,
              recordCount: records.length,
              appointmentCount: appointmentList.length,
              onLogout: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                );
              },
            )
          : Padding(
              padding: const EdgeInsets.all(20),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Welcome!',
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 8),

                  const Text('Manage your personal health'),

                  const SizedBox(height: 25),

                  const Text(
                    'Quick Access',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 15),

                  DashboardCard(
                    title: 'Health Records',
                    subtitle: '${records.length} saved health records',
                    icon: Icons.medical_services,
                    onTap: () {
                      setState(() {
                        selectedIndex = 1;
                      });
                    },
                  ),

                  DashboardCard(
                    title: 'Add Health Record',
                    subtitle: 'Create a new health record',
                    icon: Icons.add_circle,
                    onTap: () async {
                      final record = await Navigator.push<Map<String, String>>(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AddRecordScreen(),
                        ),
                      );

                      if (record != null && mounted) {
                        setState(() {
                          records.add(record);
                          selectedIndex = 1;
                        });
                      }
                    },
                  ),

                  DashboardCard(
                    title: 'Appointments',
                    subtitle: '${appointmentList.length} saved appointments',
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
              ),
            ),
    );
  }
}
