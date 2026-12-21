import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:usage_stats/usage_stats.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/screentime_model.dart';
import '../service/notification_services.dart';

class ScreenTimeViewModel extends ChangeNotifier with WidgetsBindingObserver {
  int _dailySeconds = 0; 
  List<ScreenTimeModel> _history = [];
  bool _isReminderActive = false;
  Timer? _timer;
  
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // ID Tunggal khusus Screen Time agar berjalan stabil di background tanpa spam
  static const int _screenTimeReminderId = 888; 

  int get dailyMinutes => (_dailySeconds / 60).toInt();
  List<ScreenTimeModel> get history => _history;
  bool get isReminderActive => _isReminderActive;

  ScreenTimeViewModel() {
    WidgetsBinding.instance.addObserver(this);
    _init();
  }

  String get formattedDetailedDuration {
    int hours = _dailySeconds ~/ 3600;
    int minutes = (_dailySeconds % 3600) ~/ 60;
    int seconds = _dailySeconds % 60;

    if (hours > 0) {
      return "${hours}j ${minutes}m ${seconds}s";
    } else if (minutes > 0) {
      return "${minutes}m ${seconds}s";
    } else {
      return "${seconds}s";
    }
  }

  Future<void> _init() async {
    await _loadHistoryFromFirebase(); 
    await _loadLocalActiveSeconds(); 
    await _loadReminderStatus(); 
    await _checkNewDayAndResetIfNeeded(); 
    await _checkUsagePermissionAndFetch(); 
    
    // Cek dan pastikan history Firestore untuk jam berikutnya tetap ter-generate jika reminder aktif
    if (_isReminderActive) {
      await _scheduleScreenTimeHourlyReminders();
      await checkAndRefreshHourlyNotificationRecord();
    }

    _startTimer();
  }

  // Muat status reminder dari SharedPreferences
  Future<void> _loadReminderStatus() async {
    final prefs = await SharedPreferences.getInstance();
    _isReminderActive = prefs.getBool('screentime_reminder_active') ?? false;
    notifyListeners();
  }

