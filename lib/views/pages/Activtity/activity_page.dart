import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../widget/bottom_nav.dart'; // Pastikan path ini benar
import '../home_page.dart';        // Import agar bisa pindah ke HomePage
import 'package:intl/intl.dart';
import 'add_activity_page.dart'; 
import 'package:provider/provider.dart';
import '../../../viewmodels/activity_view_model.dart';
import '../../../models/activity_model.dart';
import '../../widget/activity_card.dart'; // Import widget card
import '../profile_page.dart';
import '../notification_page.dart'; // Import halaman notifikasi

class ActivityPage extends StatefulWidget {
  final String nama;

  const ActivityPage({super.key, required this.nama});

  @override
  State<ActivityPage> createState() => _ActivityPageState();
}

class _ActivityPageState extends State<ActivityPage> {
  CalendarFormat _calendarFormat = CalendarFormat.week;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  int _selectedIndex = 1; // Index 1 untuk halaman Aktivitas

  @override
  void initState() {
    super.initState();
    
    // Ambil data aktivitas dari Firebase segera setelah halaman dimuat
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ActivityViewModel>().fetchActivities();
    });
    
    // Set selected day ke hari ini saat pertama kali buka
    _selectedDay = DateTime.now();
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        title: const Text("Jadwal Saya", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Kalender
          TableCalendar(
            // 1. Ubah ke mode MONTH
            calendarFormat: CalendarFormat.month, 
            
            // 2. Setting agar format tidak bisa diganti-ganti (tetap bulanan)
            availableCalendarFormats: const {
              CalendarFormat.month: 'Bulan',
            },
            
            firstDay: DateTime.utc(2025, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: _focusedDay,
            locale: 'id_ID', // Wajib biar nama hari jadi Su, Se, Ra...
            
            // 3. Header styling agar judul bulan ada di tengah
            headerStyle: const HeaderStyle(
              formatButtonVisible: false,
              titleCentered: true,
              titleTextStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              leftChevronIcon: Icon(Icons.chevron_left, size: 20),
              rightChevronIcon: Icon(Icons.chevron_right, size: 20),
            ),
            
            // 4. Styling hari (Su, Se, Ra, etc)
            daysOfWeekStyle: const DaysOfWeekStyle(
              weekdayStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black54),
              weekendStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black54),
            ),

            // 1. Loader untuk cek ada aktivitas atau tidak
            eventLoader: (day) {
              bool isSelected = isSameDay(_selectedDay, day);

              if (isSelected){
                return [];
              }
              // Ambil list aktivitasnya
              final activities = Provider.of<ActivityViewModel>(context, listen: false).getActivitiesForDay(day);
              return activities.isNotEmpty ? ['dummy'] : [];
            },
            
            // 5. Styling tanggal di dalam kotak
            calendarStyle: const CalendarStyle(
              rowDecoration: BoxDecoration(),
              outsideDaysVisible: false,

              markerDecoration: BoxDecoration(
                color: Color(0xFF0056b3), // Warna titik
                shape: BoxShape.circle,
              ),
              
              // 1. Hari ini (Today): Tanpa lingkaran, cuma angka yang biru
              todayDecoration: BoxDecoration(
                color: Colors.transparent, // Nggak pakai lingkaran
                shape: BoxShape.circle,
              ),
              todayTextStyle: TextStyle(
                color: Color(0xFF0056b3), // Angkanya jadi biru
                fontWeight: FontWeight.bold,
              ),
              
              // 2. Tanggal yang dipilih (Selected): Tetap pakai lingkaran abu-abu
              selectedDecoration: BoxDecoration(
                color: Color(0xFF0056b3), // Warna lingkaran abu-abu
                shape: BoxShape.circle,
              ),
              selectedTextStyle: TextStyle(
                color: Colors.white, 
                fontWeight: FontWeight.bold,
              ),
            ),
            
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });
            },
          ),
          
          const Divider(),
          
         Expanded(
            child: Consumer<ActivityViewModel>( // <-- Menghubungkan ke ViewModel
              builder: (context, viewModel, child) {
                // Kita filter aktivitas berdasarkan tanggal yang dipilih
                final selectedActivities = viewModel.activities.where((activity) {
                  return isSameDay(activity.start_time, _selectedDay ?? DateTime.now());
                }).toList();

                if (selectedActivities.isEmpty) {
                  return const Center(child: Text("Tidak ada aktivitas hari ini"));
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  itemCount: selectedActivities.length,
                  itemBuilder: (context, index) {
                    final activity = selectedActivities[index];
                    return ActivityCard(activity: activity); // Panggil widget card ente
                  },
                );
              },
            ),
          ),
        ],
      ),
      
      // NAVBAR YANG SUDAH KITA PISAHKAN
      bottomNavigationBar: BottomNav(
        currentIndex: _selectedIndex,
        onTap: (index) {
          // 1. Jika index sama dengan yang sekarang, jangan lakukan apa-apa
          if (index == _selectedIndex) return;

          // 2. Logika Navigasi
          if (index == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => HomePage(nama: widget.nama ?? "")),
            );
            // Sudah di Home, jadi tidak perlu navigasi
          } else if (index == 1) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => ActivityPage(nama: widget.nama ?? "")),
            );
          } else if (index == 2) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => NotificationPage(nama: widget.nama ?? "")),
            );
          } else if (index == 3) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => ProfilePage(nama: widget.nama ?? "", email: "user@gmail.com")),
            );
          }
        },
          ), 

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddActivityPage()),
    );
        },
        backgroundColor: const Color(0xFF0056b3), // Warna biru senada
        child: const Icon(Icons.add, color: Colors.white, size: 30),
      ),
      
      // Biar tombolnya tidak tertutup bottom navbar, posisikan di atasnya
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}