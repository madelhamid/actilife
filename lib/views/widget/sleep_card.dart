import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/sleep_model.dart';
import '../pages/Sleep/sleep_detail_page.dart'; // Sesuaikan path import halaman detail lu ya, bro!

class SleepCard extends StatelessWidget {
  final SleepModel sleep;

  const SleepCard({super.key, required this.sleep});

  @override
  Widget build(BuildContext context) {
    // Logika durasi (8j pas tidak ada 0m)
    int jam = sleep.durationInMinutes ~/ 60;
    int sisaMenit = sleep.durationInMinutes % 60;
    String durasiText = sisaMenit == 0 ? "${jam}j" : "${jam}j ${sisaMenit}m";

    // Format tanggal dan jam
    String formattedDate = '';
    try {
      formattedDate = DateFormat('dd MMM yyyy', 'id_ID').format(sleep.start_time);
    } catch (_) {
      formattedDate = DateFormat('dd MMM yyyy', 'en_US').format(sleep.start_time);
    }

    String jamRange = "${sleep.start_time.hour.toString().padLeft(2, '0')}:${sleep.start_time.minute.toString().padLeft(2, '0')} - ${sleep.end_time.hour.toString().padLeft(2, '0')}:${sleep.end_time.minute.toString().padLeft(2, '0')}";

    // Warna status
    // Warna status dinamis untuk 3 kondisi
    Color statusColor;
    String statusLower = sleep.status.toLowerCase();

    if (statusLower == "baik") {
      statusColor = Colors.green;
    } else if (statusLower == "berlebih") {
      statusColor = Colors.orange; // Atau Colors.amber
    } else {
      statusColor = Colors.red; // Untuk "kurang" atau status lainnya
    }

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            // Navigasi ke halaman detail tidur saat card ditekan
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => SleepDetailPage(sleep: sleep),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Icon lingkaran di kiri
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(
                    color: Color(0xFFEDE7F6),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.bedtime_outlined, 
                    color: Color(0xFF3F51B5),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 15),

                // Informasi Durasi & Tanggal/Waktu Tidur
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        durasiText, 
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A237E),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "$formattedDate • $jamRange",
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),

                // Badge status di sebelah kanan
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    sleep.status, 
                    style: TextStyle(
                      color: statusColor, 
                      fontWeight: FontWeight.bold, 
                      fontSize: 11,
                    ),
                  ),
                ),
                const SizedBox(width: 6),

                // Indikator panah ke kanan
                const Icon(
                  Icons.chevron_right, 
                  color: Colors.grey,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}