import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'login_screen.dart';
import 'admin_dashboard_screen.dart';
import 'admin_requests_screen.dart';
import 'admin_analytics_screen.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  // ✅ Update this so your friend can actually create their account!
  final String baseUrl = "http://127.0.0.1:5000";
  String currentActiveTab = "Users";
  List<dynamic> usersData = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchUsers();
  }

  Future<void> fetchUsers() async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/admin/users"));
      if (response.statusCode == 200) {
        setState(() {
          usersData = json.decode(response.body);
          isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error fetching users: $e");
      setState(() => isLoading = false);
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
            colors: [Color(0xFFBF9412), Color(0xFF3FA34D), Color(0xFF007C91)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Navbar
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                color: Colors.black.withOpacity(0.08),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildBrandLogo(),
                    const SizedBox(height: 16),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      child: Row(children: _buildNavLinks(context)),
                    ),
                  ],
                ),
              ),

              // Content
              Expanded(
                child: isLoading
                    ? const Center(child: CircularProgressIndicator(color: Colors.white))
                    : RefreshIndicator(
                  onRefresh: fetchUsers,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 30),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Registered Users",
                          style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 25),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.white.withOpacity(0.08)),
                          ),
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: DataTable(
                              columnSpacing: 35,
                              headingTextStyle: const TextStyle(color: Color(0xFFC9CF27), fontSize: 16, fontWeight: FontWeight.bold),
                              dataTextStyle: const TextStyle(color: Colors.white, fontSize: 14),
                              columns: const [
                                DataColumn(label: Text("Name")),
                                DataColumn(label: Text("Email")),
                                DataColumn(label: Text("Points")),
                              ],
                              rows: usersData.map((user) {
                                return DataRow(
                                  cells: [
                                    DataCell(Text(user["name"] ?? "N/A")),
                                    DataCell(Text(user["email"] ?? "N/A")),
                                    DataCell(Text((user["points"] ?? 0).toString(), style: const TextStyle(color: Color(0xFFFFC107), fontWeight: FontWeight.bold))),
                                  ],
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                      ],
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

  Widget _buildBrandLogo() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: const [
        Text("♻️", style: TextStyle(fontSize: 26)),
        SizedBox(width: 10),
        Text("RecyConnect", style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
      ],
    );
  }

  List<Widget> _buildNavLinks(BuildContext context) {
    return [
      _buildNavButton("Dashboard", currentActiveTab == "Dashboard", () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AdminDashboardScreen()))),
      _buildNavButton("Requests", currentActiveTab == "Requests", () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AdminRequestsScreen()))),
      _buildNavButton("Users", currentActiveTab == "Users", () {}),
      _buildNavButton("Analytics", currentActiveTab == "Analytics", () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AdminAnalyticsScreen()))),
      _buildNavButton("Logout", false, () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()))),
    ];
  }

  Widget _buildNavButton(String text, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: active ? BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFFFFA500), Color(0xFFB7B700)]), borderRadius: BorderRadius.circular(30)) : null,
        child: Text(text, style: TextStyle(color: active ? Colors.black : Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
      ),
    );
  }
}