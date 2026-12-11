import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../widgets/dashboard_card.dart';
import 'records_screen.dart';
import 'add_record_screen.dart';
import 'appointments_screen.dart';
import 'profile_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  final String email;

  const HomeScreen({
    super.key,
    required this.email,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;

  final List<Map<String, String>> records = [];
  final List<Map<String, String>> appointments = [];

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
    } on FirebaseAuthException {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to logout. Try again.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('HeathMama'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
      ),
      body: selectedIndex == 1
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
          : selectedIndex == 2
              ? AppointmentsScreen(
                  appointments: appointments,
                  onAdd: (appointment) {
                    setState(() {
                      appointments.add(appointment);
                    });
                  },
                  onEdit: (index, appointment) {
                    setState(() {
                      appointments[index] = appointment;
                    });
                  },
                  onDelete: (index) {
                    setState(() {
                      appointments.removeAt(index);
                    });
                  },
                )
              : selectedIndex == 3
                  ? ProfileScreen(
                      email: widget.email,
                      recordCount: records.length,
                      appointmentCount: appointments.length,
                      onLogout: logout,
                    )
                  : ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        const Text(
                          'Welcome!',
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text('Manage your personal health'),
                        const SizedBox(height: 25),
                        const Text(
                          'Quick Access',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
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
                            final record =
                                await Navigator.push<Map<String, String>>(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const AddRecordScreen(),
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
                          subtitle: '${appointments.length} saved appointments',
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
}