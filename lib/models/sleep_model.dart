class SleepModel {
  final String sleep_id;
  final int durationInMinutes; // Durasi total dalam menit (ex: 450 menit)
  final DateTime date;
  final DateTime start_time;    // Waktu mulai
  final DateTime end_time;      // Waktu selesai
  final String status;         // "Baik" atau "Kurang"

  SleepModel({
    required this.sleep_id,
    required this.durationInMinutes,
    required this.date,
    required this.start_time,
    required this.end_time,
    required this.status,
  });

}