  // Simpan detik lokal sementara agar tahan saat ditekan Back
  Future<void> _saveLocalActiveSeconds() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('active_seconds_cache', _dailySeconds);
  }

  Future<void> _loadLocalActiveSeconds() async {
    final prefs = await SharedPreferences.getInstance();
    _dailySeconds = prefs.getInt('active_seconds_cache') ?? 0;
    notifyListeners();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      _dailySeconds++;
      await _saveLocalActiveSeconds(); 
      
      DateTime now = DateTime.now();
      if (now.hour == 0 && now.minute == 0 && now.second == 0) {
        _handleMidnightReset(now);
      }
      
      notifyListeners();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    
    if (state == AppLifecycleState.resumed) {
      _startTimer();
      _checkUsagePermissionAndFetch(); 
      if (_isReminderActive) {
        checkAndRefreshHourlyNotificationRecord(); // Update history Firestore saat app dibuka kembali
      }
    } else if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      _timer?.cancel();
      _saveLocalActiveSeconds();
    }
  }

  Future<void> _checkNewDayAndResetIfNeeded() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? lastSavedDateStr = prefs.getString('last_screentime_date');
    
    DateTime now = DateTime.now();
    String todayStr = DateFormat('yyyy-MM-dd').format(now);

    if (lastSavedDateStr != null && lastSavedDateStr != todayStr) {
      DateTime yesterday = now.subtract(const Duration(days: 1));
      int finalMinsYesterday = (_dailySeconds / 60).toInt();

      String generatedId = DateTime.now().millisecondsSinceEpoch.toString();

      ScreenTimeModel newRecord = ScreenTimeModel(
        id: generatedId,
        totalMinutes: finalMinsYesterday > 0 ? finalMinsYesterday : 0, 
        date: yesterday,
        status: finalMinsYesterday > 360 ? "Over" : "Normal",
      );

      _history.insert(0, newRecord);
      await _saveRecordToFirebase(newRecord);
      
      _dailySeconds = 0; 
      await prefs.setInt('active_seconds_cache', 0);
    }

    await prefs.setString('last_screentime_date', todayStr);
  }

  Future<void> _handleMidnightReset(DateTime now) async {
    DateTime yesterday = now.subtract(const Duration(days: 1));
    int finalMinsYesterday = (_dailySeconds / 60).toInt();

    String generatedId = DateTime.now().millisecondsSinceEpoch.toString();

    ScreenTimeModel newRecord = ScreenTimeModel(
      id: generatedId,
      totalMinutes: finalMinsYesterday,
      date: yesterday,
      status: finalMinsYesterday > 360 ? "Over" : "Normal",
    );

    _history.insert(0, newRecord);
    await _saveRecordToFirebase(newRecord);
    _dailySeconds = 0; 
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('active_seconds_cache', 0);
    
    notifyListeners();
  }

  Future<void> _saveRecordToFirebase(ScreenTimeModel record) async {
    try {
      User? user = _auth.currentUser;
      if (user != null) {
        await _firestore
            .collection('users')
            .doc(user.uid)
            .collection('screentime_history')
            .doc(record.id)
            .set(record.toJson());
      }
    } catch (e) {
      debugPrint("Gagal simpan ke Firebase: $e");
    }
    await _saveHistoryToLocal();
  }

  Future<void> _loadHistoryFromFirebase() async {
    try {
      User? user = _auth.currentUser;
      if (user != null) {
        QuerySnapshot snapshot = await _firestore
            .collection('users')
            .doc(user.uid)
            .collection('screentime_history')
            .orderBy('date', descending: true)
            .get();

        _history = snapshot.docs.map((doc) {
          final data = doc.data() as Map<String, dynamic>;
          return ScreenTimeModel.fromJson(data, docId: doc.id);
        }).toList();

        notifyListeners();
        return;
      }
    } catch (e) {
      debugPrint("Gagal load dari Firebase, ambil dari lokal: $e");
    }

    await _loadHistoryFromLocal();
  }

  Future<void> _loadHistoryFromLocal() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? historyJson = prefs.getString('screen_time_history');
    if (historyJson != null) {
      List<dynamic> list = jsonDecode(historyJson);
      _history = list.map((item) => ScreenTimeModel.fromJson(item)).toList();
      notifyListeners();
    }
  }

  Future<void> _saveHistoryToLocal() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String encoded = jsonEncode(_history.map((e) => e.toJson()).toList());
    await prefs.setString('screen_time_history', encoded);
  }

  Future<void> _checkUsagePermissionAndFetch() async {
    try {
      bool isGranted = await UsageStats.checkUsagePermission() ?? false;
      if (!isGranted) return;

      DateTime now = DateTime.now();
      DateTime startOfDay = DateTime(now.year, now.month, now.day);

      List<UsageInfo> usage = await UsageStats.queryUsageStats(startOfDay, now);

      UsageInfo? myApp = usage.firstWhere(
        (i) => i.packageName == "com.d1apps.lifeassistant", 
        orElse: () => UsageInfo(totalTimeInForeground: "0"),
      );

      String timeInForeground = myApp.totalTimeInForeground ?? "0";
      int millis = int.tryParse(timeInForeground) ?? 0;
      
      int systemSeconds = (millis / 1000).toInt();
      if (systemSeconds > _dailySeconds) {
        _dailySeconds = systemSeconds;
        await _saveLocalActiveSeconds();
      }
      
      notifyListeners();
    } catch (e) {
      debugPrint("Error fetching usage stats: $e");
    }
  }

  Future<void> menuualSaveRecord() async {
    DateTime now = DateTime.now();
    DateTime today = DateTime(now.year, now.month, now.day);
    int currentMins = (_dailySeconds / 60).toInt();

    String generatedId = DateTime.now().millisecondsSinceEpoch.toString();

    ScreenTimeModel newRecord = ScreenTimeModel(
      id: generatedId,
      totalMinutes: currentMins > 0 ? currentMins : 0,
      date: today,
      status: currentMins > 360 ? "Over" : "Normal",
    );

    _history.insert(0, newRecord);
    await _saveRecordToFirebase(newRecord);
    notifyListeners();
  }

  // --- LOGIKA REMINDER TIAP JAM (BERJALAN TERUS TANPA BATAS) ---

  Future<void> toggleReminder(bool value) async {
    _isReminderActive = value;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('screentime_reminder_active', value);

    if (value) {
      await _scheduleScreenTimeHourlyReminders();
    } else {
      // Batalkan reminder background berdasarkan ID tunggal
      await LocalNotificationService.cancelNotification(_screenTimeReminderId);
      debugPrint("Screen Time Reminder dibatalkan.");
    }
  }

  Future<void> _scheduleScreenTimeHourlyReminders() async {
    if (!_isReminderActive) return;

    // 1. Batalkan jadwal lama terlebih dahulu agar fresh
    await LocalNotificationService.cancelNotification(_screenTimeReminderId);

    String title = "Pengingat Screen Time 📱";
    String body = "Sudah 1 jam nih, yuk istirahatkan sejenak mata dan pikiranmu!";

    // 2. Mendaftarkan alarm berulang tiap jam secara otomatis via plugin
    await LocalNotificationService.scheduleHourlyNotification(
      id: _screenTimeReminderId,
      title: title,
      body: body,
    );

    // 3. Catat target jam berikutnya ke Firestore
    await _saveNextHourNotificationToFirestore(title, body);

    debugPrint("Screen Time Hourly Reminders berhasil diaktifkan secara kontinu.");
  }

  // Helper untuk mencatat target 1 jam ke depan ke Firestore secara dinamis
  Future<void> _saveNextHourNotificationToFirestore(String title, String body) async {
    String? userId = _auth.currentUser?.uid;
    if (userId == null) return;

    DateTime targetTime = DateTime.now().add(const Duration(hours: 1));
    String formattedTime = DateFormat('HH:mm').format(targetTime);
    
    // Cek apakah data untuk jam tersebut sudah ada untuk menghindari duplikat
    var existingCheck = await FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('notification_history')
        .where('notify_title', isEqualTo: title)
        .where('notify_time', isEqualTo: formattedTime)
        .get();

    if (existingCheck.docs.isEmpty) {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('notification_history')
          .add({
        'notify_title': title,
        'notify_message': body,
        'notify_time': formattedTime,
        'notify_time_sort': Timestamp.fromDate(targetTime),
        'isRead': false,
      });
    }
  }

  // Fungsi publik untuk dipanggil saat app dibuka kembali, memastikan siklus history Firestore terus aman
  Future<void> checkAndRefreshHourlyNotificationRecord() async {
    if (!_isReminderActive) return;

    String title = "Pengingat Screen Time 📱";
    String body = "Sudah 1 jam nih, yuk istirahatkan sejenak mata dan pikiranmu!";

    await _saveNextHourNotificationToFirestore(title, body);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }
}