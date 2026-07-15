import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart'; // dihasilkan otomatis oleh `flutterfire configure`

import 'core/theme/app_theme.dart';
import 'features/auth/login_screen.dart';
import 'features/mahasiswa/lab_status_screen.dart';
import 'features/admin/verifikasi_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform, // aktifkan setelah flutterfire configure
  );
  runApp(const SilabApp());
}

class SilabApp extends StatelessWidget {
  const SilabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SILAB UIM Yogyakarta',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginScreen(),
        '/mahasiswa/dashboard': (context) => const LabStatusScreen(),
        '/admin/dashboard': (context) => const VerifikasiScreen(),
      },
    );
  }
}
