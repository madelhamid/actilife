import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../viewmodels/screentime_view_model.dart';
import '../../../models/screentime_model.dart';
import '../../widget/screentime_card.dart';
import 'screentime_all_history_page.dart'; // Import halaman all history screen time

class ScreenTimeTrackerPage extends StatelessWidget {
  const ScreenTimeTrackerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ScreenTimeViewModel>(
      builder: (context, vm, _) => Scaffold(
        backgroundColor: Colors.grey.shade50,
        appBar: AppBar(
          title: const Text("Screen Time", style: TextStyle(fontWeight: FontWeight.bold)),
          centerTitle: true,
          elevation: 0,
          backgroundColor: Colors.transparent,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Circular Indicator
              CircularPercentIndicator(
                radius: 120, 
                lineWidth: 15,
                percent: (vm.dailyMinutes / 360).clamp(0.0, 1.0), 
                center: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      vm.formattedDetailedDuration, 
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    const Text("penggunaan", style: TextStyle(color: Colors.grey, fontSize: 13)),
                  ],
                ),
                progressColor: Colors.indigo,
                backgroundColor: Colors.grey.shade200,
                circularStrokeCap: CircularStrokeCap.round,
              ),
              const SizedBox(height: 30),
              
              // Info Cards Row
              Row(
                children: [
                  Expanded(child: _infoCard("Total Hari Ini", vm.formattedDetailedDuration)),
                  Expanded(child: _infoCard("Target Maks", "6j 00m")),
                ],
              ),
              
              const SizedBox(height: 20),
              
              // Reminder Container
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white, 
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.smartphone, color: Colors.indigo),
                    const SizedBox(width: 15),
                    const Expanded(
                      child: Text(
                        "Pengingat Screen Time\nIngat setiap 1 jam sekali", 
                        style: TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ),
                    Switch(
                      value: vm.isReminderActive, 
                      onChanged: (val) {
                        vm.toggleReminder(val);
                      },
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 25),

              // Grafik Penggunaan Section
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Grafik Penggunaan", 
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
              ),
              const SizedBox(height: 10),
              _buildScreenTimeChartCard(vm.history),

              const SizedBox(height: 25),
              
              // Riwayat Section Header (Dilengkapi Tombol "Lihat Semua")
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Riwayat Penggunaan", 
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ScreenTimeAllHistoryPage(),
                        ),
                      );
                    },
                    child: const Text("Lihat Semua", style: TextStyle(color: Colors.indigo, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // ListView History (Batasi tampil beberapa item saja di halaman utama jika perlu, atau tampilkan semua)
              vm.history.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.only(top: 20),
                      child: Text("Belum ada riwayat screen time", style: TextStyle(color: Colors.grey)),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: vm.history.length > 5 ? 5 : vm.history.length, // Batasi 5 item teratas di home
                      itemBuilder: (context, i) {
                        return ScreenTimeCard(data: vm.history[i]);
                      },
                    ),
            ],
          ),
        ),
      ),
    );
  }

  // Info Card Helper
  Widget _infoCard(String title, String val) => Container(
    margin: const EdgeInsets.all(5),
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Colors.white, 
      borderRadius: BorderRadius.circular(15),
      border: Border.all(color: Colors.grey.shade200),
    ),
    child: Column(
      children: [
        Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        const SizedBox(height: 5),
        Text(val, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
      ],
    ),
  );

  // Widget Grafik Screen Time
  Widget _buildScreenTimeChartCard(List<ScreenTimeModel> history) {
    final data = history.reversed.toList(); 
    
    final Map<double, String> categoryLabels = {
      0.0: "0 h",
      2.0: "2 h",
      4.0: "4 h",
      6.0: "6 h",
      8.0: "8 h",
      10.0: "10 h",
      12.0: "12 h",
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
                maxY: 12.0,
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
                      reservedSize: 50,
                      interval: 2.0,
                      getTitlesWidget: (val, meta) {
                        final label = categoryLabels[val];
                        if (label == null) return const SizedBox();
                        
                        return Padding(
                          padding: const EdgeInsets.only(right: 10.0, left: 5.0),
                          child: Text(
                            label, 
                            style: const TextStyle(
                              fontSize: 10, 
                              fontWeight: FontWeight.normal,
                              color: Colors.black54,
                            ),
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
                        final item = data[val.toInt()];
                        final dateStr = "${item.date.day}/${item.date.month}"; 
                        
                        return Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(dateStr, style: const TextStyle(fontSize: 9)),
                        );
                      },
                    ),
                  ),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: data.asMap().entries.map((e) => FlSpot(
                      e.key.toDouble(), 
                      (e.value.totalMinutes / 60.0).clamp(0.0, 12.0),
                    )).toList(),
                    isCurved: true,
                    color: Colors.indigo,
                    barWidth: 4,
                    dotData: FlDotData(show: true),
                    belowBarData: BarAreaData(
                      show: true, 
                      color: Colors.indigo.withOpacity(0.1),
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