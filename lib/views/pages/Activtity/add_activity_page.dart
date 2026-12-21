import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../viewmodels/activity_view_model.dart';
import '../../../models/activity_model.dart';

class AddActivityPage extends StatefulWidget {
  final ActivityModel? activityToEdit;
  const AddActivityPage({super.key, this.activityToEdit});

  @override
  State<AddActivityPage> createState() => _AddActivityPageState();
}

class _AddActivityPageState extends State<AddActivityPage> {
  final TextEditingController namaController = TextEditingController();
  DateTime? _startDate, _startTime, _endDate, _endTime;
  String? namaError, waktuError, reminderError;

  final Map<String, bool> _reminders = {
    "Saat aktivitas dimulai": false,
    "5 menit sebelum aktivitas": false,
    "10 menit sebelum aktivitas": false,
    "15 menit sebelum aktivitas": false,
    "30 menit sebelum aktivitas": false,
    "1 jam sebelum aktivitas": false,
    "1 hari sebelum aktivitas": false,
    "3 hari sebelum aktivitas": false,
    "5 hari sebelum aktivitas": false,
    "1 minggu sebelum aktivitas": false,
  };

  @override
  void initState() {
    super.initState();
    // Kalau ada data yang dikirim (Mode Edit), isi form-nya
    if (widget.activityToEdit != null) {
      final act = widget.activityToEdit!;
      namaController.text = act.activity_name;
      _startDate = act.start_time;
      _startTime = act.start_time;
      _endDate = act.end_time;
      _endTime = act.end_time;
      
      // Update checkbox pengingat
      for (var reminder in act.reminders) {
        if (_reminders.containsKey(reminder)) {
          _reminders[reminder] = true;
        }
      }
    }
  }

  void clearErrors() => setState(() {
        namaError = null;
        waktuError = null;
        reminderError = null;
      });

  void _showDatePicker(bool isStart) {
    DateTime initial = isStart ? (_startDate ?? DateTime.now()) : (_endDate ?? DateTime.now());
    showCupertinoModalPopup(
      context: context,
      builder: (_) => Container(
        height: 250, color: Colors.white,
        child: Column(children: [
          SizedBox(height: 180, child: CupertinoDatePicker(
            mode: CupertinoDatePickerMode.date,
            initialDateTime: initial,
            onDateTimeChanged: (val) => setState(() {
              clearErrors();
              isStart ? _startDate = val : _endDate = val;
            }),
          )),
          CupertinoButton(child: const Text('Selesai'), onPressed: () => Navigator.pop(context))
        ]),
      ),
    );
  }

  void _showTimePicker(bool isStart) {
    DateTime initial = isStart ? (_startTime ?? DateTime.now()) : (_endTime ?? DateTime.now());
    showCupertinoModalPopup(
      context: context,
      builder: (_) => Container(
        height: 250, color: Colors.white,
        child: Column(children: [
          SizedBox(height: 180, child: CupertinoDatePicker(
            mode: CupertinoDatePickerMode.time,
            use24hFormat: true,
            initialDateTime: initial,
            onDateTimeChanged: (val) => setState(() {
              clearErrors();
              isStart ? _startTime = val : _endTime = val;
            }),
          )),
          CupertinoButton(child: const Text('Selesai'), onPressed: () => Navigator.pop(context))
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          widget.activityToEdit == null ? "Aktivitas Baru" : "Edit Aktivitas",
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text("Nama Aktivitas", style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          TextField(
            controller: namaController,
            onChanged: (_) => clearErrors(),
            decoration: InputDecoration(
              hintText: "Contoh: Meeting dengan Tim",
              filled: true, fillColor: Colors.grey[100],
              errorText: namaError,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 20),
          _buildTimeSelector("Waktu Mulai", _startDate, _startTime, () => _showDatePicker(true), () => _showTimePicker(true)),
          const SizedBox(height: 15),
          _buildTimeSelector("Waktu Selesai", _endDate, _endTime, () => _showDatePicker(false), () => _showTimePicker(false)),
          if (waktuError != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(waktuError!, style: const TextStyle(color: Colors.red, fontSize: 12))),
          const SizedBox(height: 20),
          const Text("Pilih Pengingat", style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          ..._reminders.entries.map((entry) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              border: Border.all(color: (reminderError != null) ? Colors.red : (entry.value ? const Color(0xFF0056b3) : Colors.grey.shade300), width: (reminderError != null) ? 2 : 1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: CheckboxListTile(
              title: Text(entry.key),
              value: entry.value,
              controlAffinity: ListTileControlAffinity.trailing,
              activeColor: const Color(0xFF0056b3),
              onChanged: (val) {
                clearErrors();
                setState(() => _reminders[entry.key] = val ?? false);
              },
            ),
          )).toList(),
          if (reminderError != null) Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(reminderError!, style: const TextStyle(color: Colors.red, fontSize: 12))),
          SizedBox(
            width: double.infinity, height: 50,
            child: ElevatedButton(
              onPressed: () {
                setState(() {
                  namaError = namaController.text.isEmpty ? "Nama wajib diisi" : null;
                  waktuError = (_startDate == null || _startTime == null || _endDate == null || _endTime == null) ? "Lengkapi tanggal & waktu" : null;
                  reminderError = !_reminders.containsValue(true) ? "Pilih minimal satu pengingat" : null;
                });

                if (namaError == null && waktuError == null && reminderError == null) {
                  final updatedActivity = ActivityModel(
                    activity_id: widget.activityToEdit?.activity_id ?? DateTime.now().toString(), // Pakai ID lama kalau edit
                    activity_name: namaController.text,
                    start_time: DateTime(_startDate!.year, _startDate!.month, _startDate!.day, _startTime!.hour, _startTime!.minute),
                    end_time: DateTime(_endDate!.year, _endDate!.month, _endDate!.day, _endTime!.hour, _endTime!.minute),
                    reminders: _reminders.entries.where((e) => e.value).map((e) => e.key).toList(),
                  );

                  if (widget.activityToEdit == null) {
                    Provider.of<ActivityViewModel>(context, listen: false).addActivity(updatedActivity);
                  } else {
                    Provider.of<ActivityViewModel>(context, listen: false).updateActivity(widget.activityToEdit!.activity_id, updatedActivity);
                  }
                  
                  Navigator.pop(context);
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0056b3), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              child: const Text("Simpan Jadwal", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _buildTimeSelector(String label, DateTime? date, DateTime? time, VoidCallback onDateTap, VoidCallback onTimeTap) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      Row(children: [
        Expanded(child: InkWell(onTap: onDateTap, child: _smallButton(date == null ? "Tanggal" : DateFormat('dd MMM yyyy').format(date)))),
        const SizedBox(width: 10),
        Expanded(child: InkWell(onTap: onTimeTap, child: _smallButton(time == null ? "Jam" : DateFormat('HH:mm').format(time)))),
      ]),
    ]);
  }

  Widget _smallButton(String text) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(12), border: waktuError != null ? Border.all(color: Colors.red, width: 2) : null),
      child: Row(children: [Icon(Icons.access_time, size: 16, color: Colors.grey), SizedBox(width: 8), Text(text)]),
    );
  }
}