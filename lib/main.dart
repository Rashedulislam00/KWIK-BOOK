// This is the main entry point of the application.
// It initialises the database, applies the application theme
// and displays the splash screen before opening the login page.
import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'database/database_helper.dart';
import 'pages/login_page.dart';
import 'dart:async';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Use the web SQLite implementation when running in Chrome.
  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }

  // Initialise the database.
  await DatabaseHelper.instance.database;

  runApp(const CarRentalApp());
}

class CarRentalApp extends StatelessWidget {
  const CarRentalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      // Common application theme.
      theme: ThemeData(
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF10115D), // Navy
          foregroundColor: Color(0xFFFF6B6B), // Coral
          elevation: 2,
          centerTitle: false,
        ),

        // Common style for ElevatedButton widgets.
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF10115D), // Navy
            foregroundColor: Color(0xFFFF6B6B), // Coral
          ),
        ),

        scaffoldBackgroundColor: Colors.transparent,
      ),

      home: const SplashScreen(),
      builder: (context, child) {
        return Container(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/images/background.jpeg'),
              fit: BoxFit.cover,
            ),
          ),
          child: child,
        );},);}}

// SPLASH SCREEN
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {

  @override
  void initState() {
    super.initState();

    // Open login page after 3 seconds.
    Timer(const Duration(seconds: 3), () {
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const LoginPage(),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF10115D),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            // Application name.

            const Text(
              'KWIK BOOK',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Color(0xFFFF6B6B),
                letterSpacing: 3,
              ),
            ),
            // APP logo
            const SizedBox(height: 20),
            Image.asset(
              'assets/images/img.png',
              width: 160,
              height: 160,
              fit: BoxFit.contain,
            ),

            const SizedBox(height: 10),

            const Text(
              'THE ROAD IS ALL YOURS',
              style: TextStyle(
                fontSize: 16,
                color: Color(0xFFFF6B6B),
              ),
            ),

            const SizedBox(height: 30),

            const CircularProgressIndicator(
              color: Colors.white,
            ),],),),);}}