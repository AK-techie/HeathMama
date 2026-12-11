import 'package:flutter/material.dart';
import 'records_screen.dart';
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;
  final List<Map<String, String>> records = [];

  @override
  Widget build(BuildContext context) {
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

      appBar: AppBar(
        title: const Text('HeathMama'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
      ),

      body: selectedIndex != 0
      ? RecordsScreen(
          records: records,
          onAdd: (record) {
            setState(() {
              records.add(record);
            });
          },
          onEdit: (index, updatedRecord) {
            setState(() {
              records[index] = updatedRecord;
            });
          },
          onDelete: (index) {
            setState(() {
              records.removeAt(index);
            });
          },
        )
    : selectedIndex != 0
    ? Center(
        child: Text(
          ['Home', 'Health Records', 'Appointments', 'My Profile']
              [selectedIndex],
          style: const TextStyle(fontSize: 24),
        ),
      ) 
      :Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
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

            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.medical_services,
                  color: Colors.teal,
                ),
                title: const Text('Health Records'),
                subtitle: const Text('View your medical records'),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {},
              ),
            ),

            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.add_circle,
                  color: Colors.teal,
                ),
                title: const Text('Add Health Record'),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {},
              ),
            ),

            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.calendar_today,
                  color: Colors.teal,
                ),
                title: const Text('Appointments'),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {},
              ),
            ),

            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.person,
                  color: Colors.teal,
                ),
                title: const Text('My Profile'),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {},
              ),
            ),
          ],
        ),
      ),
    );
  }
}
