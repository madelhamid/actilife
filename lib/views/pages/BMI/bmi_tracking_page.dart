import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'add_bmi_page.dart';
import '../../../viewmodels/bmi_view_model.dart';
import '../../../models/bmi_model.dart';
import '../../widget/bmi_card.dart';
import 'bmi_detail_page.dart';
import 'bmi_all_history_page.dart';

class BmiTrackerPage extends StatefulWidget {
  const BmiTrackerPage({super.key});

  @override
  State<BmiTrackerPage> createState() => _BmiTrackerPageState();
}

class _BmiTrackerPageState extends State<BmiTrackerPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BmiViewModel>().fetchBmiHistory();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text("BMI Tracker", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: Consumer<BmiViewModel>(
        builder: (context, viewModel, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildCurrentBmiCard(viewModel.history.isEmpty ? null : viewModel.history.first),
                const SizedBox(height: 20),
                
                // --- Grafik Perkembangan ---
                if (viewModel.history.isNotEmpty) ...[
                  const Text("Grafik Perkembangan", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  _buildChartCard(viewModel.history),
                  const SizedBox(height: 25),
                ],

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Riwayat BMI", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    TextButton(
                      onPressed: () {
                        // Navigasi ke Halaman Lihat Semua
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const BmiAllHistoryPage()),
                        );
                      }, 
                      child: const Text("Lihat Semua"),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                
                viewModel.history.isEmpty 
                  ? const Center(child: Padding(padding: EdgeInsets.all(20), child: Text("Belum ada riwayat BMI", style: TextStyle(color: Colors.grey))))
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      // Batasi hanya 5 data teratas saja
                      itemCount: viewModel.history.length > 5 ? 5 : viewModel.history.length,
                      itemBuilder: (context, index) {
                        final item = viewModel.history[index];
                        return InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => BmiDetailPage(bmiData: item, index: index),
                              ),
                            );
                          },
                          child: BmiCard(bmiData: item),
                        );
                      },
                    ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => const AddBmiPage()));
        },
        backgroundColor: const Color(0xFF0056b3),
        child: const Icon(Icons.add, color: Colors.white, size: 30),
      ),
    );
  }

  Widget _buildChartCard(List<BmiModel> history) {
    final data = history.toList()..sort((a, b) => a.date.compareTo(b.date));
    
    final Map<int, String> categoryLabels = {
      15: "Kurus",
      21: "Normal",
      27: "Berat Berlebih",
      33: "Obesitas",
    };

    return Container(
      height: 300,
      width: double.infinity,
      // Padding card kita buat lebih lega di kiri
      padding: const EdgeInsets.only(top: 20, bottom: 10, left: 15, right: 15),
      decoration: BoxDecoration(
        color: Colors.white, 
        borderRadius: BorderRadius.circular(20), 
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: (data.length * 80.0).clamp(350.0, double.infinity),
          child: LineChart(
            LineChartData(
              minY: 10, maxY: 40,
              gridData: FlGridData(show: false),
              borderData: FlBorderData(show: false),
              extraLinesData: ExtraLinesData(
                horizontalLines: categoryLabels.keys.map((y) => HorizontalLine(
                  y: y.toDouble(), 
                  color: Colors.grey.withOpacity(0.3), 
                  strokeWidth: 1, 
                  dashArray: [5, 5],
                )).toList(),
              ),
              titlesData: FlTitlesData(
                topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 85, 
                    interval: 1.0,
                    getTitlesWidget: (val, meta) {
                      final label = categoryLabels[val.round()];
                      if (label == null) return const SizedBox();
                      
                      // KITA GESER POSISINYA KE KANAN DIKIT PAKAI CONTAINER / PADDING
                      return Padding(
                        padding: const EdgeInsets.only(right: 12.0, left: 5.0),
                        child: Text(
                          label, 
                          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black54),
                        ),
                      );
                    },
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    interval: 1,
                    getTitlesWidget: (val, meta) {
                      if (val.toInt() < 0 || val.toInt() >= data.length) return const SizedBox();
                      final d = data[val.toInt()].date;
                      return Text("${d.day}/${d.month}", style: const TextStyle(fontSize: 9));
                    },
                  ),
                ),
              ),
              lineBarsData: [
                LineChartBarData(
                  spots: data.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value.bmi)).toList(),
                  isCurved: true,
                  color: Colors.blue.shade700,
                  barWidth: 4,
                  dotData: FlDotData(show: true),
                  belowBarData: BarAreaData(show: true, color: Colors.blue.withOpacity(0.1)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  
  Widget _buildCurrentBmiCard(BmiModel? latestBmi) {
    final bmi = latestBmi?.bmi ?? 0.0;
    final String label = bmi == 0 ? "Belum ada data" : getBmiCategory(bmi);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.grey.shade200)),
      child: Column(
        children: [
          const Text("BMI Terakhir", style: TextStyle(color: Colors.grey, fontSize: 16)),
          const SizedBox(height: 10),
          Text(bmi == 0 ? "-" : bmi.toStringAsFixed(1), style: const TextStyle(fontSize: 50, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(20)),
            child: Text(label, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 16)),
          ),
        ],
      ),
    );
  }

  String getBmiCategory(double bmi) {
    if (bmi < 18.5) return "Kurus";
    if (bmi < 25.0) return "Normal";
    if (bmi < 30.0) return "Berat Berlebih";
    return "Obesitas";
  }
}