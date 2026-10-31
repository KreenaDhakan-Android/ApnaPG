import 'package:flutter/material.dart';
import 'package:apna_pg/screens/splash_screen/splash_screen.dart';
// import 'package:apna_pg/feature/web_dashboard/layout/web_dashboard_layout.dart';
// import 'package:apna_pg/feature/api_test/api_test_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',

      theme: ThemeData(
        // Add your theme settings here
      ),

      home: const SplashScreen(),
    );
  }
}