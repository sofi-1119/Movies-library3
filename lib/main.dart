import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth_screen.dart';
import 'home_screen.dart';

void main() async {
  // 1. التأكد من تهيئة أدوات فلاتر قبل أي شيء
  WidgetsFlutterBinding.ensureInitialized();

  // 2. تهيئة Supabase (تأكد من وضع الروابط الخاصة بك)
  await Supabase.initialize(
    url: 'https://gqkfcvxyzqwgrkxxdwaf.supabase.co',
    anonKey: 'sb_publishable_cmym6SOCIfAdO14LgWvJPg_Ax3bo-oi',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // 3. فحص هل يوجد مستخدم مسجل حالياً
    final session = Supabase.instance.client.auth.currentSession;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'IMDb Clone',
      theme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.amber,
      ),
      // 4. إذا كانت الجلسة موجودة، افتح HomeScreen، وإلا افتح AuthScreen
      home: session != null ? const HomeScreen() : const AuthScreen(),
    );
  }
}