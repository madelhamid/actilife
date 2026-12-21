import 'package:flutter/material.dart';
import 'views/pages/splash_page.dart'; // Nanti SplashPage juga ditaruh sini
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'viewmodels/activity_view_model.dart';
import 'viewmodels/bmi_view_model.dart';
import 'viewmodels/sleep_view_model.dart';
import 'viewmodels/walking_view_model.dart';
import 'viewmodels/screentime_view_model.dart';
import 'viewmodels/user_view_model.dart';
import 'viewmodels/notification_view_model.dart';
import 'viewmodels/home_view_model.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'service/notification_services.dart';
import 'package:timezone/data/latest.dart' as tz;


void main() async {
  // Pastikan inisialisasi ini dipanggil sebelum runApp
  WidgetsFlutterBinding.ensureInitialized();
  tz.initializeTimeZones();
  await initializeDateFormatting('id_ID', null);
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform, 
  );

  await LocalNotificationService.init();
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ProfileViewModel()),
        ChangeNotifierProvider(create: (_) => ActivityViewModel()),
        ChangeNotifierProvider(create: (_) => BmiViewModel()),
        ChangeNotifierProvider(create: (_) => SleepViewModel()),
        ChangeNotifierProvider(create: (_) => WalkingViewModel()),
        ChangeNotifierProvider(create: (_) => ScreenTimeViewModel()),
        ChangeNotifierProvider(create: (_) => NotificationViewModel()),
        ChangeNotifierProvider(create: (_) => HomeViewModel()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Life Assistant',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      // Nah, di sini ente tinggal ganti mana yang mau dimunculin duluan
      home: const SplashPage(), 
    );
  }
}