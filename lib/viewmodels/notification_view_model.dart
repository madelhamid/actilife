import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../models/notification_model.dart';
import '../service/notification_services.dart';

class NotificationViewModel extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  List<NotificationModel> _notifications = [];
  
  List<NotificationModel> get notifications => _notifications;

  StreamSubscription? _notificationSubscription;

  String? _getCurrentUserId() {
    return FirebaseAuth.instance.currentUser?.uid;
  }

  void fetchNotifications() {
    String? userId = _getCurrentUserId();
    if (userId == null) {
      debugPrint("Gagal ambil data notifikasi: User belum login");
      return;
    }

    _notificationSubscription?.cancel();

    _notificationSubscription = _db
        .collection('users')
        .doc(userId)
        .collection('notification_history')
        .where('notify_time_sort', isLessThanOrEqualTo: Timestamp.now())
        .orderBy('notify_time_sort', descending: true)
        .snapshots()
        .listen((snapshot) {
      _notifications = snapshot.docs.map((doc) {
        var data = doc.data();
        
        // Konversi Timestamp Firestore ke DateTime untuk grouping
        Timestamp? timestamp = data['notify_time_sort'] as Timestamp?;
        DateTime? dateTime = timestamp?.toDate();

        return NotificationModel(
          notify_id: doc.id,
          notify_title: data['notify_title'] ?? '',
          notify_message: data['notify_message'] ?? '',
          notify_time: data['notify_time'] ?? '',
          notify_date: dateTime ?? DateTime.now(), // Masukkan DateTime ke model
          isRead: data['isRead'] ?? false,
        );
      }).toList();
      notifyListeners();
    });
  }

  Future<void> triggerAndSaveNotification({
    required String title,
    required String message,
  }) async {
    String? userId = _getCurrentUserId();
    if (userId == null) return;

    String timeNow = DateFormat('HH:mm').format(DateTime.now());

    await LocalNotificationService.showNotification(
      id: DateTime.now().millisecond,
      title: title,
      body: message,
    );

    await _db
        .collection('users')
        .doc(userId)
        .collection('notification_history')
        .add({
      'notify_title': title,
      'notify_message': message,
      'notify_time': timeNow,
      'notify_time_sort': FieldValue.serverTimestamp(), 
      'isRead': false,
    });
  }

  Future<void> markAsRead(String id) async {
    String? userId = _getCurrentUserId();
    if (userId == null) return;

    await _db
        .collection('users')
        .doc(userId)
        .collection('notification_history')
        .doc(id)
        .update({'isRead': true});
  }

  Future<void> markAllAsRead() async {
    String? userId = _getCurrentUserId();
    if (userId == null) return;

    var snapshot = await _db
        .collection('users')
        .doc(userId)
        .collection('notification_history')
        .where('isRead', isEqualTo: false)
        .get();

    var batch = _db.batch();
    for (var doc in snapshot.docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    await batch.commit();
  }

  @override
  void dispose() {
    _notificationSubscription?.cancel();
    super.dispose();
  }
}