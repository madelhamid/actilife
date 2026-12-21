import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; 
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../viewmodels/home_view_model.dart'; 
import '../../viewmodels/walking_view_model.dart'; 
import '../../viewmodels/screentime_view_model.dart'; 
import '../../viewmodels/user_view_model.dart'; 
import '../../viewmodels/activity_view_model.dart'; 
import '../widget/bottom_nav.dart'; 
import 'Activtity/activity_page.dart'; 
import 'BMI/bmi_tracking_page.dart'; 
import 'Sleep/sleep_tracker_page.dart';
import 'Walking/walking_tracker_page.dart'; 
import 'Screentime/screentime_trackert_page.dart'; 
import 'profile_page.dart';
import 'notification_page.dart';

class HomePage extends StatefulWidget {
  final String? nama;

  const HomePage({super.key, this.nama}); 

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0; 

  @override
  void initState() {
    super.initState();
    final userId = FirebaseAuth.instance.currentUser?.uid ?? "default_user";
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Inisialisasi data dashboard utama
      Provider.of<HomeViewModel>(context, listen: false).initDashboardData(userId);
      Provider.of<ProfileViewModel>(context, listen: false).loadUserData();
      Provider.of<ActivityViewModel>(context, listen: false).fetchActivities();

      // PERBAIKAN: Ambil data awal yang benar dari masing-masing ViewModel
      final walkingVM = Provider.of<WalkingViewModel>(context, listen: false);
      final screenTimeVM = Provider.of<ScreenTimeViewModel>(context, listen: false);
      
      // Sinkronkan ke HomeViewModel
      Provider.of<HomeViewModel>(context, listen: false)
          .updateLiveMetrics(walkingVM.dailySteps, screenTimeVM.dailyMinutes);
    });
  }

  @override
  Widget build(BuildContext context) {
    String formattedDate = DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(DateTime.now());

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        title: const Text("Dashboard", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: SafeArea(
        child: Consumer<HomeViewModel>(
          builder: (context, viewModel, child) {
            double progressValue = viewModel.totalTasks > 0 
                ? (viewModel.completedTasks / viewModel.totalTasks) 
                : 0.0;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  
                  // Mengambil nama secara real-time dari ProfileViewModel
                  Consumer<ProfileViewModel>(
                    builder: (context, profileVM, child) {
                      String namaUser = profileVM.namaController.text.isNotEmpty 
                          ? profileVM.namaController.text 
                          : (widget.nama ?? "User");

                      return Row(
                        children: [
                          const Text("👋", style: TextStyle(fontSize: 24)),
                          const SizedBox(width: 8),
                          Text("Halo, $namaUser", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        ],
                      );
                    },
                  ),
                  
                  Text(formattedDate, style: const TextStyle(color: Colors.grey, fontSize: 14)),
                  const SizedBox(height: 25), 
                  
                  const Text("Menu Cepat", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 15),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const BmiTrackerPage())),
                        child: buildQuickMenu(Icons.monitor_heart, "BMI"),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const SleepTrackerPage())),
                        child: buildQuickMenu(Icons.nights_stay, "Sleep"),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const WalkingTrackerPage())),
                        child: buildQuickMenu(Icons.directions_walk, "Walk"),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ScreenTimeTrackerPage())),
                        child: buildQuickMenu(Icons.tv, "Screen Time"),
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),

                  // 1. PROGRESS TUGAS HARIAN
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.08),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        )
                      ],
                    ),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Progress Tugas Harian", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                              SizedBox(height: 6),
                              Text("Kamu sudah menyelesaikan", style: TextStyle(color: Colors.grey, fontSize: 13)),
                            ],
                          ),
                        ),
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 70,
                              height: 70,
                              child: CircularProgressIndicator(
                                value: progressValue,
                                backgroundColor: Colors.grey.shade200,
                                valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF0056b3)),
                                strokeWidth: 8,
                                strokeCap: StrokeCap.round,
                              ),
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text("${viewModel.completedTasks}/${viewModel.totalTasks}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                const Text("tugas selesai", style: TextStyle(fontSize: 8, color: Colors.grey)),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 2. GRID KARTU STATISTIK (Menggunakan Consumer untuk Steps & ScreenTime agar update otomatis)
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 15,
                    mainAxisSpacing: 15,
                    childAspectRatio: 1.5,
                    children: [
                      // KARTU STEPS (Terhubung ke WalkingViewModel)
                      Consumer<WalkingViewModel>(
                        builder: (context, walkingVM, child) {
                          return GestureDetector(
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const WalkingTrackerPage())),
                            child: _buildStatCard(
                              icon: Icons.directions_walk,
                              title: "Steps",
                              value: NumberFormat('#,###', 'id_ID').format(walkingVM.dailySteps),
                              iconColor: Colors.blue,
                            ),
                          );
                        },
                      ),
                      
                      // KARTU SLEEP
                      GestureDetector(
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const SleepTrackerPage())),
                        child: _buildStatCard(
                          icon: Icons.nights_stay,
                          title: "Sleep",
                          value: viewModel.latestSleep,
                          iconColor: Colors.indigo,
                        ),
                      ),
                      
                      // KARTU BMI
                      GestureDetector(
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const BmiTrackerPage())),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.08), blurRadius: 10, offset: const Offset(0, 4))],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Row(
                                children: [
                                  Icon(Icons.monitor_heart, color: Colors.blue, size: 18),
                                  SizedBox(width: 6),
                                  Text("BMI Index", style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.w500)),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(viewModel.latestBmi, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Colors.lightBlue.shade100,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(viewModel.bmiCategory, style: const TextStyle(color: Colors.blue, fontSize: 10, fontWeight: FontWeight.bold)),
                                  )
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      
                      // KARTU SCREEN TIME (Terhubung ke ScreenTimeViewModel)
                      Consumer<ScreenTimeViewModel>(
                        builder: (context, screenVM, child) {
                          double screenProgress = (screenVM.dailyMinutes / 360.0).clamp(0.0, 1.0);
                          int hours = screenVM.dailyMinutes ~/ 60;
                          int mins = screenVM.dailyMinutes % 60;
                          String timeFormatted = "${hours}j ${mins}m";

                          return GestureDetector(
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ScreenTimeTrackerPage())),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.08), blurRadius: 10, offset: const Offset(0, 4))],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Row(
                                    children: [
                                      Icon(Icons.tv, color: Colors.blue, size: 18),
                                      SizedBox(width: 6),
                                      Text("Screen Time", style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.w500)),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(timeFormatted, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 6),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: LinearProgressIndicator(
                                      value: screenProgress,
                                      backgroundColor: Colors.grey.shade200,
                                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.red),
                                      minHeight: 4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),

                  // 3. PENGINGAT AKTIF
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Pengingat Aktif", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      GestureDetector(
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => ActivityPage(nama: widget.nama ?? ""))),
                        child: const Text("Lihat Semua", style: TextStyle(color: Color(0xFF0056b3), fontWeight: FontWeight.bold, fontSize: 13)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  
                  Consumer<ActivityViewModel>(
                    builder: (context, activityVM, child) {
                      final activeList = activityVM.activeRemindersForToday;

                      if (activeList.isEmpty) {
                        return Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.06), blurRadius: 8, offset: const Offset(0, 3))],
                          ),
                          child: const Center(
                            child: Text(
                              "Tidak ada pengingat aktif untuk hari ini",
                              style: TextStyle(color: Colors.grey, fontSize: 13),
                            ),
                          ),
                        );
                      }

                      return ListView.builder(
                        itemCount: activeList.length > 2 ? 2 : activeList.length,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemBuilder: (context, index) {
                          final activity = activeList[index];
                          String timeString = "Hari ini pukul ${DateFormat('HH:mm').format(activity.start_time)}";

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _buildReminderCard(
                              icon: Icons.access_time,
                              title: activity.activity_name,
                              subtitle: timeString,
                            ),
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
            );
          },
        ),
      ),
      
      bottomNavigationBar: BottomNav(
        currentIndex: _selectedIndex,
        onTap: (index) {
          if (index == _selectedIndex) return;

          if (index == 0) {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => HomePage(nama: widget.nama ?? "")));
          } else if (index == 1) {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => ActivityPage(nama: widget.nama ?? "")));
          } else if (index == 2) {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => NotificationPage(nama: widget.nama ?? "")));
          } else if (index == 3) {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => ProfilePage(nama: widget.nama ?? "", email: "user@gmail.com")));
          }
        },
      ), 
    );
  }

  Widget buildQuickMenu(IconData icon, String label) {
    return Container(
      width: 75,
      padding: const EdgeInsets.symmetric(vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: const Color(0xFF0056b3), size: 28),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildStatCard({required IconData icon, required String title, required String value, required Color iconColor}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.08), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 18),
              const SizedBox(width: 6),
              Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.w500)),
            ],
          ),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildReminderCard({required IconData icon, required String title, required String subtitle}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: const Border(left: BorderSide(color: Color(0xFF0056b3), width: 4)),
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.06), blurRadius: 8, offset: const Offset(0, 3))],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: const Color(0xFF0056b3), size: 20),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 2),
                Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
        ],
      ),
    );
  }
}