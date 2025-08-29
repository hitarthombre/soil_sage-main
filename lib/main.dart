import 'package:flutter/material.dart';
import 'package:soil_sage/home_page.dart';
import 'package:soil_sage/signup_page.dart';
import 'package:soil_sage/login_page.dart';
import 'package:soil_sage/reports.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'नमस्ते',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.light().copyWith(
        primaryColor: Colors.green,
        // scaffoldBackgroundColor:const  Color(0xFF1A1A1A),
        // cardColor: const Color(0xFF2D2D2D),
        // dividerColor: const Color(0xFF404040),
        // scaffoldBackgroundColor:Colors.white,
        cardColor: const Color(0xFF2D2D2D),
        dividerColor: const Color(0xFF404040),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: Colors.black87),
          bodyMedium: TextStyle(color: Colors.black54),
          titleLarge:
              TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
          // bodyLarge: TextStyle(color: Colors.white70),
          // bodyMedium: TextStyle(color: Colors.white60),
          // titleLarge: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        drawerTheme: const DrawerThemeData(
          backgroundColor: Colors.green,
        ),
      ),
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginPage(),
        '/signup': (context) => const SignupPage(),
        '/home': (context) => const HomePage(),
        '/reports': (context) => const ReportsPage(),
      },
    );
  }
}
