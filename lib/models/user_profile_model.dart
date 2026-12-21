class UserProfile {
  final String user_id;
  final String nama;
  final DateTime tanggal_Lahir;
  final int tinggi;
  final int berat;

  UserProfile({
    required this.user_id,
    required this.nama,
    required this.tanggal_Lahir,
    required this.tinggi,
    required this.berat,
  });
}