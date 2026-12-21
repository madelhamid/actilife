import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/walking_model.dart';
import '../service/notification_services.dart'; 

class WalkingViewModel extends ChangeNotifier with WidgetsBindingObserver {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  
  int _currentTotalSteps = 0;
  int _baselineSteps = 0; 
  int _dailyStepsCache = 0; 
  List<WalkingModel> _history = [];
  bool _isReminderActive = true;
  Timer? _timer;

  // ID tetap untuk pengingat walking berulang (1 jam sekali)
  static const int _walkingReminderId = 900001;

  // Getter langkah harian yang aman dari cache lokal
  int get dailySteps => _dailyStepsCache > 0 ? _dailyStepsCache : (_currentTotalSteps - _baselineSteps).clamp(0, 99999);
  List<WalkingModel> get history => _history;
  bool get isReminderActive => _isReminderActive;

  StreamSubscription? _walkingSubscription;

  WalkingViewModel() {
    WidgetsBinding.instance.addObserver(this);
    _init();
  }

  String? _getCurrentUserId() {
    return FirebaseAuth.instance.currentUser?.uid;
  }

  Future<void> _init() async {
    await _loadHistoryFromFirebase();
    await _loadLocalActiveSteps(); 
    await _loadReminderPreference();
    await _checkNewDayAndResetIfNeeded(); 
    
    // Cek dan pastikan history Firestore untuk jam berikutnya tetap ter-generate jika reminder aktif
    if (_isReminderActive) {
      await _scheduleWalkingHourlyReminders();
      await checkAndRefreshHourlyNotificationRecord();
    }
    
    if (await Permission.activityRecognition.request().isGranted) {
      _walkingSubscription = Pedometer.stepCountStream.listen(onStepCount, onError: onStepError);
    }
    
    // Mulai timer detik per detik untuk memantau jam 00:00:00
    _startTimer();
  }

  // Load status reminder terakhir dari SharedPreferences
  Future<void> _loadReminderPreference() async {
    String? userId = _getCurrentUserId();
    if (userId == null) return;

    final prefs = await SharedPreferences.getInstance();
    _isReminderActive = prefs.getBool('walking_reminder_active_$userId') ?? true;
    notifyListeners();
  }

  // Menyimpan cache langkah lokal agar tahan saat ditekan Back / close app
  Future<void> _saveLocalActiveSteps() async {
    String? userId = _getCurrentUserId();
    if (userId == null) return;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('walking_active_steps_cache_$userId', _dailyStepsCache);
    await prefs.setInt('baseline_steps_$userId', _baselineSteps);
  }

  Future<void> _loadLocalActiveSteps() async {
    String? userId = _getCurrentUserId();
    if (userId == null) return;

    final prefs = await SharedPreferences.getInstance();
    _dailyStepsCache = prefs.getInt('walking_active_steps_cache_$userId') ?? 0;
    _baselineSteps = prefs.getInt('baseline_steps_$userId') ?? 0;
    notifyListeners();
  }

  // Timer per detik memantau pergantian jam 00:00:00
  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      DateTime now = DateTime.now();
      
