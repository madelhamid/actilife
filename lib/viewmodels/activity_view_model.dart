import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/activity_model.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import '../service/notification_services.dart';

class ActivityViewModel extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  List<ActivityModel> _activities = [];

  List<ActivityModel> get activities => _activities;

  String? _getCurrentUserId() {
    return FirebaseAuth.instance.currentUser?.uid;
  }

  // AMBIL DATA REALTIME
  void fetchActivities() async {
    String? userId = _getCurrentUserId();
    if (userId == null) {
      debugPrint("Gagal fetch activity: User belum login");
      return;
    }

    _db.collection('users').doc(userId).collection('activity_history')
        .orderBy('start_time', descending: false)
        .snapshots()
        .listen((snapshot) {
      _activities = snapshot.docs.map((doc) {
        var data = doc.data();
        return ActivityModel(
          activity_id: doc.id,
          activity_name: data['activity_name'] ?? '',
          start_time: (data['start_time'] as Timestamp).toDate(),
          end_time: (data['end_time'] as Timestamp).toDate(),
          reminders: List<String>.from(data['reminders'] ?? []),
          isDone: data['isDone'] ?? false,
        );
      }).toList();
      notifyListeners();
    });
  }

  List<ActivityModel> getActivitiesForDay(DateTime day) {
    return _activities.where((activity) {
      return isSameDay(activity.start_time, day);
    }).toList();
  }

  // GETTER UNTUK PENGINGAT AKTIF DI DASHBOARD
  List<ActivityModel> get activeRemindersForToday {
    final now = DateTime.now();
    
    return _activities.where((activity) {
      bool isToday = isSameDay(activity.start_time, now);
      bool isNotDone = !activity.isDone;
      return isToday && isNotDone;
    }).toList();
  }

  // TAMBAH DATA + NOTIFIKASI INSTAN & CHECKLIST REMINDERS TERJADWAL
  Future<void> addActivity(ActivityModel activity) async {
    String? userId = _getCurrentUserId();
    if (userId == null) return;

    // 1. Simpan data activity ke Firestore
    await _db.collection('users').doc(userId).collection('activity_history').add({
      'activity_name': activity.activity_name,
      'start_time': Timestamp.fromDate(activity.start_time),
      'end_time': Timestamp.fromDate(activity.end_time),
      'reminders': activity.reminders, 
      'isDone': activity.isDone,
    });

    String timeNow = DateFormat('HH:mm').format(DateTime.now());

    // 2. NOTIFIKASI INSTAN (Saat aktivitas berhasil dibuat)
    String titleInstant = "Aktivitas Baru Dibuat";
    String msgInstant = "Aktivitas '${activity.activity_name}' berhasil ditambahkan.";

    await LocalNotificationService.showNotification(
      id: DateTime.now().millisecond,
      title: titleInstant,
      body: msgInstant,
    );

    // Masuk ke riwayat saat dibuat
    await _db.collection('users').doc(userId).collection('notification_history').add({
      'notify_title': titleInstant,
      'notify_message': msgInstant,
      'notify_time': timeNow,
      'notify_time_sort': FieldValue.serverTimestamp(),
      'isRead': false,
    });

    // 3. PROSES CHECKLIST REMINDERS TERJADWAL
    DateTime startTime = activity.start_time;
    DateTime now = DateTime.now();
    int baseId = DateTime.now().millisecondsSinceEpoch ~/ 1000; 

    for (int i = 0; i < activity.reminders.length; i++) {
      String reminderText = activity.reminders[i];
      Duration? offsetDuration = _parseReminderToDuration(reminderText);
      
      if (offsetDuration != null) {
        // HITUNG WAKTU PENGINGAT:
        DateTime scheduledDate = startTime.subtract(offsetDuration);
        int uniqueId = baseId + i;

        String titleReminder = "Pengingat Aktivitas";
        String msgReminder = _getReminderMessage(activity.activity_name, reminderText);
        String formattedReminderTime = DateFormat('HH:mm').format(scheduledDate);

        // HITUNG SELISIH WAKTU DALAM DETIK ANTARA SEKARANG DAN JADWAL
        int differenceInSeconds = scheduledDate.difference(now).inSeconds;
        
        // Deteksi apakah ini reminder "Saat aktivitas mulai" (offset 0 menit)
        bool isStartNowReminder = offsetDuration.inMinutes == 0;

        // JIKA WAKTUNYA SUDAH LEWAT/DEKAT, ATAU "SAAT AKTIVITAS MULAI" DALAM RENTANG 1 MENIT
        if (differenceInSeconds <= 15 || (isStartNowReminder && differenceInSeconds <= 60)) {
          // 1. Tembak notifikasi instan secara langsung
          await LocalNotificationService.showNotification(
            id: uniqueId,
            title: titleReminder,
            body: msgReminder,
          );

          // 2. SIMPAN KE FIRESTORE NOTIFICATION_HISTORY
          await _db.collection('users').doc(userId).collection('notification_history').add({
            'notify_title': titleReminder,
            'notify_message': msgReminder,
            'notify_time': formattedReminderTime,
            'notify_time_sort': Timestamp.fromDate(scheduledDate), 
            'isRead': false,
          });

          debugPrint("Reminder '${activity.activity_name}' ($reminderText) langsung dieksekusi dan dicatat ke Firestore!");

        } else {
          // Jika masih jauh di masa depan, jadwalkan pakai package local notification
          await LocalNotificationService.scheduleNotification(
            id: uniqueId,
            title: titleReminder,
            body: msgReminder,
            scheduledTime: scheduledDate,
          );

          // Simpan ke Firestore notification_history
          await _db.collection('users').doc(userId).collection('notification_history').add({
            'notify_title': titleReminder,
            'notify_message': msgReminder,
            'notify_time': formattedReminderTime,
            'notify_time_sort': Timestamp.fromDate(scheduledDate), 
            'isRead': false,
          });

          debugPrint("Berhasil menjadwalkan reminder '${activity.activity_name}' pada: $scheduledDate");
        }
      }
    }
  }

  // --- HELPER 1: Mengubah teks pilihan checklist menjadi Durasi ---
  Duration? _parseReminderToDuration(String text) {
    String lowerText = text.toLowerCase().trim();
    
    if (lowerText.contains('saat aktivitas mulai')) {
      return const Duration(minutes: 0);
    } else if (lowerText.contains('5 menit')) {
      return const Duration(minutes: 5);
    } else if (lowerText.contains('10 menit')) {
      return const Duration(minutes: 10);
    } else if (lowerText.contains('15 menit')) {
      return const Duration(minutes: 15);
    } else if (lowerText.contains('30 menit')) {
      return const Duration(minutes: 30);
    } else if (lowerText.contains('1 jam')) {
      return const Duration(hours: 1);
    } else if (lowerText.contains('1 hari')) {
      return const Duration(days: 1);
    } else if (lowerText.contains('3 hari')) {
      return const Duration(days: 3);
    } else if (lowerText.contains('5 hari')) {
      return const Duration(days: 5);
    } else if (lowerText.contains('1 minggu')) {
      return const Duration(days: 7);
    }
    return null;
  }

  // --- HELPER 2: Membuat teks pesan notifikasi yang rapi & bersih ---
  String _getReminderMessage(String activityName, String reminderText) {
    String lowerText = reminderText.toLowerCase().trim();
    
    if (lowerText.contains('saat aktivitas') || lowerText.contains('dimulai sekarang')) {
      return "Aktivitas '$activityName' dimulai sekarang!";
    } else {
      String cleanTime = reminderText.replaceAll(RegExp('sebelum aktivitas', caseSensitive: false), '').trim();
      return "Waktunya bersiap! Aktivitas '$activityName' akan mulai dalam $cleanTime.";
    }
  }

  // UPDATE DATA
  Future<void> updateActivity(String id, ActivityModel updatedActivity) async {
    String? userId = _getCurrentUserId();
    if (userId == null) return;

    await _db.collection('users').doc(userId).collection('activity_history')
        .doc(id)
        .update({
      'activity_name': updatedActivity.activity_name,
      'start_time': Timestamp.fromDate(updatedActivity.start_time),
      'end_time': Timestamp.fromDate(updatedActivity.end_time),
      'reminders': updatedActivity.reminders,
      'isDone': updatedActivity.isDone,
    });
  }

  // TOGGLE DONE
  Future<void> toggleActivityDone(String id, bool currentValue) async {
    String? userId = _getCurrentUserId();
    if (userId == null) return;

    await _db.collection('users').doc(userId).collection('activity_history')
        .doc(id)
        .update({'isDone': !currentValue});
  }

  // HAPUS DATA
  Future<void> deleteActivity(String id) async {
    String? userId = _getCurrentUserId();
    if (userId == null) return;

    await _db.collection('users').doc(userId).collection('activity_history')
        .doc(id)
        .delete();
  }
}