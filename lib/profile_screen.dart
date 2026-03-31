import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _supabase = Supabase.instance.client;
  String _userName = 'Loading...';
  String _userLang = 'en'; // لغة المستخدم

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() {
    final user = _supabase.auth.currentUser;
    setState(() {
      _userName = user?.userMetadata?['name'] ?? 'No Name';
      _userLang = user?.userMetadata?['language'] ?? 'en';
    });
  }

  Future<void> _updateUserData({String? newName, String? newLang}) async {
    try {
      final Map<String, dynamic> updates = {};
      if (newName != null && newName.isNotEmpty) updates['name'] = newName.trim();
      if (newLang != null) updates['language'] = newLang;

      if (updates.isNotEmpty) {
        await _supabase.auth.updateUser(UserAttributes(data: updates));
        setState(() {
          if (newName != null) _userName = newName.trim();
          if (newLang != null) _userLang = newLang;
        });
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Updated successfully!'), backgroundColor: Colors.green));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
    }
  }

  void _showEditNameDialog() {
    final TextEditingController nameController = TextEditingController(text: _userName);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.grey[900],
          title: const Text('Edit Name', style: TextStyle(color: Colors.amber)),
          content: TextField(
            controller: nameController,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(hintText: "Enter your new name", hintStyle: TextStyle(color: Colors.white54)),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, foregroundColor: Colors.black),
              onPressed: () {
                Navigator.pop(context);
                _updateUserData(newName: nameController.text);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = _supabase.auth.currentUser;
    final isArabic = _userLang == 'ar';

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(isArabic ? 'حسابي' : 'My Profile', style: const TextStyle(color: Colors.black)),
        backgroundColor: Colors.amber,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.account_circle, size: 100, color: Colors.amber),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(_userName, style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
                IconButton(icon: const Icon(Icons.edit, color: Colors.amber, size: 20), onPressed: _showEditNameDialog),
              ],
            ),
            const SizedBox(height: 10),
            Text(user?.email ?? 'Unknown Email', style: const TextStyle(color: Colors.white54, fontSize: 16)),
            const SizedBox(height: 40),
            
            // تغيير اللغة
            Text(isArabic ? 'لغة التطبيق:' : 'App Language:', style: const TextStyle(color: Colors.amber, fontSize: 18)),
            const SizedBox(height: 10),
            ToggleButtons(
              isSelected: [_userLang == 'en', _userLang == 'ar'],
              fillColor: Colors.amber,
              selectedColor: Colors.black,
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              onPressed: (int index) {
                _updateUserData(newLang: index == 0 ? 'en' : 'ar');
              },
              children: const [
                Padding(padding: EdgeInsets.symmetric(horizontal: 20), child: Text('English')),
                Padding(padding: EdgeInsets.symmetric(horizontal: 20), child: Text('العربية')),
              ],
            )
          ],
        ),
      ),
    );
  }
}