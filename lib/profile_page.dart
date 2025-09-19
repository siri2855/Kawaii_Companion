import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'login_page.dart';
import 'analytics_page.dart';
import 'settings_page.dart';
import 'package:image_picker/image_picker.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _formKey = GlobalKey<FormState>();

  String name = "Guest User";
  String email = "guest@kawaii.com";
  String bio = "Just vibin’ in Kawaii Kompanion ✨";

  bool isEditing = false;
  bool isProcessing = false;

  File? _avatarFile;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _loadAvatar();
  }

  void _loadUserData() {
    final box = Hive.box('userBox');
    name = box.get('username', defaultValue: name);
    email = box.get('email', defaultValue: email);
    bio = box.get('bio', defaultValue: bio);
    setState(() {});
  }

  void _loadAvatar() {
    final box = Hive.box('userBox');
    final path = box.get('avatarPath');
    if (path != null) {
      _avatarFile = File(path);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // plain background
      appBar: AppBar(
        title: const Text("Profile"),
        centerTitle: true,
        backgroundColor: Colors.pink[200], // pastel pink
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: Icon(isEditing ? Icons.check : Icons.edit),
            onPressed: () {
              if (isEditing) {
                if (_formKey.currentState!.validate()) {
                  _formKey.currentState!.save();
                  _saveUserData();
                }
              }
              setState(() {
                isEditing = !isEditing;
              });
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Avatar with image picker
            GestureDetector(
              onTap: () async {
                if (isEditing) {
                  final ImagePicker picker = ImagePicker();
                  final XFile? image = await picker.pickImage(
                    source: ImageSource.gallery,
                  );
                  if (image != null) {
                    setState(() {
                      _avatarFile = File(image.path);
                    });
                    final box = Hive.box('userBox');
                    box.put('avatarPath', image.path);
                  }
                }
              },
              child: CircleAvatar(
                radius: 55,
                backgroundColor: Colors.pink[100], // pastel pink circle
                backgroundImage: _avatarFile != null
                    ? FileImage(_avatarFile!)
                    : null,
                child: _avatarFile == null
                    ? const Icon(Icons.person, size: 65, color: Colors.white)
                    : null,
              ),
            ),
            const SizedBox(height: 20),

            // Form
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    initialValue: name,
                    enabled: isEditing,
                    decoration: InputDecoration(
                      labelText: "Name",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    validator: (value) =>
                        value == null || value.isEmpty ? "Enter a name" : null,
                    onSaved: (value) => name = value ?? name,
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    initialValue: email,
                    enabled: false,
                    decoration: InputDecoration(
                      labelText: "Email",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    initialValue: bio,
                    enabled: isEditing,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: "Bio",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onSaved: (value) => bio = value ?? bio,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            if (!isEditing) ...[
              _buildOption(Icons.analytics, "My Analytics", () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AnalyticsPage()),
                );
              }),
              _buildOption(Icons.settings, "Settings", () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SettingsPage()),
                );
              }),
              _buildOption(
                Icons.logout,
                isProcessing ? "Processing..." : "Logout",
                isProcessing ? null : _logout,
                color: Colors.redAccent,
              ),
              _buildOption(
                Icons.delete,
                isProcessing ? "Processing..." : "Delete Account",
                isProcessing ? null : _deleteAccount,
                color: Colors.redAccent,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildOption(
    IconData icon,
    String title,
    VoidCallback? onTap, {
    Color? color,
  }) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: Colors.pink[50], // lightest pastel pink
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        leading: Icon(icon, color: color ?? Colors.pinkAccent),
        title: Text(title),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }

  void _saveUserData() {
    final box = Hive.box('userBox');
    box.put('username', name);
    box.put('bio', bio);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Profile updated!"),
        backgroundColor: Colors.green,
      ),
    );
  }

  Future<void> _logout() async {
    setState(() => isProcessing = true);
    final box = Hive.box('userBox');
    box.put('isSignedIn', false);
    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => const LoginPage()));
    setState(() => isProcessing = false);
  }

  Future<void> _deleteAccount() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete Account?"),
        content: const Text("This will delete your data saved in this app."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => isProcessing = true);
    final box = Hive.box('userBox');
    await box.clear();
    await Future.delayed(const Duration(milliseconds: 300));

    if (!mounted) return;
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => const LoginPage()));
    setState(() => isProcessing = false);
  }
}
