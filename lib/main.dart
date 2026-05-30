import 'package:flutter/material.dart';
import 'screens/login_screen.dart'; // Added the import path for your user login screen

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RecyConnect',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Poppins', // Sets the Poppins font style requested in your HTML headers
        primarySwatch: Colors.green,
      ),
      // Changed home from HomeScreen() to LoginScreen() so the app starts at the login page
      home: const LoginScreen(),
    );
  }
}