import 'package:flutter/material.dart';
import '../models/user_profile_model.dart';
import 'bmi_view_model.dart'; // <-- IMPORT BmiViewModel DI SINI
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class ProfileViewModel extends ChangeNotifier {
  int tinggiBadan = 0;
  int beratBadan = 0;
  DateTime? selectedDate;
  
  final TextEditingController namaController = TextEditingController();
  late TextEditingController tinggiController = TextEditingController(text: '0');
  late TextEditingController beratController = TextEditingController(text: '0');

  String? namaError;
  String? tanggalError;
  String? tinggiError;
  String? beratError;

  void clearErrors() {
    namaError = null;
    tanggalError = null;
    tinggiError = null;
    beratError = null;
    notifyListeners();
  }

  void updateDate(DateTime date) {
    selectedDate = date;
    notifyListeners();
  }

  void updateTinggi(int val) {
    tinggiBadan = val;
    tinggiController.text = val.toString();
    notifyListeners();
  }

  void updateTinggiManual(String val) {
    tinggiBadan = int.tryParse(val) ?? 0;
  }

  void updateBerat(int val) {
    beratBadan = val;
    beratController.text = val.toString();
    notifyListeners();
  }

  void updateBeratManual(String val) {
    beratBadan = int.tryParse(val) ?? 0;
  }

  Future<bool> saveProfileToFirebase({bool isEditMode = false}) async {
    if (validateAndSave()) {
      try {
        final user = FirebaseAuth.instance.currentUser;
        if (user == null) {
          debugPrint("User belum login!");
          return false;
        }
        String userId = user.uid;

        if (isEditMode) {
          await FirebaseFirestore.instance.collection('users').doc(userId).update({
            'nama': namaController.text,
            'tanggal_lahir': selectedDate!.toIso8601String(),
          });
        } else {
          // 1. Simpan data profil utama
          await FirebaseFirestore.instance.collection('users').doc(userId).set({
            'nama': namaController.text,
            'tanggal_lahir': selectedDate!.toIso8601String(),
            'tinggi': tinggiBadan,
            'berat': beratBadan,
            'email': user.email,
            'created_at': FieldValue.serverTimestamp(),
          });

          // 2. OTOMATIS TAMBAHKAN KE RIWAYAT BMI MENGGUNAKAN LOGIKA BmiViewModel
          if (tinggiBadan > 0 && beratBadan > 0) {
            BmiViewModel bmiViewModel = BmiViewModel();
            await bmiViewModel.addBmi(tinggiBadan.toDouble(), beratBadan.toDouble());
          }
        }

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_nama', namaController.text);
        
        return true;
      } catch (e) {
        debugPrint("Error simpan ke Firebase: $e");
      }
    }
    return false;
  }

  // 1. Fungsi Login Google
  Future<bool> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) return false;

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      await FirebaseAuth.instance.signInWithCredential(credential);
      return true;
    } catch (e) {
      debugPrint("Error Login: $e");
      return false;
    }
  }

  // 2. Fungsi Cek apakah user sudah punya data di Firestore
  Future<bool> hasProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return false;

    final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
    return doc.exists;
  }

  Future<void> loadUserData() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      DocumentSnapshot doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      
      if (doc.exists) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        namaController.text = data['nama'] ?? "";
        selectedDate = DateTime.parse(data['tanggal_lahir']);
        updateTinggi(data['tinggi'] ?? 0);
        updateBerat(data['berat'] ?? 0);
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Error load user data: $e");
    }
  }

  UserProfile? createProfile() {
    namaError = namaController.text.isEmpty ? "Nama harus diisi" : null;
    tanggalError = (selectedDate == null) ? "Silahkan pilih tanggal lahir" : null;
    tinggiError = (tinggiBadan < 50 || tinggiBadan > 250) ? "Tinggi tidak masuk akal" : null;
    beratError = (beratBadan < 5 || beratBadan > 250) ? "Berat tidak masuk akal" : null;
    
    notifyListeners();

    if (namaError == null && tanggalError == null && tinggiError == null && beratError == null) {
      return UserProfile(
        user_id: DateTime.now().millisecondsSinceEpoch.toString(),
        nama: namaController.text,
        tanggal_Lahir: selectedDate!,
        tinggi: tinggiBadan,
        berat: beratBadan,
      );
    }
    return null;
  }

  bool validateAndSave() {
    namaError = namaController.text.isEmpty ? "Nama harus diisi" : null;
    tanggalError = (selectedDate == null) ? "Silahkan pilih tanggal lahir" : null;
    tinggiError = (tinggiBadan < 50 || tinggiBadan > 250) ? "Tinggi tidak masuk akal (50-250 cm)" : null;
    beratError = (beratBadan < 5 || beratBadan > 250) ? "Berat tidak masuk akal (5-250 kg)" : null;
    
    notifyListeners();
    
    return namaError == null && tanggalError == null && tinggiError == null && beratError == null;
  }

  @override
  void dispose() {
    namaController.dispose();
    tinggiController.dispose();
    beratController.dispose();
    super.dispose();
  }
}