import 'package:flutter/material.dart';
import 'dart:convert'; // ✅ Added for json string mapping
import 'package:http/http.dart' as http; // ✅ Added for public server api calls
import 'home_screen.dart';
import 'register_screen.dart';
import 'dashboard_screen.dart';
import 'admin_login_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  // ✅ Live Gateway URL matching your working localtunnel instance
  final String baseUrl = "http://127.0.0.1:5000";

  String localErrorMessage = '';
  bool isLoggingIn = false; // ✅ Track server loading state

  // Authorized administrator credentials array matching your system backend rules
  final List<Map<String, String>> adminAccounts = [
    {"email": "kiran@gmail.com", "password": "kiran123"},
    {"email": "hritika@gmail.com", "password": "hritika123"},
    {"email": "koshalendar@gmail.com", "password": "koshalendar123"},
    {"email": "gangambika@gmail.com", "password": "gangambika123"},
  ];

  Future<void> _handleSmartLoginRouting() async {
    if (!_formKey.currentState!.validate()) return;

    final inputEmail = emailController.text.trim();
    final inputPassword = passwordController.text.trim();

    // 1. Keep admin accounts moving to their dedicated gateway validation screen
    final isAdmin = adminAccounts.any((admin) =>
    admin["email"] == inputEmail && admin["password"] == inputPassword);

    if (isAdmin) {
      setState(() {
        localErrorMessage = '';
      });
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const AdminLoginScreen(),
        ),
      );
      return;
    }

    // 2. Process Live Database Verification for Regular Users
    setState(() {
      localErrorMessage = '';
      isLoggingIn = true;
    });

    try {
      final response = await http.post(
        Uri.parse("$baseUrl/login"),
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          "email": inputEmail,
          "password": inputPassword,
        }),
      );

      final Map<String, dynamic> responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        // Validation Successful! Move to user workspace panel 🚀
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => DashboardScreen(userEmail: inputEmail),
            ),
          );
        }
      } else {
        // Handle database/bcrypt matching rejections directly from your node terminal
        setState(() {
          localErrorMessage = responseData["error"] ?? "Invalid login credentials.";
          isLoggingIn = false;
        });
      }
    } catch (error) {
      debugPrint("User Login Network Exception: $error");
      setState(() {
        localErrorMessage = "Network connection failed. Check your local server IP.";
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
            colors: [
              Color(0xFFBF9412),
              Color(0xFF3FA34D),
              Color(0xFF007C91),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // ================= MOBILE ONLY NAVBAR LAYOUT =================
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                color: Colors.black.withOpacity(0.1),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Brand Logo Layout
                        Flexible(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              Icon(
                                Icons.recycling,
                                color: Colors.tealAccent,
                                size: 30,
                              ),
                              SizedBox(width: 8),
                              Text(
                                "RecyConnect",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Clean Mobile Quick Navigation Icon Controls
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              icon: const Icon(Icons.home, color: Colors.white, size: 26),
                              onPressed: () {
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(builder: (_) => HomeScreen(userEmail: emailController.text.trim().isEmpty ? "kiranchavan8350@gmail.com" : emailController.text.trim())),
                                );
                              },
                            ),
                            const SizedBox(width: 15),
                            IconButton(
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              icon: const Icon(Icons.person_add, color: Colors.white, size: 26),
                              onPressed: () {
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(builder: (_) => const RegisterScreen()),
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // ================= NATIVE APP ADMIN PORTAL BUTTON =================
                    SizedBox(
                      width: double.infinity,
                      height: 38,
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.admin_panel_settings, color: Colors.amber, size: 18),
                        label: const Text(
                          "Switch to Admin Control Portal",
                          style: TextStyle(
                            color: Colors.amber,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            letterSpacing: 0.5,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.amber, width: 1.5),
                          backgroundColor: Colors.black.withOpacity(0.2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (_) => const AdminLoginScreen()),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),

              // ================= LOGIN FORM BODY CARD =================
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    child: Container(
                      width: double.infinity,
                      constraints: const BoxConstraints(
                        maxWidth: 450,
                      ),
                      padding: const EdgeInsets.all(30),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(25),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.10),
                        ),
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
                                "Welcome Back!",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 30,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(height: 35),

                            _buildLabel("Email Address"),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: emailController,
                              style: const TextStyle(color: Colors.black, fontSize: 16),
                              decoration: _inputDecoration(),
                              keyboardType: TextInputType.emailAddress,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return "Enter Email Address";
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 20),

                            _buildLabel("Password"),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: passwordController,
                              obscureText: true,
                              style: const TextStyle(color: Colors.black, fontSize: 16),
                              decoration: _inputDecoration(),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return "Enter Password";
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),

                            Align(
                              alignment: Alignment.centerRight,
                              child: GestureDetector(
                                onTap: () {},
                                child: const Text(
                                  "Forgot Password?",
                                  style: TextStyle(
                                    color: Color(0xFFFFB000),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),

                            if (localErrorMessage.isNotEmpty) ...[
                              const SizedBox(height: 15),
                              Align(
                                alignment: Alignment.center,
                                child: Text(
                                  localErrorMessage,
                                  style: const TextStyle(
                                    color: Color(0xFFFF6B6B),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],

                            const SizedBox(height: 30),

                            // ================= SIGN IN BUTTON =================
                            SizedBox(
                              width: double.infinity,
                              height: 54,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFFFFA500),
                                      Color(0xFFB7B700),
                                    ],
                                  ),
                                ),
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    shadowColor: Colors.transparent,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                  onPressed: isLoggingIn ? null : _handleSmartLoginRouting,
                                  child: isLoggingIn
                                      ? const CircularProgressIndicator(color: Colors.black)
                                      : const Text(
                                    "Login",
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 25),

                            // ================= REGISTRATION REDIRECT =================
                            Align(
                              alignment: Alignment.center,
                              child: Wrap(
                                alignment: WrapAlignment.center,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  const Text(
                                    "Don't have an account? ",
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 15,
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () {
                                      Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(builder: (_) => const RegisterScreen()),
                                      );
                                    },
                                    child: const Text(
                                      "Register here",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                      ),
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
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: Colors.white70,
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  InputDecoration _inputDecoration() {
    return InputDecoration(
      filled: true,
      fillColor: Colors.white,
      errorStyle: const TextStyle(
        color: Colors.orangeAccent,
        fontWeight: FontWeight.bold,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 14,
      ),
    );
  }
}