import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'login_page.dart';
import 'home_tab.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();

  // Open all boxes
  await Hive.openBox('userBox');
  await Hive.openBox('habitsBox');
  await Hive.openBox('tasksBox');
  await Hive.openBox('moodsBox');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final box = Hive.box('userBox');

    // Check if user is already signed in
    final isSignedIn = box.get('isSignedIn', defaultValue: false);
    final username = box.get('username', defaultValue: 'Guest');

    return MaterialApp(
      title: 'Kawaii Companion',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.deepPurple),
      home: isSignedIn
          ? HomeTab(username: username) // Auto-login
          : const LoginPage(), // Show login/signup screen
    );
  }
}
