import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../viewmodels/notification_view_model.dart';
import '../widget/bottom_nav.dart';
import 'home_page.dart';
import 'Activtity/activity_page.dart';
import 'profile_page.dart';

class NotificationPage extends StatefulWidget {
  final String nama;
  const NotificationPage({super.key, required this.nama});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  final int _selectedIndex = 2; // Notifikasi ada di index 2

  @override
  void initState() {
    super.initState();
    print("DEBUG: Nama yang diterima di NotificationPage: ${widget.nama}");
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotificationViewModel>().fetchNotifications();
    });
  }

  // Fungsi helper untuk mengelompokkan notifikasi berdasarkan tanggal
  Map<String, List<dynamic>> _groupNotificationsByDate(List<dynamic> notifications) {
    Map<String, List<dynamic>> groupedMap = {};
    DateTime now = DateTime.now();
    DateTime today = DateTime(now.year, now.month, now.day);
    DateTime yesterday = today.subtract(const Duration(days: 1));

    for (var note in notifications) {
      // Pastikan properti waktu/tanggal di model notifikasi kamu bertipe DateTime.
      // Jika model kamu menyimpan dalam bentuk String, ubah dulu menggunakan DateTime.parse(note.notify_date).
      // Di sini kita asumsikan note.notify_date bertipe DateTime atau ada getter tanggalnya.
      // Sesuaikan nama properti tanggal dengan model kamu (contoh: note.notify_date / note.createdAt)
      
      DateTime noteDate;
      try {
        if (note.notify_date is DateTime) {
          noteDate = note.notify_date;
        } else {
          noteDate = DateTime.parse(note.notify_date);
        }
      } catch (e) {
        // Fallback jika format gagal diparse
        noteDate = today;
      }

      DateTime noteDateOnly = DateTime(noteDate.year, noteDate.month, noteDate.day);

      String sectionKey;
      if (noteDateOnly == today) {
        sectionKey = "Hari Ini";
      } else if (noteDateOnly == yesterday) {
        sectionKey = "Kemarin";
      } else {
        // Format tanggal lain, misal: "3 Agustus 2026"
        sectionKey = DateFormat('d MMMM yyyy', 'id_ID').format(noteDate);
      }

      if (!groupedMap.containsKey(sectionKey)) {
        groupedMap[sectionKey] = [];
      }
      groupedMap[sectionKey]!.add(note);
    }

    return groupedMap;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        title: const Text("Notifikasi", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: () => context.read<NotificationViewModel>().markAllAsRead(),
            child: const Text("Read All", style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: Consumer<NotificationViewModel>(
        builder: (context, vm, child) {
          if (vm.notifications.isEmpty) {
            return const Center(
              child: Text(
                "Belum ada riwayat notifikasi",
                style: TextStyle(color: Colors.grey, fontSize: 14),
              ),
            );
          }

          // Dapatkan data yang sudah dikelompokkan berdasarkan tanggal
          final groupedNotifications = _groupNotificationsByDate(vm.notifications);
          final sectionKeys = groupedNotifications.keys.toList();

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: sectionKeys.length,
            itemBuilder: (context, index) {
              String dateTitle = sectionKeys[index];
              List<dynamic> notesForThisDate = groupedNotifications[dateTitle]!;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle(dateTitle),
                  const SizedBox(height: 8),
                  ...notesForThisDate.map((note) => _buildNotificationCard(note)),
                  const SizedBox(height: 10),
                ],
              );
            },
          );
        },
      ),
      
      bottomNavigationBar: BottomNav(
        currentIndex: _selectedIndex,
        onTap: (index) {
          if (index == _selectedIndex) return;

          if (index == 0) {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => HomePage(nama: widget.nama)));
          } else if (index == 1) {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => ActivityPage(nama: widget.nama)));
          } else if (index == 2) {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => NotificationPage(nama: widget.nama)));
          } else if (index == 3) {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => ProfilePage(nama: widget.nama, email: "user@gmail.com")));
          }
        },
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Text(
        title, 
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
      ),
    );
  }

  Widget _buildNotificationCard(var note) {
    return GestureDetector(
      onTap: () {
        context.read<NotificationViewModel>().markAsRead(note.notify_id);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: note.isRead ? Colors.white : Colors.blue.shade50.withOpacity(0.5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            Icon(Icons.notifications_active, color: note.isRead ? Colors.grey : Colors.blue),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(child: Text(note.notify_title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15))),
                      Text(note.notify_time, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(note.notify_message, style: TextStyle(color: Colors.grey.shade700, fontSize: 13)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}