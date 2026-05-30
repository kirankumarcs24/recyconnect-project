import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'admin_login_screen.dart';
import 'admin_requests_screen.dart';
import 'admin_users_screen.dart';
import 'admin_analytics_screen.dart';
import 'login_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  // ✅ LIVE SERVER CONNECTION LINK
  final String baseUrl = "http://127.0.0.1:5000";

  // Dynamic status counters updated live from backend
  int totalUsers = 0;
  int totalRequests = 0;
  int approvedRequests = 0;
  int pendingRequests = 0;
  bool isLoading = true;

  String currentActiveTab = "Dashboard";

  @override
  void initState() {
    super.initState();
    fetchAdminStats(); // 📡 Pull live database numbers immediately on load
  }

  // 📡 FETCH STATS FROM NEON POSTGRESQL VIA LIVE TUNNEL
  Future<void> fetchAdminStats() async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/admin/stats"));
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        if (mounted) {
          setState(() {
            totalUsers = int.parse(data["totalUsers"].toString());
            totalRequests = int.parse(data["totalRequests"].toString());
            approvedRequests = int.parse(data["approvedRequests"].toString());
            pendingRequests = int.parse(data["pendingRequests"].toString());
            isLoading = false;
          });
        }
      } else {
        if (mounted) setState(() => isLoading = false);
      }
    } catch (e) {
      debugPrint("Admin Stats Fetch Error: $e");
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 900;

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
              // ================= SITE HEADER / NAVBAR =================
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(
                  horizontal: isMobile ? 16 : 40,
                  vertical: 20,
                ),
                color: Colors.black.withOpacity(0.08),
                child: isMobile
                    ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildBrandLogo(),
                    const SizedBox(height: 16),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      child: Row(
                        children: _buildNavLinks(context),
                      ),
                    ),
                  ],
                )
                    : Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildBrandLogo(),
                    Row(
                      children: _buildNavLinks(context),
                    ),
                  ],
                ),
              ),

              // ================= MAIN CONTAINER CONTENT =================
              Expanded(
                child: isLoading
                    ? const Center(child: CircularProgressIndicator(color: Colors.white))
                    : RefreshIndicator(
                  onRefresh: fetchAdminStats,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.symmetric(
                      horizontal: isMobile ? 16 : 40,
                      vertical: 30,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // WELCOME BOX BLOCK
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(30),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.08),
                            ),
                          ),
                          child: const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Welcome Admin 👋",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 10),
                              Text(
                                "Manage recycling requests, monitor users, and track waste collection statistics.",
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 15,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 35),

                        // STATS CONTAINER GRID (RESPONSIVE MAPPING SETUP)
                        isMobile
                            ? Column(
                          children: [
                            Row(
                              children: [
                                Expanded(child: _buildStatCard("Total Users", totalUsers.toString())),
                                const SizedBox(width: 16),
                                Expanded(child: _buildStatCard("Total Requests", totalRequests.toString())),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(child: _buildStatCard("Approved", approvedRequests.toString())),
                                const SizedBox(width: 16),
                                Expanded(child: _buildStatCard("Pending", pendingRequests.toString())),
                              ],
                            ),
                          ],
                        )
                            : GridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: 4,
                          crossAxisSpacing: 20,
                          mainAxisSpacing: 20,
                          childAspectRatio: 1.3,
                          children: [
                            _buildStatCard("Total Users", totalUsers.toString()),
                            _buildStatCard("Total Requests", totalRequests.toString()),
                            _buildStatCard("Approved", approvedRequests.toString()),
                            _buildStatCard("Pending", pendingRequests.toString()),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // ================= SITE FOOTER =================
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(
                  horizontal: isMobile ? 16 : 40,
                  vertical: 24,
                ),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: Colors.white.withOpacity(0.12),
                    ),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "© 2026 RecyConnect",
                      style: TextStyle(
                        color: Colors.white38,
                        fontSize: 14,
                      ),
                    ),
                    Row(
                      children: [
                        _buildFooterLink("Dashboard", () {}),
                        const SizedBox(width: 20),
                        _buildFooterLink("About", () {}),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBrandLogo() {
    return const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text("♻️", style: TextStyle(fontSize: 28)),
        SizedBox(width: 12),
        Text(
          "RecyConnect",
          style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  List<Widget> _buildNavLinks(BuildContext context) {
    return [
      _buildNavButton("Dashboard", currentActiveTab == "Dashboard", () {}),
      _buildNavButton("Requests", false, () {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AdminRequestsScreen()));
      }),
      _buildNavButton("Users", false, () {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AdminUsersScreen()));
      }),
      _buildNavButton("Analytics", false, () {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AdminAnalyticsScreen()));
      }),
      _buildNavButton("Logout", false, () {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
      }),
    ];
  }

  Widget _buildNavButton(String text, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: active
            ? BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFFFFA500), Color(0xFFB7B700)]),
          borderRadius: BorderRadius.circular(30),
        )
            : null,
        child: Text(
          text,
          style: TextStyle(color: active ? Colors.black : Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(title, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w500)),
          const SizedBox(height: 12),
          Text(value, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFFFFC107))),
        ],
      ),
    );
  }

  Widget _buildFooterLink(String text, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Text(text, style: const TextStyle(color: Colors.white60, fontSize: 14, fontWeight: FontWeight.w500)),
    );
  }
}