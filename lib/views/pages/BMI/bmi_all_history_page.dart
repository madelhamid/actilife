import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../viewmodels/bmi_view_model.dart';
import '../../widget/bmi_card.dart';
import 'bmi_detail_page.dart';

class BmiAllHistoryPage extends StatefulWidget {
  const BmiAllHistoryPage({super.key});

  @override
  State<BmiAllHistoryPage> createState() => _BmiAllHistoryPageState();
}

class _BmiAllHistoryPageState extends State<BmiAllHistoryPage> {
  // Variabel untuk menampung rentang tanggal filter
  DateTime? _startDate;
  DateTime? _endDate;

  // Fungsi Cupertino Date Picker
  void _showDatePicker({required bool isStartDate}) {
    DateTime tempDate = isStartDate ? (_startDate ?? DateTime.now()) : (_endDate ?? DateTime.now());
    
    showCupertinoModalPopup(
      context: context, 
      builder: (_) => Container(
        height: 250, 
        color: Colors.white, 
        child: Column(
          children: [
            SizedBox(
              height: 180, 
              child: CupertinoDatePicker(
                mode: CupertinoDatePickerMode.date, 
                initialDateTime: tempDate,
                minimumYear: 2023,
                maximumYear: 2030,
                onDateTimeChanged: (val) {
                  tempDate = val;
                },
              ),
            ),
            CupertinoButton(
              child: const Text('Selesai'), 
              onPressed: () {
                setState(() {
                  if (isStartDate) {
                    _startDate = tempDate;
                  } else {
                    _endDate = tempDate;
                  }
                });
                Navigator.pop(context);
              },
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<BmiViewModel>();
    
    // Logika Filter Data berdasarkan String tanggal dari model
    // Logika Filter Data BMI (Karena item.date sudah DateTime, langsung bandingkan)
    final filteredHistory = viewModel.history.where((item) {
      // Pastikan item.date valid
      DateTime itemDate = item.date;
      final normalizedItemDate = DateTime(itemDate.year, itemDate.month, itemDate.day);

      // Filter Dari Tanggal
      if (_startDate != null) {
        final normalizedStart = DateTime(_startDate!.year, _startDate!.month, _startDate!.day);
        if (normalizedItemDate.isBefore(normalizedStart)) return false;
      }

      // Filter Sampai Tanggal
      if (_endDate != null) {
        final normalizedEnd = DateTime(_endDate!.year, _endDate!.month, _endDate!.day);
        if (normalizedItemDate.isAfter(normalizedEnd)) return false;
      }

      return true;
    }).toList();

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text("Semua Riwayat BMI", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // --- BAGIAN FILTER TANGGAL (GAYA PERSIS SEPERTI GAMBAR) ---
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.shade200),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.05),
                    spreadRadius: 2,
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Tombol Dari Tanggal
                  Expanded(
                    child: CupertinoButton(
                      padding: EdgeInsets.zero,
                      onPressed: () => _showDatePicker(isStartDate: true),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(CupertinoIcons.calendar, size: 18, color: CupertinoColors.activeBlue),
                          const SizedBox(width: 8),
                          Text(
                            _startDate == null ? "Dari Tanggal" : DateFormat('dd/MM/yyyy').format(_startDate!),
                            style: TextStyle(
                              fontSize: 13, 
                              fontWeight: FontWeight.w500, 
                              color: _startDate == null ? Colors.black87 : CupertinoColors.activeBlue,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  // Tanda Pemisah Strip (-)
                  const Text("-", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 16)),
                  
                  // Tombol Sampai Tanggal
                  Expanded(
                    child: CupertinoButton(
                      padding: EdgeInsets.zero,
                      onPressed: () => _showDatePicker(isStartDate: false),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(CupertinoIcons.calendar, size: 18, color: CupertinoColors.activeBlue),
                          const SizedBox(width: 8),
                          Text(
                            _endDate == null ? "Sampai" : DateFormat('dd/MM/yyyy').format(_endDate!),
                            style: TextStyle(
                              fontSize: 13, 
                              fontWeight: FontWeight.w500, 
                              color: _endDate == null ? Colors.black87 : CupertinoColors.activeBlue,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Tombol Reset (Muncul otomatis kalau salah satu tanggal terisi)
                  if (_startDate != null || _endDate != null) ...[
                    const SizedBox(width: 4),
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _startDate = null;
                          _endDate = null;
                        });
                      },
                      child: const Icon(Icons.close, color: Colors.red, size: 20),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),

            // --- BAGIAN LIST RIWAYAT ---
            Expanded(
              child: filteredHistory.isEmpty
                  ? const Center(
                      child: Text(
                        "Tidak ada riwayat pada rentang tanggal ini",
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                  : ListView.builder(
                      itemCount: filteredHistory.length,
                      itemBuilder: (context, index) {
                        final item = filteredHistory[index];
                        return InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => BmiDetailPage(bmiData: item, index: index),
                              ),
                            );
                          },
                          child: BmiCard(bmiData: item),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}