import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../widget/bottom_nav.dart';
import 'home_page.dart';
import 'Activtity/activity_page.dart';
import 'lengkapi_profil_awal_page.dart';
import 'notification_page.dart';
import 'login_page.dart'; // <-- Pastikan import halaman login lu benar
import 'package:google_sign_in/google_sign_in.dart';

class ProfilePage extends StatefulWidget {
  final String nama;
  final String email;

  const ProfilePage({
    super.key,
    required this.nama,
    required this.email,
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  int _selectedIndex = 3;
  
  // State lokal untuk menampung data dari Firestore
  String _namaUser = "Memuat...";
  String _emailUser = "Memuat...";
  String _tanggalLahir = "Memuat...";

  @override
  void initState() {
    super.initState();
    _loadUserDataFromFirebase();
  }

  Future<void> _loadUserDataFromFirebase() async {
    try {
      // 1. Prioritaskan ambil UID dari Firebase Auth yang sedang aktif
      String? userId = FirebaseAuth.instance.currentUser?.uid;

      // 2. Kalau Firebase Auth kosong, cek dari SharedPreferences
      if (userId == null) {
        final prefs = await SharedPreferences.getInstance();
        userId = prefs.getString('my_user_id') ?? prefs.getString('userId');
      }

      if (userId != null) {
        var doc = await FirebaseFirestore.instance.collection('users').doc(userId).get();
        
        if (doc.exists) {
          Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
          
          String namaDb = data['nama'] ?? data['name'] ?? widget.nama;
          String emailDb = data['email'] ?? FirebaseAuth.instance.currentUser?.email ?? widget.email;
          String isoDate = data['tanggal_lahir'] ?? data['birthdate'] ?? "";

          String formattedDate = "Belum diatur";
          if (isoDate.isNotEmpty) {
            try {
              DateTime dt = DateTime.parse(isoDate);
              formattedDate = "${dt.day} ${_namaBulan(dt.month)} ${dt.year}";
            } catch (e) {
              formattedDate = isoDate; 
            }
          }

          setState(() {
            _namaUser = namaDb;
            _emailUser = emailDb;
            _tanggalLahir = formattedDate;
          });
          return;
        }
      }

      // Fallback jika tidak ditemukan
      setState(() {
        _namaUser = widget.nama.isNotEmpty ? widget.nama : "User";
        _emailUser = widget.email.isNotEmpty ? widget.email : (FirebaseAuth.instance.currentUser?.email ?? "email@example.com");
        _tanggalLahir = "Belum diatur";
      });

    } catch (e) {
      setState(() {
        _namaUser = widget.nama;
        _emailUser = widget.email;
        _tanggalLahir = "Gagal memuat";
      });
      debugPrint("Error load profile: $e");
    }
  }

  String _namaBulan(int month) {
    const months = ["", "Jan", "Feb", "Mar", "Apr", "Mei", "Jun", "Jul", "Agu", "Sep", "Okt", "Nov", "Des"];
    return (month >= 1 && month <= 12) ? months[month] : "";
  }

  // Fungsi Logika Keluar Akun (Logout) mengarah ke LoginPage
  void _logout(BuildContext context) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Keluar Akun"),
        content: const Text("Apakah kamu yakin ingin keluar dari aplikasi?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          TextButton(
            onPressed: () async {
              // 1. Hapus sesi lokal dari SharedPreferences
              final prefs = await SharedPreferences.getInstance();
              await prefs.clear();

              // 2. Logout dari Firebase Auth
              await FirebaseAuth.instance.signOut();

              // 3. TAMBAHAN: Logout dari Google Sign-In agar cache akun terhapus
              // (Supaya saat login lagi, pilihan akun Google muncul kembali)
              try {
                final GoogleSignIn googleSignIn = GoogleSignIn();
                if (await googleSignIn.isSignedIn()) {
                  await googleSignIn.signOut();
                  await googleSignIn.disconnect();
                }
              } catch (e) {
                debugPrint("Error Google Sign-Out: $e");
              }

              if (!context.mounted) return;

              // 4. Arahkan kembali ke LoginPage dan bersihkan stack navigasi
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const LoginPage()),
                (route) => false,
              );
            },
            child: const Text("Keluar", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        title: const Text("Profil", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 40),
            
            // Header: Nama & Email (Tanpa Avatar Profil)
            Text(_namaUser, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(_emailUser, style: TextStyle(fontSize: 14, color: Colors.grey[600])),
            
            const SizedBox(height: 30),
            
            // Card Tanggal Lahir
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(10)),
                      child: const Icon(Icons.calendar_today, color: Colors.blue),
                    ),
                    const SizedBox(width: 15),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Tanggal Lahir", style: TextStyle(fontSize: 12, color: Colors.grey)),
                        Text(_tanggalLahir, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Menu Edit Profile
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: ListTile(
                leading: const Icon(Icons.edit, color: Colors.black54),
                title: const Text("Edit Profile", style: TextStyle(fontWeight: FontWeight.w500)),
                trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const LengkapiProfilPage(isEditmode: true),
                    ),
                  );
                  // Refresh data setelah kembali dari edit profile
                  _loadUserDataFromFirebase();
                },
              ),
            ),
            
            const Spacer(),
            
            // Tombol Keluar Akun
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton(
                  onPressed: () => _logout(context),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.red),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text("Keluar Akun", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                ),
              ),
            ),
          ],
        ),
      ),
      
      bottomNavigationBar: BottomNav(
        currentIndex: _selectedIndex,
        onTap: (index) {
          if (index == _selectedIndex) return;

          if (index == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => HomePage(nama: _namaUser)),
            );
          } else if (index == 1) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => ActivityPage(nama: _namaUser)),
            );
          } else if (index == 2) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => NotificationPage(nama: _namaUser)),
            );
          } else if (index == 3) {
            // Sedang di halaman profile
          }
        },
      ), 
    );
  }
}