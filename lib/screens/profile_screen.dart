import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  final String email;
  final int recordCount;
  final int appointmentCount;
  final VoidCallback onLogout;

  const ProfileScreen({
    super.key,
    required this.email,
    required this.recordCount,
    required this.appointmentCount,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),

      child: Column(
        children: [
          const Text(
            'My Profile',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 25),

          const CircleAvatar(
            radius: 45,
            backgroundColor: Colors.teal,
            child: Icon(
              Icons.person,
              size: 50,
              color: Colors.white,
            ),
          ),

          const SizedBox(height: 15),

          const Text(
            'HeathMama User',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          Text(email),

          const SizedBox(height: 25),

          Card(
            child: ListTile(
              leading: const Icon(
                Icons.email,
                color: Colors.teal,
              ),
              title: const Text('Email Address'),
              subtitle: Text(email),
            ),
          ),

          Card(
            child: ListTile(
              leading: const Icon(
                Icons.medical_services,
                color: Colors.teal,
              ),
              title: const Text('Health Records'),
              trailing: Text('$recordCount'),
            ),
          ),

          Card(
            child: ListTile(
              leading: const Icon(
                Icons.calendar_today,
                color: Colors.teal,
              ),
              title: const Text('Appointments'),
              trailing: Text('$appointmentCount'),
            ),
          ),

          const SizedBox(height: 30),

          ElevatedButton.icon(
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Logout'),
                  content: const Text(
                    'Are you sure you want to logout?',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () =>
                          Navigator.pop(context, false),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () =>
                          Navigator.pop(context, true),
                      child: const Text('Logout'),
                    ),
                  ],
                ),
              );

              if (confirm == true && context.mounted) {
                onLogout();
              }
            },
            icon: const Icon(Icons.logout),
            label: const Text('Logout'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 50),
            ),
          ),
        ],
      ),
    );
  }
}