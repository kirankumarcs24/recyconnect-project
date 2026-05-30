import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'admin_dashboard_screen.dart';
import 'login_screen.dart';

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  // 🔌 TUNNEL ENDPOINT: Port 5000 routed securely via ADB physical reverse cable execution setup
  // ✅ Update this so your friend can actually create their account!
  final String baseUrl = "http://127.0.0.1:5000";

  String localErrorMessage = '';
  bool isLoggingIn = false;

  // Updated master list to explicitly authorize your new database admin account profile
  final List<String> authorizedAdminEmails = [
    "officialrecyconnect@gmail.com", // 👑 Added for direct authorized backend bypass mapping
    "kiran@gmail.com",
    "hritika@gmail.com",
    "koshalendar@gmail.com",
    "gangambika@gmail.com"
  ];

  Future<void> _handleAdminLogin() async {
    if (!_formKey.currentState!.validate()) return;

    final String email = emailController.text.trim();
    final String password = passwordController.text;

    // 1. Client-side Check: Is this email even an allowed administrator address?
    if (!authorizedAdminEmails.contains(email.toLowerCase())) {
      setState(() {
        localErrorMessage = "Access Denied: Not an authorized Admin account.";
      });
      return;
    }

    setState(() {
      localErrorMessage = '';
      isLoggingIn = true;
    });

    try {
      // 2. Network Check: Send HTTP POST request down the reverse USB cable tunnel interface
      final response = await http.post(
        Uri.parse("$baseUrl/login"),
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          "email": email,
          "password": password,
        }),
      );

      final Map<String, dynamic> responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        // Validation Successful! Route into the live Admin Workspace
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const AdminDashboardScreen()),
          );
        }
      } else {
        // Display database/bcrypt errors directly on your phone screen
        setState(() {
          localErrorMessage = responseData["error"] ?? "Invalid login credentials.";
          isLoggingIn = false;
        });
      }
    } catch (error) {
      debugPrint("Admin Login Network Exception: $error");
      setState(() {
        localErrorMessage = "Failed to reach backend server. Verify USB reverse port connection.";
        isLoggingIn = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1F2421), Color(0xFF0D1B2A), Color(0xFF0B2545)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 400),
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.04),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.white10),
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Center(
                        child: Text(
                          "Admin Secure Portal Security Key Gateway",
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.amber, fontSize: 24, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 35),

                      const Text("Admin Email", style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: emailController,
                        style: const TextStyle(color: Colors.black),
                        decoration: _inputStyle(),
                        keyboardType: TextInputType.emailAddress,
                        validator: (v) => (v == null || v.isEmpty) ? "Enter admin email" : null,
                      ),

                      const SizedBox(height: 20),

                      const Text("Security Password", style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: passwordController,
                        obscureText: true,
                        style: const TextStyle(color: Colors.black),
                        decoration: _inputStyle(),
                        validator: (v) => (v == null || v.isEmpty) ? "Enter secret password" : null,
                      ),

                      if (localErrorMessage.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Text(localErrorMessage, style: const TextStyle(color: Color(0xFFFF6B6B), fontWeight: FontWeight.bold, fontSize: 13)),
                      ],

                      const SizedBox(height: 35),

                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.amber,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: isLoggingIn ? null : _handleAdminLogin,
                          child: isLoggingIn
                              ? const CircularProgressIndicator(color: Colors.black)
                              : const Text("Verify & Enter Panel", style: TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.bold)),
                        ),
                      ),

                      const SizedBox(height: 16),

                      Center(
                        child: TextButton(
                          onPressed: () {
                            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
                          },
                          child: const Text("Return to Regular Login", style: TextStyle(color: Colors.white60)),
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputStyle() {
    return InputDecoration(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }
}