import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Tambahkan import intl
import '../../models/screentime_model.dart';

class ScreenTimeCard extends StatelessWidget {
  final ScreenTimeModel data;

  const ScreenTimeCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    // Format durasi dari total menit ke Jam & Menit
    int hours = data.totalMinutes ~/ 60;
    int minutes = data.totalMinutes % 60;
    String durationText = hours > 0 ? "${hours}j ${minutes}m" : "${minutes}m";

    // Format tanggal menjadi "26 Jul 2026"
    String formattedDate = '';
    try {
      formattedDate = DateFormat('dd MMM yyyy', 'en_US').format(data.date);
    } catch (_) {
      formattedDate = data.date.toString().substring(0, 10);
    }

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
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
              Icons.smartphone_outlined,
              color: Color(0xFF3F51B5),
              size: 24,
            ),
          ),
          const SizedBox(width: 15),

          // Informasi Durasi & Tanggal/Waktu
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  durationText, 
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A237E),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "$formattedDate • 00:00 - 23:59",
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}