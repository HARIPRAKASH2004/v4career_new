import 'package:flutter/material.dart';
import 'screens/login_screen.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  runApp(const V4CareerApp());
}

class V4CareerApp extends StatelessWidget {
  const V4CareerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'V4Career',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        textTheme: GoogleFonts.poppinsTextTheme(),
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const LoginScreen(),
    );
  }
}
