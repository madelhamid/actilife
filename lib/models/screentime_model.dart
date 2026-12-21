class ScreenTimeModel {
  final String id; // <-- Wajib (required) String biasa
  final int totalMinutes;
  final DateTime date;
  final String status; // "Normal" atau "Over"

  ScreenTimeModel({
    required this.id,
    required this.totalMinutes, 
    required this.date, 
    required this.status,
  });
  
  Map<String, dynamic> toJson() => {
    'id': id,
    'minutes': totalMinutes,
    'date': date.toIso8601String(),
    'status': status,
  };

  factory ScreenTimeModel.fromJson(Map<String, dynamic> json, {String? docId}) {
    return ScreenTimeModel(
      id: docId ?? json['id'] ?? '', // Kalau kosong, kasih string kosong
      totalMinutes: json['minutes'] ?? 0,
      date: json['date'] != null ? DateTime.parse(json['date']) : DateTime.now(),
      status: json['status'] ?? 'Normal',
    );
  }
}