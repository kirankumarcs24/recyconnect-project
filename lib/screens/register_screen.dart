import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  // CONFIGURATION: Replace with your laptop's current Wi-Fi IP address
  // ✅ Update this so your friend can actually create their account!
  final String baseUrl = "http://127.0.0.1:5000";

  String localErrorMessage = '';
  bool isRegistering = false;

  // Pure Dart networking engine targeting your 'POST /register' Express endpoint
  Future<void> _handleUserRegistration() async {
    if (!_formKey.currentState!.validate()) return;

    final String name = nameController.text.trim();
    final String email = emailController.text.trim();
    final String password = passwordController.text;
    final String confirmPassword = confirmPasswordController.text;

    // Local Validation: Confirm passwords match before wasting network bandwidth
    if (password != confirmPassword) {
      setState(() {
        localErrorMessage = "Passwords do not match.";
      });
      return;
    }

    setState(() {
      localErrorMessage = '';
      isRegistering = true;
    });

    try {
      final response = await http.post(
        Uri.parse("$baseUrl/register"),
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          "name": name,
          "email": email,
          "password": password,
        }),
      );

      final Map<String, dynamic> responseData = json.decode(response.body);

      if (response.statusCode == 200 || responseData.containsKey("message")) {
        // Registration successful! Show confirmation toast & route to Login Screen
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Account created successfully! Please log in."),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const LoginScreen()),
          );
        }
      } else {
        // Handle database unique constraint errors (e.g., email already exists)
        setState(() {
          localErrorMessage = responseData["error"] ?? "Registration failed. Try again.";
          isRegistering = false;
        });
      }
    } catch (error) {
      debugPrint("Registration Engine Exception: $error");
      setState(() {
        localErrorMessage = "Network connection failed. Check your local server IP.";
        isRegistering = false;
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
            colors: [
              Color(0xFFBF9412),
              Color(0xFF3FA34D),
              Color(0xFF007C91),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                width: double.infinity,
                constraints: const BoxConstraints(maxWidth: 450),
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(color: Colors.white.withOpacity(0.10)),
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Align(
                        alignment: Alignment.center,
                        child: Text(
                          "Create Account",
                          style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 30),

                      _buildLabel("Full Name"),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: nameController,
                        style: const TextStyle(color: Colors.black, fontSize: 16),
                        decoration: _inputDecoration(),
                        validator: (value) => (value == null || value.trim().isEmpty) ? "Enter your name" : null,
                      ),
                      const SizedBox(height: 16),

                      _buildLabel("Email Address"),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: emailController,
                        style: const TextStyle(color: Colors.black, fontSize: 16),
                        decoration: _inputDecoration(),
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) => (value == null || value.trim().isEmpty) ? "Enter email address" : null,
                      ),
                      const SizedBox(height: 16),

                      _buildLabel("Password"),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: passwordController,
                        obscureText: true,
                        style: const TextStyle(color: Colors.black, fontSize: 16),
                        decoration: _inputDecoration(),
                        validator: (value) => (value == null || value.length < 6) ? "Password must be at least 6 characters" : null,
                      ),
                      const SizedBox(height: 16),

                      _buildLabel("Confirm Password"),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: confirmPasswordController,
                        obscureText: true,
                        style: const TextStyle(color: Colors.black, fontSize: 16),
                        decoration: _inputDecoration(),
                        validator: (value) => (value == null || value.isEmpty) ? "Confirm your password" : null,
                      ),

                      if (localErrorMessage.isNotEmpty) ...[
                        const SizedBox(height: 15),
                        Align(
                          alignment: Alignment.center,
                          child: Text(
                            localErrorMessage,
                            style: const TextStyle(color: Color(0xFFFF6B6B), fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                        ),
                      ],

                      const SizedBox(height: 30),

                      // ================= REGISTER BUTTON =================
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            gradient: const LinearGradient(colors: [Color(0xFFFFA500), Color(0xFFB7B700)]),
                          ),
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                            onPressed: isRegistering ? null : _handleUserRegistration,
                            child: isRegistering
                                ? const CircularProgressIndicator(color: Colors.black)
                                : const Text("Register", style: TextStyle(color: Colors.black, fontSize: 20, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ),

                      const SizedBox(height: 25),

                      // ================= REDIRECT LINK =================
                      Align(
                        alignment: Alignment.center,
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          children: [
                            const Text("Already have an account? ", style: TextStyle(color: Colors.white70, fontSize: 15)),
                            GestureDetector(
                              onTap: () {
                                Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
                              },
                              child: const Text(
                                "Login here",
                                style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                      ),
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

  Widget _buildLabel(String text) {
    return Text(text, style: const TextStyle(color: Colors.white70, fontSize: 15, fontWeight: FontWeight.w600));
  }

  InputDecoration _inputDecoration() {
    return InputDecoration(
      filled: true,
      fillColor: Colors.white,
      errorStyle: const TextStyle(color: Colors.orangeAccent, fontWeight: FontWeight.bold),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }
}