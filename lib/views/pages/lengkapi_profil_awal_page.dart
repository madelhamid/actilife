import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'home_page.dart'; 
import '../../viewmodels/user_view_model.dart'; // Sesuaikan import ini

class LengkapiProfilPage extends StatefulWidget {
  final bool isEditmode; 
  const LengkapiProfilPage({super.key, this.isEditmode = false});

  @override
  State<LengkapiProfilPage> createState() => _LengkapiProfilPageState();
}

class _LengkapiProfilPageState extends State<LengkapiProfilPage> {
  final ProfileViewModel _viewModel = ProfileViewModel();

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    // Kalau mode edit, tarik data dari database
    if (widget.isEditmode) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _viewModel.loadUserData();
      });
    }
  }

  void _showCupertinoDatePicker(BuildContext context) {
    DateTime tempDate = _viewModel.selectedDate ?? DateTime.now(); 

    showCupertinoModalPopup(
      context: context,
      builder: (_) => Container(
        height: 350,
        color: Colors.white,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Pilih Tanggal", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87)),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            SizedBox(
              height: 200,
              child: CupertinoDatePicker(
                initialDateTime: tempDate,
                mode: CupertinoDatePickerMode.date,
                onDateTimeChanged: (val) {
                  tempDate = val;
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  backgroundColor: const Color(0xFF0056b3),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () {
                  _viewModel.updateDate(tempDate);
                  Navigator.pop(context);
                },
                child: const Text("Konfirmasi", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _viewModel,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            title: const Text("Lengkapi Profil", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            centerTitle: true,
            automaticallyImplyLeading: false,
            elevation: 0,
            backgroundColor: Colors.white,
            foregroundColor: Colors.black,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Untuk personalisasi pengalaman Anda", style: TextStyle(color: Colors.grey)),
                const SizedBox(height: 20),
                
                const Text("Nama Lengkap", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                TextField(
                  controller: _viewModel.namaController,
                  enabled: true,
                  onChanged: (val) => _viewModel.clearErrors(),
                  decoration: InputDecoration(
                    filled: true, 
                    fillColor: Colors.grey[100], 
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: _viewModel.namaError != null ? const BorderSide(color: Colors.red, width: 2) : BorderSide.none), 
                    hintText: "Masukkan nama lengkap",
                    errorText: _viewModel.namaError,
                  )
                ),

                const SizedBox(height: 20),
                
                const Text("Tanggal Lahir", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () {
                    _viewModel.clearErrors();
                    _showCupertinoDatePicker(context);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                      border: _viewModel.tanggalError != null ? Border.all(color: Colors.red, width: 2) : null,
                    ),
                    child: Row(
                      children: [
                        Text(
                          _viewModel.selectedDate == null ? "Pilih Tanggal Lahir" : "${_viewModel.selectedDate!.day}/${_viewModel.selectedDate!.month}/${_viewModel.selectedDate!.year}",
                          style: const TextStyle(color: Colors.black87),
                        ),
                        const Spacer(),
                        const Icon(Icons.calendar_today),
                      ],
                    ),
                  ),
                ),
                if (_viewModel.tanggalError != null) Padding(padding: const EdgeInsets.only(top: 5, left: 5), child: Text(_viewModel.tanggalError!, style: const TextStyle(color: Colors.red, fontSize: 12))),

                const SizedBox(height: 20),
                buildCounter(
                  "Tinggi Badan (cm)", 
                  _viewModel.tinggiBadan, 
                  (val) => _viewModel.updateTinggi(val),
                  (val) => _viewModel.updateTinggiManual(val), 
                  _viewModel.tinggiController,
                  _viewModel.tinggiError,
                  !widget.isEditmode,
                  ),
               // Disable jika edit mode
                const SizedBox(height: 20),

                buildCounter(
                  "Berat Badan (kg)", 
                  _viewModel.beratBadan, 
                  (val) => _viewModel.updateBerat(val), 
                  (val) => _viewModel.updateBeratManual(val),
                  _viewModel.beratController,
                  _viewModel.beratError,
                  !widget.isEditmode,
                  ),
                 // Disable jika edit mode
                const SizedBox(height: 40),

                ElevatedButton(
                  onPressed: () async {
                    // 1. Validasi dulu
                    if (_viewModel.validateAndSave()) {
                      
                      // 2. Tambahkan loading (opsional tapi disarankan)
                      showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (context) => const Center(child: CircularProgressIndicator()),
                      );

                      // 3. Panggil fungsi Firebase
                      bool sukses = await _viewModel.saveProfileToFirebase(isEditMode: widget.isEditmode);
                      
                      // 4. Tutup dialog loading
                      Navigator.pop(context); 

                      if (sukses) {
                        // 5. Kalau sukses, baru pindah ke Home
                        String namaInput = _viewModel.namaController.text;
                        Navigator.pushReplacement(
                          context, 
                          MaterialPageRoute(builder: (context) => HomePage(nama: namaInput))
                        );
                      } else {
                        // 6. Kalau gagal, kasih tau user
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Gagal simpan ke database, cek koneksi internet bro!")),
                        );
                      }
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Silahkan isi seluruh data dengan lengkap")),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                    backgroundColor: const Color(0xFF0056b3),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("Simpan Profil", style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                      SizedBox(width: 10),
                      Icon(Icons.check, color: Colors.white),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }
    );
  }

    Widget buildCounter(String label, int value, Function(int) onBtnPressed, Function(String) onManualChange, TextEditingController controller, String? errorText, bool enabled) {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: Colors.grey[100], 
            borderRadius: BorderRadius.circular(12),
            border: errorText != null ? Border.all(color: Colors.red, width: 2) : null,
          ),
          child: Row(children: [
            IconButton(
              icon: const Icon(Icons.remove),
              onPressed: enabled ? () => onBtnPressed(value - 1) : null
            ),
            Expanded(
              child: TextField(
                controller: controller,
                enabled: enabled,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(border: InputBorder.none),
                onChanged: (val) {
                  _viewModel.clearErrors();
                  onManualChange(val); // Panggil fungsi manual di sini!
                },
              ),
            ),
            IconButton(
              icon: const Icon(Icons.add), 
              onPressed: enabled ? () => onBtnPressed(value + 1) : null
            ),
          ]),
        ),
        if (errorText != null) Padding(padding: const EdgeInsets.only(top: 5, left: 5), child: Text(errorText, style: const TextStyle(color: Colors.red, fontSize: 12))),
      ]);
    }
}