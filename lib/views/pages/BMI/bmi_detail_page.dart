import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../models/bmi_model.dart';
import 'add_bmi_page.dart';
import '../../../viewmodels/bmi_view_model.dart';

class BmiDetailPage extends StatelessWidget {
  final BmiModel bmiData;
  final int index;

  const BmiDetailPage({super.key, required this.bmiData, required this.index});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Detail BMI", style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Bagian Konten Atas
              Column(
                children: [
                  _buildMainBmiCard(),
                  const SizedBox(height: 20),
                  _buildDetailGrid(),
                ],
              ),

              // Bagian Tombol di Paling Bawah (Delete di Kiri, Edit di Kanan)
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
                          builder: (context) => AddBmiPage(
                            initialData: bmiData, // Kirim data lama
                            index: index,        // Kirim index-nya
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
        title: const Text("Hapus Data BMI"),
        content: const Text("Apakah Anda yakin ingin menghapus data BMI ini?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text("Batal"),
          ),
          TextButton(
            onPressed: () async {
              // 1. Panggil ViewModel untuk hapus data berdasarkan ID dari Firestore
              await context.read<BmiViewModel>().deleteBmi(bmiData.id);

              // 2. Tutup Dialog
              Navigator.pop(dialogContext); 

              // 3. Kembali ke halaman sebelumnya (List / Dashboard)
              Navigator.pop(context); 
            },
            child: const Text("Hapus", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Widget _buildMainBmiCard() => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(30),
    decoration: BoxDecoration(
      color: Colors.blue.shade50,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Column(
      children: [
        const Text("BMI Anda saat ini", style: TextStyle(fontSize: 16, color: Colors.blue)),
        const SizedBox(height: 10),
        Text(bmiData.bmi.toStringAsFixed(1), 
             style: const TextStyle(fontSize: 60, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
          child: Text(
            bmiData.bmi < 18.5 ? "Underweight" : 
            bmiData.bmi < 25 ? "Normal" : 
            bmiData.bmi < 30 ? "Overweight" : "Obese",
            style: const TextStyle(fontWeight: FontWeight.bold)
          ),
        ),
      ],
    ),
  );

  Widget _buildDetailGrid() => Row(
    children: [
      Expanded(child: _infoBox("Tinggi (cm)", "${bmiData.height.toInt()}")),
      const SizedBox(width: 15),
      Expanded(child: _infoBox("Berat (kg)", "${bmiData.weight.toInt()}")),
    ],
  );

  Widget _infoBox(String label, String value) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      border: Border.all(color: Colors.grey.shade200),
      borderRadius: BorderRadius.circular(15),
    ),
    child: Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 5),
        Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      ],
    ),
  );
}