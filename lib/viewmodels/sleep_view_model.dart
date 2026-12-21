import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Wajib import ini
import '../models/sleep_model.dart';

class SleepViewModel extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  List<SleepModel> _history = [];
  SleepModel? _selectedSleep;

  List<SleepModel> get history => _history;
  SleepModel? get activeSleep => _selectedSleep ?? (_history.isNotEmpty ? _history.first : null);

  // PERBAIKAN: Ambil langsung dari Firebase Auth
  String? _getCurrentUserId() {
    return FirebaseAuth.instance.currentUser?.uid;
  }

  // AMBIL DATA REALTIME
  void fetchSleepHistory() async {
    String? userId = _getCurrentUserId();
    if (userId == null) {
      debugPrint("Gagal fetch sleep: User belum login");
      return;
    }

    _db.collection('users').doc(userId).collection('sleep_history')
        .orderBy('date', descending: true)
        .snapshots()
        .listen((snapshot) {
      _history = snapshot.docs.map((doc) {
        var data = doc.data();
        return SleepModel(
          sleep_id: doc.id,
          durationInMinutes: (data['durationInMinutes'] as num).toInt(),
          date: (data['date'] as Timestamp).toDate(),
          start_time: (data['start_time'] as Timestamp).toDate(),
          end_time: (data['end_time'] as Timestamp).toDate(),
          status: data['status'] ?? 'Kurang',
        );
      }).toList();
      notifyListeners();
    });
  }

  // TAMBAH DATA
  // TAMBAH DATA
  Future<void> addSleep(DateTime start, DateTime end, String note) async {
    String? userId = _getCurrentUserId();
    if (userId == null) {
      debugPrint("Gagal add sleep: User belum login");
      return;
    }

    int duration = end.difference(start).inMinutes.abs();
    
    // Perhitungan status baru
    String status;
    if (duration < 420) {
      status = "Kurang";
    } else if (duration <= 480) {
      status = "Baik";
    } else {
      status = "Berlebih";
    }

    await _db.collection('users').doc(userId).collection('sleep_history').add({
      'durationInMinutes': duration,
      'date': FieldValue.serverTimestamp(), 
      'start_time': Timestamp.fromDate(start),
      'end_time': Timestamp.fromDate(end),
      'status': status,
      'note': note,
    });
  }

  // UPDATE DATA
  Future<void> updateSleep(String sleepId, DateTime start, DateTime end, String note) async {
    String? userId = _getCurrentUserId();
    if (userId == null) {
      debugPrint("Gagal update sleep: User belum login");
      return;
    }

    int duration = end.difference(start).inMinutes.abs();
    
    // Perhitungan status baru
    String status;
    if (duration < 420) {
      status = "Kurang";
    } else if (duration <= 480) {
      status = "Baik";
    } else {
      status = "Berlebih";
    }

    await _db.collection('users').doc(userId).collection('sleep_history').doc(sleepId).update({
      'durationInMinutes': duration,
      'start_time': Timestamp.fromDate(start),
      'end_time': Timestamp.fromDate(end),
      'status': status,
      'note': note,
    });
  }
  
  // 4. HAPUS DATA
  Future<void> deleteSleep(String sleepId) async {
    String? userId = _getCurrentUserId();
    if (userId == null) {
      debugPrint("Gagal hapus sleep: User belum login");
      return;
    }

    await _db.collection('users').doc(userId).collection('sleep_history').doc(sleepId).delete();
  }

  void selectSleep(SleepModel sleep) {
    _selectedSleep = sleep;
    notifyListeners();
  }
}