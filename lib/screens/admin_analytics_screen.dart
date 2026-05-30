import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'login_screen.dart';
import 'admin_dashboard_screen.dart';
import 'admin_requests_screen.dart';
import 'admin_users_screen.dart';

class AdminAnalyticsScreen extends StatefulWidget {
  const AdminAnalyticsScreen({super.key});

  @override
  State<AdminAnalyticsScreen> createState() => _AdminAnalyticsScreenState();
}

class _AdminAnalyticsScreenState extends State<AdminAnalyticsScreen> {
  // ✅ Update this so your friend can actually create their account!
  final String baseUrl = "http://127.0.0.1:5000";
  String currentActiveTab = "Analytics";

  String totalWaste = "0.00 KG";
  String highestWasteType = "N/A";
  List<dynamic> wasteData = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchAnalytics();
  }

  Future<void> fetchAnalytics() async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/admin/analytics"));
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        setState(() {
          totalWaste = "${double.parse(data["totalWaste"].toString()).toStringAsFixed(2)} KG";
          highestWasteType = data["highestWasteType"] ?? "N/A";
          wasteData = data["wasteData"] ?? [];
          isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error fetching analytics: $e");
      setState(() => isLoading = false);
    }
  }

  // 🎨 FIXED COLOR ENGINE: Added discrete color categories for every waste stream type
  Color _getBarColor(String type) {
    final String lowercaseType = type.toLowerCase();

    if (lowercaseType.contains("plastic")) {
      return const Color(0xFF36A2EB); // Bright Blue
    }
    if (lowercaseType.contains("e-waste") || lowercaseType.contains("electronic")) {
      return const Color(0xFFFF6384); // Coral Red
    }
    if (lowercaseType.contains("glass")) {
      return const Color(0xFFFFCE56); // Vibrant Yellow
    }
    if (lowercaseType.contains("metal") || lowercaseType.contains("can")) {
      return const Color(0xFF4BC0C0); // Teal Cyan
    }
    if (lowercaseType.contains("biodegradable")) {
      return const Color(0xFF4CAF50); // Leaf Green
    }
    if (lowercaseType.contains("paper") || lowercaseType.contains("cardboard")) {
      return const Color(0xFFFF9F40); // Soft Orange
    }

    return const Color(0xFF9966FF); // Fallback Purple
  }

  @override
  Widget build(BuildContext context) {
    double maxWeight = 0;
    for (var item in wasteData) {
      double w = double.parse((item["total_weight"] ?? 0).toString());
      if (w > maxWeight) maxWeight = w;
    }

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

              // Content Space
              Expanded(
                child: isLoading
                    ? const Center(child: CircularProgressIndicator(color: Colors.white))
                    : RefreshIndicator(
                  onRefresh: fetchAnalytics,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Waste Collection Analytics", style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 20),
                        _buildTopMetricCard("Total Waste Collected", totalWaste),
                        const SizedBox(height: 14),
                        _buildTopMetricCard("Highest Waste Type", highestWasteType),
                        const SizedBox(height: 25),

                        // Graph Container
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(color: Colors.white.withOpacity(0.08), borderRadius: BorderRadius.circular(18), border: Border.all(color: Colors.white10)),
                          child: Column(
                            children: [
                              const Text("Waste Analysis (KG)", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 35),

                              // 🛠️ HORIZONTAL SCROLL FIX: Wraps the dynamic chart map securely
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                physics: const BouncingScrollPhysics(),
                                child: Container(
                                  height: 210,
                                  padding: const EdgeInsets.symmetric(horizontal: 8),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: wasteData.isEmpty
                                        ? [const Text("No data available", style: TextStyle(color: Colors.white54))]
                                        : wasteData.map((item) {
                                      double w = double.parse((item["total_weight"] ?? 0).toString());
                                      double pct = maxWeight > 0 ? (w / maxWeight) : 0.0;
                                      double computedBarHeight = (pct * 130).clamp(15.0, 130.0);

                                      return Container(
                                        margin: const EdgeInsets.symmetric(horizontal: 14),
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.end,
                                          children: [
                                            Text("${w.toStringAsFixed(1)} KG", style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold)),
                                            const SizedBox(height: 6),
                                            Container(
                                              width: 42,
                                              height: computedBarHeight,
                                              decoration: BoxDecoration(
                                                  color: _getBarColor(item["waste_type"] ?? ""),
                                                  borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                                                  boxShadow: const [
                                                    BoxShadow(
                                                      color: Colors.black26,
                                                      blurRadius: 4,
                                                      offset: Offset(0, 2),
                                                    )
                                                  ]
                                              ),
                                            ),
                                            const SizedBox(height: 10),

                                            // 🛠️ WRAPPER LOCK: Caps label bounds safely to eliminate multi-item rendering conflicts
                                            SizedBox(
                                              width: 95,
                                              child: Text(
                                                item["waste_type"] ?? "Other",
                                                textAlign: TextAlign.center,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(color: Colors.white, fontSize: 11, height: 1.2, fontWeight: FontWeight.w500),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    }).toList(),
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
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopMetricCard(String title, String dataText) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.08), borderRadius: BorderRadius.circular(18), border: Border.all(color: Colors.white10)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          Text(dataText, style: const TextStyle(color: Color(0xFFFFCE56), fontSize: 26, fontWeight: FontWeight.bold)),
        ],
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
      _buildNavButton("Users", currentActiveTab == "Users", () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AdminUsersScreen()))),
      _buildNavButton("Analytics", currentActiveTab == "Analytics", () {}),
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