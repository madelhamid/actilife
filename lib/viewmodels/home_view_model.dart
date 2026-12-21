import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HomeViewModel extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  int completedTasks = 0;
  int totalTasks = 0;
  int todaySteps = 0;
  String latestSleep = "0j 00m";
  String latestBmi = "0.0";
  String bmiCategory = "-";
  String todayScreenTime = "0j 00m";
  double screenTimeProgress = 0.0;
  bool isLoading = true;

  final List<StreamSubscription> _subscriptions = [];

  void initDashboardData(String userId) {
    // Ambil batas awal dan akhir hari ini (00:00:00 sampai 23:59:59)
    DateTime now = DateTime.now();
    DateTime startOfDay = DateTime(now.year, now.month, now.day);
    DateTime endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);

    // 1. Stream Progress Tugas Harian (DIUBAH DARI 'date' KE 'start_time')
    _subscriptions.add(
      _firestore
          .collection('users')
          .doc(userId)
          .collection('activity_history')
          .where('start_time', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
          .where('start_time', isLessThanOrEqualTo: Timestamp.fromDate(endOfDay))
          .snapshots()
          .listen((snapshot) {
        totalTasks = snapshot.docs.length;
        completedTasks = snapshot.docs.where((doc) {
          var data = doc.data();
          return data['isDone'] == true;
        }).length;
        
        // Wajib dipanggil supaya UI re-render secara live
        notifyListeners();
      }),
    );

    // 2. Stream Sleep Terbaru
    _subscriptions.add(
      _firestore
          .collection('users')
          .doc(userId)
          .collection('sleep_history')
          .orderBy('date', descending: true)
          .limit(1)
          .snapshots()
          .listen((snapshot) {
        if (snapshot.docs.isNotEmpty) {
          var data = snapshot.docs.first.data();
          int minutes = data['durationInMinutes'] ?? 0;
          int hours = minutes ~/ 60;
          int mins = minutes % 60;
          latestSleep = "${hours}j ${mins}m";
          notifyListeners();
        }
      }),
    );

    // 3. Stream BMI Terbaru
    _subscriptions.add(
      _firestore
          .collection('users')
          .doc(userId)
          .collection('bmi_history')
          .orderBy('date', descending: true)
          .limit(1)
          .snapshots()
          .listen((snapshot) {
        if (snapshot.docs.isNotEmpty) {
          var data = snapshot.docs.first.data();
          double bmiValue = (data['bmi'] ?? 0.0).toDouble();
          latestBmi = bmiValue.toStringAsFixed(1);
          
          if (bmiValue < 18.5) {
            bmiCategory = "Kurus";
          } else if (bmiValue < 25) {
            bmiCategory = "Normal";
          } else if (bmiValue < 30) {
            bmiCategory = "Gemuk";
          } else {
            bmiCategory = "Obesitas";
          }
          notifyListeners();
        }
      }),
    );

    isLoading = false;
    notifyListeners();
  }

  // Fungsi untuk update data steps & screen time secara live dari UI
  void updateLiveMetrics(int steps, int screenMinutes) {
    todaySteps = steps;
    int hoursScreen = screenMinutes ~/ 60;
    int minsScreen = screenMinutes % 60;
    todayScreenTime = "${hoursScreen}j ${minsScreen}m";
    screenTimeProgress = (screenMinutes / 360.0).clamp(0.0, 1.0);
    notifyListeners();
  }

  @override
  void dispose() {
    for (var sub in _subscriptions) {
      sub.cancel();
    }
    super.dispose();
  }
}