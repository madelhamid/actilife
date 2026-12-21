import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login_page.dart';
import 'home_page.dart';

class SplashPage extends StatefulWidget {
  
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _checkUserSession();
  }

  Future<void> _checkUserSession() async {
  await Future.delayed(const Duration(seconds: 3));

  if (!mounted) return;

  final prefs = await SharedPreferences.getInstance();
  final String? userId = prefs.getString('my_user_id');
  
  // Ambil juga nama yang tersimpan
  final String? namaUser = prefs.getString('user_nama');

  if (userId != null) {
    // Kirim namaUser ke HomePage
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => HomePage(nama: namaUser), 
      ),
    );
  } else {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
    );
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          const Spacer(flex: 2),
          // Pastikan assets/logo.png ada di pubspec.yaml
          Image.asset('assets/logo.png', width: 150), 
          const SizedBox(height: 25),
          const Text("Actilife",
              style: TextStyle(
                  fontSize: 30, fontWeight: FontWeight.bold, color: Colors.black87)),
          const Text("Mendukung Aktivitas & Kesehatan Anda",
              style: TextStyle(color: Colors.black54)),
          const Spacer(flex: 3),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.security, size: 16, color: Colors.grey),
              SizedBox(width: 5),
              Text("SECURE SYSTEM",
                  style: TextStyle(
                      color: Colors.grey, fontSize: 12, letterSpacing: 1.2)),
            ],
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}