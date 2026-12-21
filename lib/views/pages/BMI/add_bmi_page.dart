import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import "package:intl/intl.dart";
import '../../../viewmodels/bmi_view_model.dart';
import '../../../models/bmi_model.dart';

class AddBmiPage extends StatefulWidget {
  final BmiModel? initialData;
  final int? index;
  
  const AddBmiPage({super.key, this.initialData, this.index});

  @override
  State<AddBmiPage> createState() => _AddBmiPageState();
}

class _AddBmiPageState extends State<AddBmiPage> {
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Kalau ada initialData, isi controller dengan data lama
    if (widget.initialData != null) {
      _heightController.text = widget.initialData!.height.toString();
      _weightController.text = widget.initialData!.weight.toString();
    }
  }

  double _bmi = 0.0;
  String _category = "-";
  Color _statusColor = Colors.grey;

  void _calculateBmi() {
    double h = double.tryParse(_heightController.text) ?? 0;
    double w = double.tryParse(_weightController.text) ?? 0;

    if (h > 0 && w > 0) {
      double bmiValue = w / ((h / 100) * (h / 100));
      setState(() {
        _bmi = bmiValue;
        if (bmiValue < 18.5) { _category = "Kurus"; _statusColor = Colors.blue; }
        else if (bmiValue < 25) { _category = "Normal"; _statusColor = Colors.green; }
        else if (bmiValue < 30) { _category = "Berat"; _statusColor = Colors.orange; }
        else { _category = "Obesitas"; _statusColor = Colors.red; }
      });
    } else {
      setState(() { _bmi = 0.0; _category = "-"; _statusColor = Colors.grey; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          widget.initialData == null ? "Tambah BMI" : "Edit BMI",
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildInput("Tinggi Badan (cm)", "Contoh: 170", "cm", _heightController),
            const SizedBox(height: 20),
            _buildInput("Berat Badan (kg)", "Contoh: 65", "kg", _weightController),
            const SizedBox(height: 25),

            // Preview Section
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade200), borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Preview BMI", style: TextStyle(fontWeight: FontWeight.bold)),
                      if (_bmi > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: _statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                          child: Text("$_category ✅", style: TextStyle(color: _statusColor, fontWeight: FontWeight.bold)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Align(alignment: Alignment.centerLeft, child: Text(_bmi > 0 ? _bmi.toStringAsFixed(1) : "0.0", style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold))),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Info Box
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(12)),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: Color(0xFF0056b3)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Indeks Massa Tubuh (BMI) membantu memahami berat badan ideal:", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 6),
                        _buildRangeText("Kurus", "< 18.5"),
                        _buildRangeText("Normal", "18.5 - 24.9"),
                        _buildRangeText("Berat Berlebih", "25 - 29.9"),
                        _buildRangeText("Obesitas", "≥ 30"),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity, height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0056b3), 
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
                ),

                onPressed: () {
                  double h = double.tryParse(_heightController.text) ?? 0;
                  double w = double.tryParse(_weightController.text) ?? 0;

                  if (h > 0 && w > 0) {
                    final viewModel = Provider.of<BmiViewModel>(context, listen: false);

                    // 2. Cek apakah ini mode Edit atau Tambah
                    if (widget.initialData != null) {
                      // MODE EDIT: Gunakan ID dari initialData (bertiped String)
                      // Pastikan widget.initialData sudah memiliki field 'id'
                      viewModel.updateBmi(widget.initialData!.id, h, w); 
                      
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Data berhasil diperbarui!")),
                      );
                    } else {
                      // MODE TAMBAH
                      viewModel.addBmi(h, w);
                    }
                    
                    Navigator.pop(context);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Mohon isi tinggi dan berat yang valid!")),
                    );
                  }
                },
                child: const Text("Simpan BMI", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInput(String label, String hint, String suffix, TextEditingController controller) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
      const SizedBox(height: 8),
      TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        onChanged: (_) => _calculateBmi(),
        decoration: InputDecoration(
          hintText: hint,
          suffixText: suffix,
          filled: true,
          fillColor: Colors.grey.shade100,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        ),
      ),
    ],
  );

  Widget _buildRangeText(String cat, String range) => Padding(
    padding: const EdgeInsets.only(top: 2),
    child: Text("• $cat: $range", style: const TextStyle(fontSize: 14)),
  );
}