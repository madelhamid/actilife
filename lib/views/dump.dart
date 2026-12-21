// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart'; 
// import '../widget/bottom_nav.dart'; // Pastikan path import ini sesuai lokasi file bottom_nav.dart
// import 'activity_page.dart'; // Import halaman aktivitas biar bisa pindah
// import 'bmi_tracking_page.dart'; // Import halaman BMI Tracker
// import 'sleep_tracker_page.dart';
// import 'walking_tracker_page.dart'; // Import halaman Walking Tracker
// import 'screentime_trackert_page.dart'; // Import halaman Screen Time Tracker
// import 'profile_page.dart';
// import 'notification_page.dart'; // Import halaman notifikasi

// class HomePage extends StatefulWidget {
//   final String? nama;

//   const HomePage({super.key, this.nama}); // Tambahkan parameter nama

//   @override
//   State<HomePage> createState() => _HomePageState();
// }

// class _HomePageState extends State<HomePage> {
//   int _selectedIndex = 0; // Index 0 karena ini HomePage
  

//   @override
//   Widget build(BuildContext context) {
//     // Format tanggal
//     String formattedDate = DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(DateTime.now());

//     return Scaffold(
//       backgroundColor: const Color(0xFFF8F9FB),
//       appBar: AppBar(
//         title: const Text("Dashboard", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
//         backgroundColor: Colors.white,
//         elevation: 0,
//         centerTitle: true,
//       ),
//       body: SafeArea(
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.all(20.0),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               const SizedBox(height: 10),
//                Row(
//                 children: [
//                   Text("👋", style: TextStyle(fontSize: 24)),
//                   SizedBox(width: 8),
//                   Text("Halo, ${widget.nama}", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
//                 ],
//               ),
//               Text(formattedDate, style: const TextStyle(color: Colors.grey, fontSize: 14)),
//               const SizedBox(height: 25), 
//               const Text("Menu Cepat", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//               const SizedBox(height: 15),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   GestureDetector(
//                     onTap: () {
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(builder: (context) => const BmiTrackerPage()),
//                       );
//                     },
//                     child: buildQuickMenu(Icons.monitor_heart, "BMI"),
//                   ),

//                   GestureDetector(
//                     onTap: () {
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(builder: (context) => const SleepTrackerPage()),
//                       );
//                     },
//                     child: buildQuickMenu(Icons.nights_stay, "Sleep"),
//                   ),

//                   GestureDetector(
//                     onTap: () {
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(builder: (context) => const WalkingTrackerPage()),
//                       );
//                     },
//                     child: buildQuickMenu(Icons.directions_walk, "Walk"),
//                   ),
//                   GestureDetector(
//                     onTap: () {
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(builder: (context) => const ScreenTimeTrackerPage()),
//                       );
//                     },
//                     child: buildQuickMenu(Icons.tv, "Screen Time"),
//                   ),

//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
      
//       // NAVBAR YANG SUDAH KITA PISAHKAN
//       bottomNavigationBar: BottomNav(
//         currentIndex: _selectedIndex,
//         onTap: (index) {
//           // 1. Jika index sama dengan yang sekarang, jangan lakukan apa-apa
//           if (index == _selectedIndex) return;

//           // 2. Logika Navigasi
//           if (index == 0) {
//             Navigator.pushReplacement(
//               context,
//               MaterialPageRoute(builder: (context) => HomePage(nama: widget.nama ?? "")),
//             );
//             // Sudah di Home, jadi tidak perlu navigasi
//           } else if (index == 1) {
//             Navigator.pushReplacement(
//               context,
//               MaterialPageRoute(builder: (context) => ActivityPage(nama: widget.nama ?? "")),
//             );
//           } else if (index == 2) {
//             print("DEBUG: Mengirim nama: ${widget.nama}");
//             Navigator.pushReplacement(
//               context,
//               MaterialPageRoute(builder: (context) => NotificationPage(nama: widget.nama ?? "")),
//             );
//           } else if (index == 3) {
//             Navigator.pushReplacement(
//               context,
//               MaterialPageRoute(builder: (context) => ProfilePage(nama: widget.nama ?? "", email: "user@gmail.com")),
//             );
//           }
//         },
//           ), 
//     );
//   }

//   // Widget pendukung untuk menu cepat
//   Widget buildQuickMenu(IconData icon, String label) {
//     return Container(
//       width: 75,
//       padding: const EdgeInsets.symmetric(vertical: 15),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.grey.withOpacity(0.1), 
//             blurRadius: 10, 
//             offset: const Offset(0, 4)
//           )
//         ],
//       ),
//       child: Column(
//         children: [
//           Icon(icon, color: const Color(0xFF0056b3), size: 28),
//           const SizedBox(height: 8),
//           Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
//         ],
//       ),
//     );
//   }
// }