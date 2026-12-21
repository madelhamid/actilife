import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../viewmodels/sleep_view_model.dart';
import '../../../models/sleep_model.dart';

class AddActivityPage extends StatefulWidget {
  final SleepModel? initialData; // <-- Tambahan: Jika ada data, berarti mode edit

  const AddActivityPage({super.key, this.initialData});

  @override
  State<AddActivityPage> createState() => _AddActivityPageState();
}

class _AddActivityPageState extends State<AddActivityPage> {
  late DateTime _selectedDate;
  late DateTime _startTime;
  late DateTime _endTime;

  @override
  void initState() {
    super.initState();
    if (widget.initialData != null) {
      // Jika mode EDIT, isi state dengan data lama
      _selectedDate = widget.initialData!.start_time;
      _startTime = widget.initialData!.start_time;
      _endTime = widget.initialData!.end_time;
    } else {
      // Jika mode TAMBAH, gunakan default hari ini
      _selectedDate = DateTime.now();
      _startTime = DateTime.now();
      _endTime = DateTime.now().add(const Duration(hours: 1));
    }
  }

  // Menghitung durasi secara otomatis
  int get _durationInMinutes {
    final start = DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day, _startTime.hour, _startTime.minute);
    final end = DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day, _endTime.hour, _endTime.minute);
    
    // Jika jam bangun lebih kecil dari jam tidur, berarti bangunnya hari berikutnya
    DateTime finalEnd = end.isBefore(start) ? end.add(const Duration(days: 1)) : end;
    return finalEnd.difference(start).inMinutes;
  }

  @override
  Widget build(BuildContext context) {
    int duration = _durationInMinutes;
    bool isEditMode = widget.initialData != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditMode ? "Edit Catatan Tidur" : "Tambah Catatan Tidur"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildField("Tanggal", "${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}", () => _showDatePicker()),
            const SizedBox(height: 20),
            _buildField("Start Time", "${_startTime.hour.toString().padLeft(2, '0')}:${_startTime.minute.toString().padLeft(2, '0')}", () => _showTimePicker(true)),
            const SizedBox(height: 20),
            _buildField("End Time", "${_endTime.hour.toString().padLeft(2, '0')}:${_endTime.minute.toString().padLeft(2, '0')}", () => _showTimePicker(false)),
            
            const SizedBox(height: 30),
            _buildDurationCard(duration),
            
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0056b3)),
                onPressed: () async {
                  // 1. Ambil Tanggal mulai
                  DateTime startFull = DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day, _startTime.hour, _startTime.minute);
                  
                  // 2. Ambil Tanggal selesai
                  DateTime endFull = DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day, _endTime.hour, _endTime.minute);
                  
                  // 3. LOGIKA PENTING: Jika jam bangun LEBIH KECIL dari jam tidur, otomatis itu hari BESOKNYA
                  if (endFull.isBefore(startFull)) {
                    endFull = endFull.add(const Duration(days: 1));
                  }

                  final sleepVM = Provider.of<SleepViewModel>(context, listen: false);

                  if (isEditMode) {
                    // Panggil fungsi update jika mode edit
                    await sleepVM.updateSleep(
                      widget.initialData!.sleep_id, 
                      startFull, 
                      endFull, 
                      "Catatan Tidur"
                    );
                  } else {
                    // Panggil fungsi tambah jika mode tambah baru
                    await sleepVM.addSleep(
                      startFull, 
                      endFull, 
                      "Catatan Tidur"
                    );
                  }
                  
                  Navigator.pop(context); // Tutup halaman form
                },
                child: Text(
                  isEditMode ? "Simpan Perubahan" : "Simpan Catatan", 
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  // --- WIDGET HELPER ---
  Widget _buildField(String title, String value, VoidCallback onTap) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      InkWell(
        onTap: onTap, 
        child: Container(
          padding: const EdgeInsets.all(16), 
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300), 
            borderRadius: BorderRadius.circular(10),
          ), 
          child: Row(children: [Text(value, style: const TextStyle(fontSize: 16))]),
        ),
      ),
    ],
  );

  Widget _buildDurationCard(int duration) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(15)),
    child: Column(children: [
      const Text("DURASI TIDUR", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
      Text("${duration ~/ 60}j ${duration % 60}m", style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
    ]),
  );

  // --- CUPERTINO PICKER LOGIC ---
  void _showDatePicker() {
    showCupertinoModalPopup(
      context: context, 
      builder: (_) => Container(
        height: 250, 
        color: Colors.white, 
        child: Column(children: [
          SizedBox(
            height: 180, 
            child: CupertinoDatePicker(
              mode: CupertinoDatePickerMode.date, 
              initialDateTime: _selectedDate, 
              onDateTimeChanged: (val) => setState(() => _selectedDate = val),
            ),
          ),
          CupertinoButton(child: const Text('Selesai'), onPressed: () => Navigator.pop(context))
        ]),
      ),
    );
  }

  void _showTimePicker(bool isStart) {
    showCupertinoModalPopup(
      context: context, 
      builder: (_) => Container(
        height: 250, 
        color: Colors.white, 
        child: Column(children: [
          SizedBox(
            height: 180, 
            child: CupertinoDatePicker(
              mode: CupertinoDatePickerMode.time, 
              use24hFormat: true, 
              initialDateTime: isStart ? _startTime : _endTime, 
              onDateTimeChanged: (val) => setState(() => isStart ? _startTime = val : _endTime = val),
            ),
          ),
          CupertinoButton(child: const Text('Selesai'), onPressed: () => Navigator.pop(context))
        ]),
      ),
    );
  }
}