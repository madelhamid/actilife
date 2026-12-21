import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../viewmodels/walking_view_model.dart';
import '../../widget/walking_card.dart';

class WalkingAllHistoryPage extends StatefulWidget {
  const WalkingAllHistoryPage({super.key});

  @override
  State<WalkingAllHistoryPage> createState() => _WalkingAllHistoryPageState();
}

class _WalkingAllHistoryPageState extends State<WalkingAllHistoryPage> {
  DateTime? _startDate;
  DateTime? _endDate;

  // Fungsi opsional kalau lu butuh hapus error/state lain
  void clearErrors() {
    // Kosongkan jika tidak ada error state lain yang perlu di-clear
  }

  // Fungsi Cupertino Date Picker milik lu
  void _showDatePicker(bool isStart) {
    DateTime initial = isStart ? (_startDate ?? DateTime.now()) : (_endDate ?? DateTime.now());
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
                initialDateTime: initial,
                minimumYear: 2023,
                maximumYear: 2030,
                onDateTimeChanged: (val) => setState(() {
                  clearErrors();
                  isStart ? _startDate = val : _endDate = val;
                }),
              ),
            ),
            CupertinoButton(
              child: const Text('Selesai'), 
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  // Reset filter tanggal
  void _resetFilter() {
    setState(() {
      _startDate = null;
      _endDate = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<WalkingViewModel>(context);

    // Filter riwayat langkah berdasarkan String tanggal dari model
    final filteredHistory = vm.history.where((item) {
      DateTime? itemDate;
      String rawDate = item.date.trim();

      // Mapping/Parsing String tanggal dari Firestore ke DateTime untuk keperluan filter
      try {
        itemDate = DateFormat('dd MMM yyyy', 'en_US').parse(rawDate);
      } catch (_) {
        try {
          itemDate = DateTime.parse(rawDate);
        } catch (_) {
          itemDate = null;
        }
      }

      if (itemDate == null) return false;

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
        title: const Text("Semua Riwayat Langkah", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // Bagian Filter Tanggal UI
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: CupertinoButton(
                      padding: EdgeInsets.zero,
                      onPressed: () => _showDatePicker(true),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(CupertinoIcons.calendar, size: 16, color: CupertinoColors.activeBlue),
                          const SizedBox(width: 6),
                          Text(
                            _startDate == null ? "Dari Tanggal" : DateFormat('dd/MM/yyyy').format(_startDate!),
                            style: const TextStyle(fontSize: 12, color: CupertinoColors.black, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Text("-", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                  Expanded(
                    child: CupertinoButton(
                      padding: EdgeInsets.zero,
                      onPressed: () => _showDatePicker(false),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(CupertinoIcons.calendar, size: 16, color: CupertinoColors.activeBlue),
                          const SizedBox(width: 6),
                          Text(
                            _endDate == null ? "Sampai" : DateFormat('dd/MM/yyyy').format(_endDate!),
                            style: const TextStyle(fontSize: 12, color: CupertinoColors.black, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_startDate != null || _endDate != null)
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.red, size: 20),
                      onPressed: _resetFilter,
                      tooltip: "Reset Filter",
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Daftar List Riwayat
            Expanded(
              child: filteredHistory.isEmpty
                  ? const Center(
                      child: Text(
                        "Tidak ada riwayat langkah pada rentang tanggal ini.",
                        style: TextStyle(color: Colors.grey),
                        textAlign: TextAlign.center,
                      ),
                    )
                  : ListView.builder(
                      itemCount: filteredHistory.length,
                      itemBuilder: (context, i) {
                        return WalkingCard(data: filteredHistory[i]);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}