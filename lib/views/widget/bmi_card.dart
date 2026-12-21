import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/bmi_model.dart';

class BmiCard extends StatelessWidget {
  final BmiModel bmiData;

  const BmiCard({super.key, required this.bmiData});

  @override
  Widget build(BuildContext context) {
    // Logika status BMI & warna badge-nya
    String status = bmiData.bmi < 18.5 
        ? "Kurus" 
        : bmiData.bmi < 25.0 
            ? "Normal" 
            : bmiData.bmi < 30.0 
                ? "Berat Berlebih" 
                : "Obesitas";

    Color statusColor = (bmiData.bmi >= 18.5 && bmiData.bmi < 25.0) 
        ? Colors.green 
        : Colors.orange; // Bisa disesuaikan warnanya sesuai status

    // Format tanggal (contoh: 26 Jul 2026)
    String formattedDate = '';
    try {
      formattedDate = DateFormat('dd MMM yyyy', 'en_US').format(bmiData.date);
    } catch (_) {
      formattedDate = bmiData.date.toString().substring(0, 10);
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
          // Icon lingkaran di kiri (senada dengan card lain)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: Color(0xFFEDE7F6), // Ungu muda
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.monitor_weight_outlined,
              color: Color(0xFF3F51B5),
              size: 24,
            ),
          ),
          const SizedBox(width: 15),

          // Informasi Utama (Nilai BMI, Tanggal, Tinggi/Berat)
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "${bmiData.bmi.toStringAsFixed(1)} - $status",
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A237E),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "$formattedDate • ${bmiData.height.toInt()} cm | ${bmiData.weight.toInt()} kg",
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),

          // Indikator panah ke kanan (menandakan ada detail page saat di-tap)
          const Icon(
            Icons.chevron_right, 
            color: Colors.grey,
            size: 20,
          ),
        ],
      ),
    );
  }
}