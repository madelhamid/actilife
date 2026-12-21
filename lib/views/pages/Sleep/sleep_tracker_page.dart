import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../viewmodels/sleep_view_model.dart';
import '../../../models/sleep_model.dart';
import 'add_sleep_page.dart';
import '../Sleep/sleep_history_page.dart'; // <-- Pastikan file ini sudah ada
import '../../widget/sleep_card.dart';

class SleepTrackerPage extends StatefulWidget {
  const SleepTrackerPage({super.key});

  @override
  State<SleepTrackerPage> createState() => _SleepTrackerPageState();
}

class _SleepTrackerPageState extends State<SleepTrackerPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SleepViewModel>().fetchSleepHistory();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text("Sleep Tracker", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: Consumer<SleepViewModel>(
        builder: (context, viewModel, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildCurrentSleepCard(viewModel.history.isEmpty ? null : viewModel.history.first),
                const SizedBox(height: 20),
                
                // --- Grafik Perkembangan ---
                if (viewModel.history.isNotEmpty) ...[
                  const Text("Grafik Perkembangan", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  _buildChartCard(viewModel.history),
                  const SizedBox(height: 25),
                ],

                // --- Header Riwayat & Tombol Lihat Semua (Gaya BMI) ---
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Riwayat Tidur", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const SleepAllHistoryPage()),
                        );
                      }, 
                      child: const Text("Lihat Semua"),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                
                viewModel.history.isEmpty 
                  ? const Center(child: Padding(padding: EdgeInsets.all(20), child: Text("Belum ada riwayat tidur", style: TextStyle(color: Colors.grey))))
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      // Batasi hanya 5 data teratas saja di halaman utama
                      itemCount: viewModel.history.length > 5 ? 5 : viewModel.history.length,
                      itemBuilder: (context, index) {
                        final item = viewModel.history[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: InkWell(
                            onTap: () => viewModel.selectSleep(item),
                            child: SleepCard(sleep: item),
                          ),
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
          Navigator.push(context, MaterialPageRoute(builder: (context) => const AddActivityPage()));
        },
        backgroundColor: const Color(0xFF0056b3),
        child: const Icon(Icons.add, color: Colors.white, size: 30),
      ),
    );
  }

  // --- CHART KARTU TIDUR ---
  Widget _buildChartCard(List<SleepModel> history) {
    final data = history.toList()..sort((a, b) => a.date.compareTo(b.date));
    
    final Map<double, String> categoryLabels = {
      0.0: "0 Jam",
      2.0: "2 Jam",
      4.0: "4 Jam",
      6.0: "6 Jam",
      8.0: "8 Jam",
      10.0: "10 Jam",
    };

    return Container(
      height: 300,
      width: double.infinity,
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
              minY: 0.0, maxY: 11.0,
              gridData: FlGridData(show: false),
              borderData: FlBorderData(show: false),
              extraLinesData: ExtraLinesData(
                horizontalLines: categoryLabels.keys.map((y) => HorizontalLine(
                  y: y, 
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
                    interval: 2.0,
                    getTitlesWidget: (val, meta) {
                      final label = categoryLabels[val];
                      if (label == null) return const SizedBox();
                      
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
                  spots: data.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value.durationInMinutes / 60.0)).toList(),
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
  
  // --- KARTU UTAMA TIDUR ---
  Widget _buildCurrentSleepCard(SleepModel? latestSleep) {
    if (latestSleep == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(25),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.grey.shade200)),
        child: const Column(
          children: [
            Text("Durasi Tidur Terakhir", style: TextStyle(color: Colors.grey, fontSize: 16)),
            SizedBox(height: 10),
            Text("-", style: TextStyle(fontSize: 50, fontWeight: FontWeight.bold)),
          ],
        ),
      );
    }

    int jam = latestSleep.durationInMinutes ~/ 60;
    int sisaMenit = latestSleep.durationInMinutes % 60;
    String teksDurasi = sisaMenit == 0 ? "${jam} Jam" : "$jam Jam ${sisaMenit} Menit";

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.grey.shade200)),
      child: Column(
        children: [
          const Text("Durasi Tidur Terakhir", style: TextStyle(color: Colors.grey, fontSize: 16)),
          const SizedBox(height: 10),
          Text(teksDurasi, style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(20)),
            child: Text("Kualitas: ${latestSleep.status}", style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 14)),
          ),
        ],
      ),
    );
  }
}