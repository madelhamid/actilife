import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../viewmodels/walking_view_model.dart';
import '../../../models/walking_model.dart';
import '../../widget/walking_card.dart';
import 'walking_all_history_page.dart';

class WalkingTrackerPage extends StatefulWidget {
  const WalkingTrackerPage({super.key});

  @override
  State<WalkingTrackerPage> createState() => _WalkingTrackerPageState();
}

class _WalkingTrackerPageState extends State<WalkingTrackerPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text("Walking Tracker", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Consumer<WalkingViewModel>(
        builder: (context, vm, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // 1. Circular Progress Indicator (Paling Atas)
                CircularPercentIndicator(
                  radius: 120,
                  lineWidth: 15,
                  percent: (vm.dailySteps / 10000).clamp(0.0, 1.0),
                  center: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("${vm.dailySteps}", style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold)),
                      const Text("/ 10.000 langkah", style: TextStyle(color: Colors.grey)),
                      Text("${((vm.dailySteps / 10000) * 100).toInt()}%", style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  progressColor: Colors.blueAccent,
                  backgroundColor: Colors.grey.shade200,
                  circularStrokeCap: CircularStrokeCap.round,
                ),
                const SizedBox(height: 25),
                
                // 2. Chart Card
                if (vm.history.isNotEmpty) ...[
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Grafik Aktivitas", 
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ),
                  const SizedBox(height: 10),
                  _buildWalkingChartCard(vm.history),
                  const SizedBox(height: 25),
                ],

                // 3. Card Pengingat (Dengan Handle Async & SnackBar)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white, 
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.08),
                        spreadRadius: 2,
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.directions_walk, color: Colors.blue),
                      ),
                      const SizedBox(width: 15),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Pengingat Jalan", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            SizedBox(height: 2),
                            Text("Notifikasi otomatis setiap 1 jam", style: TextStyle(color: Colors.grey, fontSize: 12)),
                          ],
                        ),
                      ),
                      Switch(
                        value: vm.isReminderActive, 
                        activeColor: Colors.blue,
                        onChanged: (val) async {
                          await vm.toggleReminder(val);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  val ? "Pengingat jalan 1 jam sekali diaktifkan!" : "Pengingat jalan dimatikan.",
                                ),
                                duration: const Duration(seconds: 2),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // 4. Bagian Riwayat Langkah & ListView
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Riwayat Langkah", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                    TextButton(
                      onPressed: () {
                        // Navigasi ke Halaman Lihat Semua Walking History
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const WalkingAllHistoryPage()),
                        );
                      }, 
                      child: const Text("Lihat Semua"),
                    ),
                  ],
                ),
                vm.history.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.only(top: 20),
                        child: Text("Belum ada riwayat langkah", style: TextStyle(color: Colors.grey)),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        // Batasi hanya 5 data teratas saja
                        itemCount: vm.history.length > 5 ? 5 : vm.history.length,
                        itemBuilder: (context, i) => WalkingCard(data: vm.history[i]),
                      ),
              ],
            ),
          );
        },
      ),
    );
  }

  // Widget Method untuk Chart Walking
  Widget _buildWalkingChartCard(List<WalkingModel> history) {
    final data = history.reversed.toList(); 
    
    final Map<double, String> categoryLabels = {
      0.0: "0",
      2000.0: "2.000",
      4000.0: "4.000",
      6000.0: "6.000",
      8000.0: "8.000",
      10000.0: "10.000",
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
      child: InteractiveViewer(
        boundaryMargin: const EdgeInsets.all(20),
        minScale: 1.0,
        maxScale: 2.5,
        panEnabled: true,
        scaleEnabled: false,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: (data.length * 80.0).clamp(350.0, double.infinity),
            child: LineChart(
              LineChartData(
                minY: 0.0, 
                maxY: 11000.0,
                gridData: FlGridData(show: false),
                borderData: FlBorderData(show: false),
                extraLinesData: ExtraLinesData(
                  horizontalLines: categoryLabels.keys.map((y) => HorizontalLine(
                    y: y, 
                    color: Colors.grey.withOpacity(0.2), 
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
                      reservedSize: 60,
                      interval: 2000.0,
                      getTitlesWidget: (val, meta) {
                        final label = categoryLabels[val];
                        if (label == null) return const SizedBox();
                        return Padding(
                          padding: const EdgeInsets.only(right: 10.0, left: 5.0),
                          child: Text(
                            label, 
                            style: const TextStyle(fontSize: 10, color: Colors.black54),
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
                        
                        // Karena data.date sudah bertipe String, ambil langsung string-nya (atau potong teksnya biar ringkas di sumbu X chart)
                        final rawDateStr = data[val.toInt()].date; 
                        
                        // Opsional: Jika format string panjang (misal "26 Jul 2026"), ambil bagian tanggal depannya saja (misal "26 Jul")
                        String shortDate = rawDateStr.length > 6 ? rawDateStr.substring(0, 6) : rawDateStr;

                        return Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(
                            shortDate, 
                            style: const TextStyle(fontSize: 9),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: data.asMap().entries.map((e) => FlSpot(
                      e.key.toDouble(), 
                      e.value.steps.toDouble(),
                    )).toList(),
                    isCurved: true,
                    color: Colors.blueAccent,
                    barWidth: 4,
                    dotData: FlDotData(show: true),
                    belowBarData: BarAreaData(
                      show: true, 
                      color: Colors.blueAccent.withOpacity(0.1),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}