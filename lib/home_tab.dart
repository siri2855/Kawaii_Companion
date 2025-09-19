import 'package:flutter/material.dart';
import 'tasks_page.dart';
import 'mood_ui.dart';
import 'habit_page.dart';
import 'video_call_page.dart';
import 'analytics_page.dart';
import 'profile_page.dart';
import 'login_page.dart';

class HomeTab extends StatefulWidget {
  final String? username;

  const HomeTab({super.key, this.username});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  int _selectedIndex = 0;

  final List<Widget> _navPages = [
    Container(), // Home content handled separately
    const VideoCallPage(),
    const AnalyticsPage(),
    const ProfilePage(),
  ];

  void _onNavTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _onAddPressed(String tab) {
    switch (tab) {
      case 'Tasks':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const TasksPage()),
        );
        break;
      case 'Mood':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const MoodUI()),
        );
        break;
      case 'Habit':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const MonthlyHabitsPage()),
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _selectedIndex == 0
          ? AppBar(
              backgroundColor: Colors.purple[200],
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginPage()),
                  );
                },
              ),
              title: const Text(
                'KAWAII COMPANION',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            )
          : null, // No AppBar for other pages
      body: _selectedIndex == 0
          ? SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    // Welcome Box
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.purple[200],
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Text(
                        'WELCOME GUEST',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    // Tabs
                    _buildTab(
                      context,
                      title: 'Tasks',
                      color: Colors.pink[100]!,
                      placeholderPage: const TasksPage(),
                    ),
                    _buildTab(
                      context,
                      title: 'Mood',
                      color: Colors.blue[100]!,
                      placeholderPage: const MoodUI(),
                    ),
                    _buildTab(
                      context,
                      title: 'Habit',
                      color: Colors.green[100]!,
                      placeholderPage: const MonthlyHabitsPage(),
                    ),
                  ],
                ),
              ),
            )
          : _navPages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onNavTapped,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
            icon: Icon(Icons.video_call),
            label: 'Video Call',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.analytics),
            label: 'Analytics',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _buildTab(
    BuildContext context, {
    required String title,
    required Color color,
    required Widget placeholderPage,
  }) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => placeholderPage),
        );
      },
      child: Container(
        height: 160,
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Title + Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.add),
                      onPressed: () => _onAddPressed(title),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => placeholderPage),
                        );
                      },
                      child: const Text('View All'),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Press the + button to start',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