      // Pas nyentuh pukul 00:00:00, jalankan reset dan simpan ke Firebase
      if (now.hour == 0 && now.minute == 0 && now.second == 0) {
        await _handleMidnightReset(now);
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    
    if (state == AppLifecycleState.resumed) {
      _startTimer();
      _checkNewDayAndResetIfNeeded(); // Sinkronisasi ulang saat app dibuka lagi
      if (_isReminderActive) {
        checkAndRefreshHourlyNotificationRecord(); // Update history Firestore saat app dibuka kembali
      }
    } else if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      _timer?.cancel();
      _saveLocalActiveSteps();
    }
  }

  void onStepCount(StepCount event) async {
    debugPrint("DATA STEP MASUK: ${event.steps}");
    
    _currentTotalSteps = event.steps;

    // Inisialisasi baseline pertama kali jika masih 0
    if (_baselineSteps == 0 && _currentTotalSteps > 0) {
      _baselineSteps = _currentTotalSteps;
    }

    // Hitung langkah harian aktif & simpan ke cache lokal
    _dailyStepsCache = (_currentTotalSteps - _baselineSteps).clamp(0, 99999);
    await _saveLocalActiveSteps();

    notifyListeners();
  }

  // Pengecekan jika aplikasi dibuka dan ternyata sudah melewati hari kemarin
  Future<void> _checkNewDayAndResetIfNeeded() async {
    String? userId = _getCurrentUserId();
    if (userId == null) return;

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? lastSavedDateStr = prefs.getString('last_walking_date_$userId');
    
    DateTime now = DateTime.now();
    String todayStr = DateFormat('yyyy-MM-dd').format(now);

    if (lastSavedDateStr != null && lastSavedDateStr != todayStr) {
      DateTime yesterday = now.subtract(const Duration(days: 1));
      int finalStepsYesterday = _dailyStepsCache;

      String generatedId = DateTime.now().millisecondsSinceEpoch.toString();
      String formattedDate = DateFormat('dd MMM yyyy').format(yesterday);

      WalkingModel newRecord = WalkingModel(
        id: generatedId,
        steps: finalStepsYesterday > 0 ? finalStepsYesterday : 0,
        date: formattedDate,
      );

      _history.insert(0, newRecord);
      await _saveRecordToFirebase(newRecord);
      
      // Reset untuk hari baru
      _dailyStepsCache = 0;
      _baselineSteps = _currentTotalSteps; 
      
      await prefs.setInt('walking_active_steps_cache_$userId', 0);
      await prefs.setInt('baseline_steps_$userId', _baselineSteps);
    }

    await prefs.setString('last_walking_date_$userId', todayStr);
    notifyListeners();
  }

  // Fungsi yang dipanggil persis saat timer mendeteksi pukul 00:00:00
  Future<void> _handleMidnightReset(DateTime now) async {
    String? userId = _getCurrentUserId();
    if (userId == null) return;

    DateTime yesterday = now.subtract(const Duration(days: 1));
    int finalStepsYesterday = _dailyStepsCache;

    String generatedId = DateTime.now().millisecondsSinceEpoch.toString();
    String formattedDate = DateFormat('dd MMM yyyy').format(yesterday);

    WalkingModel newRecord = WalkingModel(
      id: generatedId,
      steps: finalStepsYesterday,
      date: formattedDate,
    );

    _history.insert(0, newRecord);
    await _saveRecordToFirebase(newRecord);

    // Reset nilai untuk hari baru
    _dailyStepsCache = 0;
    _baselineSteps = _currentTotalSteps; 
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('walking_active_steps_cache_$userId', 0);
    await prefs.setInt('baseline_steps_$userId', _baselineSteps);
    await prefs.setString('last_walking_date_$userId', DateFormat('yyyy-MM-dd').format(now));
    
    notifyListeners();
  }

  Future<void> _saveRecordToFirebase(WalkingModel record) async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await _db
            .collection('users')
            .doc(user.uid)
            .collection('walking_history')
            .doc(record.id)
            .set({
          'steps': record.steps,
          'date': record.date,
        });
        debugPrint("SUKSES SIMPAN WALKING KE FIREBASE!");
      }
    } catch (e) {
      debugPrint("Gagal simpan walking ke Firebase: $e");
    }
  }

  Future<void> _loadHistoryFromFirebase() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        QuerySnapshot snapshot = await _db
            .collection('users')
            .doc(user.uid)
            .collection('walking_history')
            .get();

        _history = snapshot.docs.map((doc) {
          return WalkingModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
        }).toList();

        notifyListeners();
      }
    } catch (e) {
      debugPrint("Gagal load walking history dari Firebase: $e");
    }
  }

  void onStepError(error) => debugPrint("Error step: $error");

  // --- LOGIKA REMINDER TIAP JAM ---

  Future<void> _scheduleWalkingHourlyReminders() async {
    if (!_isReminderActive) return;

    await LocalNotificationService.cancelNotification(_walkingReminderId);

    String title = "Pengingat Walking 🚶‍♂️";
    String body = "Sudah 1 jam berlalu! Yuk, bangun dan gerakkan kaki untuk capai target langkahmu.";

    await LocalNotificationService.scheduleHourlyNotification(
      id: _walkingReminderId,
      title: title,
      body: body,
    );

    await _saveNextHourNotificationToFirestore(title, body);

    debugPrint("Walking Hourly Reminders berhasil diaktifkan secara kontinu.");
  }

  Future<void> _saveNextHourNotificationToFirestore(String title, String body) async {
    String? userId = _getCurrentUserId();
    if (userId == null) return;

    DateTime targetTime = DateTime.now().add(const Duration(hours: 1));
    String formattedTime = DateFormat('HH:mm').format(targetTime);
    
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

  Future<void> checkAndRefreshHourlyNotificationRecord() async {
    if (!_isReminderActive) return;

    String title = "Pengingat Walking 🚶‍♂️";
    String body = "Sudah 1 jam berlalu! Yuk, bangun dan gerakkan kaki untuk capai target langkahmu.";

    await _saveNextHourNotificationToFirestore(title, body);
  }

  Future<void> toggleReminder(bool value) async {
    _isReminderActive = value;
    
    final prefs = await SharedPreferences.getInstance();
    String? userId = _getCurrentUserId();
    if (userId != null) {
      await prefs.setBool('walking_reminder_active_$userId', value);
    }

    if (value) {
      await _scheduleWalkingHourlyReminders();
    } else {
      await LocalNotificationService.cancelNotification(_walkingReminderId);
    }
    
    notifyListeners();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _walkingSubscription?.cancel();
    _timer?.cancel();
    super.dispose();
  }
}