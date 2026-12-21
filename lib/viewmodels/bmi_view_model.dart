import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Import ini wajib!
import '../models/bmi_model.dart';

class BmiViewModel extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  List<BmiModel> _history = [];
  List<BmiModel> get history => _history;

  StreamSubscription? _bmiSubscription;

  // PERBAIKAN: Langsung ambil dari Firebase Auth
  String? _getCurrentUserId() {
    return FirebaseAuth.instance.currentUser?.uid;
  }

  // 1. AMBIL DATA REALTIME
  void fetchBmiHistory() async {
    String? userId = _getCurrentUserId();
    if (userId == null) {
      debugPrint("Gagal ambil data: User belum login");
      return;
    }

    _bmiSubscription?.cancel();

    _bmiSubscription = _db.collection('users').doc(userId).collection('bmi_history')
        .orderBy('date', descending: true)
        .snapshots()
        .listen((snapshot) {
      _history = snapshot.docs.map((doc) {
        var data = doc.data();
        return BmiModel(
          id: doc.id,
          bmi: (data['bmi'] as num).toDouble(),
          weight: (data['weight'] as num).toDouble(),
          height: (data['height'] as num).toDouble(),
          date: (data['date'] as Timestamp).toDate(),
        );
      }).toList();
      notifyListeners();
    });
  }

  // 2. TAMBAH DATA
  Future<void> addBmi(double height, double weight) async {
    String? userId = _getCurrentUserId();
    if (userId == null) {
      debugPrint("Gagal tambah data: User belum login");
      return;
    }

    double bmi = weight / ((height / 100) * (height / 100));
    
    await _db.collection('users').doc(userId).collection('bmi_history').add({
      'bmi': bmi,
      'weight': weight,
      'height': height,
      'date': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteBmi(String id) async {
    String? userId = _getCurrentUserId();
    if (userId == null) {
      debugPrint("Gagal hapus data: User belum login");
      return;
    }

    await _db.collection('users').doc(userId).collection('bmi_history').doc(id).delete();
  }

  // 3. UPDATE DATA
  Future<void> updateBmi(String id, double height, double weight) async {
    String? userId = _getCurrentUserId();
    if (userId == null) return;

    double bmi = weight / ((height / 100) * (height / 100));
    
    await _db.collection('users').doc(userId).collection('bmi_history').doc(id).update({
      'bmi': bmi,
      'weight': weight,
      'height': height,
    });
  }

  @override
  void dispose() {
    _bmiSubscription?.cancel();
    super.dispose();
  }
}