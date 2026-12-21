class NotificationModel {
  final String notify_id;
  final String notify_title;
  final String notify_message;
  final String notify_time;
  final DateTime? notify_date; // TAMBAHKAN INI UNTUK GROUPING TANGGAL
  final bool isRead;

  NotificationModel({
    required this.notify_id,
    required this.notify_title,
    required this.notify_message,
    required this.notify_time,
    this.notify_date,
    required this.isRead,
  });
}