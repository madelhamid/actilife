import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/user_view_model.dart';
import 'lengkapi_profil_awal_page.dart';
import 'Sleep/sleep_tracker_page.dart';
import 'home_page.dart';


class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            children: [
              const SizedBox(height: 10), // Jarak ke logo

              // Ilustrasi dibesarkan (height dinaikkan ke 300)
              Image.asset(
                'assets/illustration.png', 
                height: 400, 
                fit: BoxFit.contain,
              ),
              
              const SizedBox(height: 20), // Jarak ke logo

              Image.asset('assets/logo.png', width: 70),
              const SizedBox(height: 20),

              const Text(
                "Selamat Datang",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const Text("Kelola hidup Anda lebih baik setiap hari"),
              
              // const Spacer(flex: 2), // Mengatur ruang antara teks dan tombol
              const SizedBox(height: 40), 

              // Tombol Continue with Google dinaikkan dengan mengurangi Spacer bawah
              InkWell( // <-- Bungkus Container dengan InkWell agar bisa diklik
                onTap: () async {
  // Panggil provider ProfileViewModel
                  final profileVM = Provider.of<ProfileViewModel>(context, listen: false);

                  // 1. Proses Login
                  bool isLoginSuccess = await profileVM.signInWithGoogle();

                  if (isLoginSuccess) {
                    // 2. Cek apakah sudah pernah isi profil
                    bool profileExists = await profileVM.hasProfile();
                    
                    if (profileExists) {
                      // Kalau ada, langsung ke Home
                      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const HomePage()));
                    } else {
                      // Kalau belum, paksa ke halaman Lengkapi Profil
                      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LengkapiProfilPage()));
                    }
                  } else {
                    // Tampilkan error kalau login gagal
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Login dibatalkan/gagal")));
                  }
                },

                borderRadius: BorderRadius.circular(15), // Efek ripple agar rapi
                child: Container(
                  width: double.infinity,
                  height: 55,
                  margin: const EdgeInsets.only(bottom: 50),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(15),
                  ),

                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset('assets/Glogo.png', width: 24),
                      const SizedBox(width: 12),
                      const Text("Continue with Google", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}