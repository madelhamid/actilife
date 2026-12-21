import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../models/sleep_model.dart';
import '../../../viewmodels/sleep_view_model.dart';
import '../Sleep/add_sleep_page.dart';


class SleepDetailPage extends StatelessWidget {
  final SleepModel sleep;

  const SleepDetailPage({
    super.key, 
    required this.sleep,
  });

  @override
  Widget build(BuildContext context) {
    // Format tanggal untuk teks di dalam Card ("26 Jul 2026")
    String formattedDateTitle = '';
    try {
      formattedDateTitle = DateFormat('dd MMM yyyy', 'id_ID').format(sleep.start_time);
    } catch (_) {
      formattedDateTitle = DateFormat('dd MMM yyyy', 'en_US').format(sleep.start_time);
    }

    // Hitung durasi jam dan menit
    int jam = sleep.durationInMinutes ~/ 60;
    int sisaMenit = sleep.durationInMinutes % 60;
    String durasiText = sisaMenit == 0 ? "${jam}j" : "${jam}j ${sisaMenit}m";

    // Format jam mulai & selesai
    String jamMulai = "${sleep.start_time.hour.toString().padLeft(2, '0')}:${sleep.start_time.minute.toString().padLeft(2, '0')}";
    String jamSelesai = "${sleep.end_time.hour.toString().padLeft(2, '0')}:${sleep.end_time.minute.toString().padLeft(2, '0')}";

    Color statusColor = (sleep.status.toLowerCase() == "baik") ? Colors.green : Colors.red;

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text(
          "Detail Tidur",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween, // Mendorong konten atas dan bawah terpisah maksimal
            children: [
              // Bagian Atas (Card Ringkasan & Card Detail Waktu)
              SingleChildScrollView(
                child: Column(
                  children: [
                    // Card Utama Ringkasan Tidur
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Tidur anda pada",
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            formattedDateTitle,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A237E),
                            ),
                          ),
                          const Divider(height: 30),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                "Total Waktu Tidur",
                                style: TextStyle(color: Colors.grey, fontSize: 15),
                              ),
                              Text(
                                durasiText,
                                style: const TextStyle(
                                  fontSize: 22, 
                                  fontWeight: FontWeight.bold, 
                                  color: Color(0xFF1A237E),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                "Status",
                                style: TextStyle(color: Colors.grey, fontSize: 15),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: statusColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  sleep.status,
                                  style: TextStyle(
                                    color: statusColor, 
                                    fontWeight: FontWeight.bold, 
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Card Detail Jam Mulai & Selesai
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Detail Waktu",
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          const Divider(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text("Jam Mulai Tidur", style: TextStyle(color: Colors.grey)),
                              Text(jamMulai, style: const TextStyle(fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text("Jam Bangun", style: TextStyle(color: Colors.grey)),
                              Text(jamSelesai, style: const TextStyle(fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Bagian Paling Bawah (Delete di Kiri, Edit di Kanan)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Tombol Delete (Kiri - Merah)
                    _buildBottomButton(Icons.delete, const Color(0xFF0056b3), () {
                      _showDeleteDialog(context);
                    }),
                    const SizedBox(width: 30),
                    // Tombol Edit (Kanan - Biru Khas)
                    _buildBottomButton(Icons.edit, const Color(0xFF0056b3), () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AddActivityPage(
                            initialData: sleep, // <-- Kirim data tidur saat ini ke form
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Style Button Bulat
  Widget _buildBottomButton(IconData icon, Color bgColor, VoidCallback onTap) => InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: bgColor,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: Colors.white, size: 28),
        ),
      );

  // Dialog Konfirmasi Hapus Data
  // Dialog Konfirmasi Hapus Data
  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Hapus Data Tidur"),
        content: const Text("Apakah Anda yakin ingin menghapus data tidur ini?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text("Batal"),
          ),
          TextButton(
            onPressed: () async {
              // Eksekusi hapus ke Firestore menggunakan ViewModel
              await context.read<SleepViewModel>().deleteSleep(sleep.sleep_id);

              Navigator.pop(dialogContext); // Tutup dialog
              Navigator.pop(context); // Kembali ke halaman list sebelumnya
            },
            child: const Text("Hapus", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}