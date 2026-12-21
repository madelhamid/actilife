import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../models/activity_model.dart';
import '../../../viewmodels/activity_view_model.dart';
import 'add_activity_page.dart';

class ActivityDetailPage extends StatelessWidget {
  final ActivityModel activity;

  const ActivityDetailPage({super.key, required this.activity});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd MMMM yyyy', 'id_ID');
    final timeFormat = DateFormat('HH:mm');

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        title: const Text("Aktivitas", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Judul Aktivitas
            Text(activity.activity_name, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            const Divider(thickness: 1),

            // Start Section
            _buildSection("Start", dateFormat.format(activity.start_time), timeFormat.format(activity.start_time)),
            const Divider(thickness: 1),

            // End Section
            _buildSection("End", dateFormat.format(activity.end_time), timeFormat.format(activity.end_time)),
            const Divider(thickness: 1),

            // Pengingat Section
            const SizedBox(height: 10),
            const Text("Pengingat", style: TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            ...activity.reminders.map((r) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, color: Color(0xFF0056b3), size: 20),
                  const SizedBox(width: 10),
                  Text(r, style: const TextStyle(fontSize: 16)),
                ],
              ),
            )),
            
            const Spacer(),

            // Tombol di Bawah
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildBottomButton(Icons.edit, () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AddActivityPage(activityToEdit: activity), // Kirim objek aktivitasnya
                      ),
                    );
                  }),
                  const SizedBox(width: 25),
                  _buildBottomButton(Icons.delete, () {
                    Provider.of<ActivityViewModel>(context, listen: false).deleteActivity(activity.activity_id);
                    Navigator.pop(context);
                  }),
                  const SizedBox(width: 25),
                  _buildBottomButton(Icons.check, () {
                    // Masukkan activity.isDone sebagai argumen kedua
                    Provider.of<ActivityViewModel>(context, listen: false).toggleActivityDone(
                      activity.activity_id, 
                      activity.isDone,
                    );
                    Navigator.pop(context); 
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String label, String date, String time) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10), // Sedikit padding antar section
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start, // Semua rata kiri
      children: [
        // Label (Start/End)
        Text(
          label, 
          style: const TextStyle(
            color: Colors.blueAccent, 
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 12), // Jarak antara label dan detail
        // Detail Tanggal
        Text(
          date, 
          style: const TextStyle(
            fontSize: 16, 
            fontWeight: FontWeight.w500,
            color: Colors.black,
          ),
        ),
        // Detail Waktu
        Text(
          time, 
          style: const TextStyle(
            color: Colors.black54,
            fontSize: 14,
          ),
        ),
      ],
    ),
  );

  Widget _buildBottomButton(IconData icon, VoidCallback onTap) => InkWell(
    onTap: onTap,
    customBorder: const CircleBorder(),
    child: Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Color(0xFF0056b3),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: Colors.white, size: 28),
    ),
  );
}