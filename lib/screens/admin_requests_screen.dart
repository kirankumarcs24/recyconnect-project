import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'login_screen.dart';
import 'admin_dashboard_screen.dart';
import 'admin_users_screen.dart';
import 'admin_analytics_screen.dart';

class AdminRequestsScreen extends StatefulWidget {
  const AdminRequestsScreen({super.key});

  @override
  State<AdminRequestsScreen> createState() => _AdminRequestsScreenState();
}

class _AdminRequestsScreenState extends State<AdminRequestsScreen> {
  // CONFIGURATION: Replace with your laptop's Wi-Fi IP address
  // ✅ Update this so your friend can actually create their account!
  final String baseUrl = "http://127.0.0.1:5000";
  String currentActiveTab = "Requests";
  List<dynamic> requestsData = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchRequests();
  }

  // HTTP GET to your Node.js /admin/requests endpoint
  Future<void> fetchRequests() async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/admin/requests"));
      if (response.statusCode == 200) {
        setState(() {
          requestsData = json.decode(response.body);
          isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error fetching requests: $e");
      setState(() => isLoading = false);
    }
  }

  // HTTP PUT to your Node.js /admin/update-status/:id endpoint
  Future<void> _updateStatus(int id, String newStatus) async {
    try {
      final response = await http.put(
        Uri.parse("$baseUrl/admin/update-status/$id"),
        headers: {"Content-Type": "application/json"},
        body: json.encode({"status": newStatus}),
      );

      if (response.statusCode == 200) {
        // Refresh the table data instantly after updating
        fetchRequests();

        Color snackColor = newStatus == "Approved" ? const Color(0xFF28A745) : const Color(0xFFE53935);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Request #$id $newStatus and email sent!"),
            backgroundColor: snackColor,
          ),
        );
      }
    } catch (e) {
      debugPrint("Error updating status: $e");
    }
  }

  Color _getStatusColor(String status) {
    if (status == "Approved") return const Color(0xFF28A745);
    if (status == "Rejected") return const Color(0xFFE53935);
    return const Color(0xFFFF9800); // Pending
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

              // Table Content
              Expanded(
                child: isLoading
                    ? const Center(child: CircularProgressIndicator(color: Colors.white))
                    : RefreshIndicator(
                  onRefresh: fetchRequests,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 30),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Waste Requests Management",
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
                              columnSpacing: 20,
                              headingTextStyle: const TextStyle(color: Color(0xFFC9CF27), fontSize: 15, fontWeight: FontWeight.bold),
                              dataTextStyle: const TextStyle(color: Colors.white, fontSize: 13),
                              columns: const [
                                DataColumn(label: Text("Name")),
                                DataColumn(label: Text("Waste Type")),
                                DataColumn(label: Text("Weight")),
                                DataColumn(label: Text("Status")),
                                DataColumn(label: Text("Actions")),
                              ],
                              rows: requestsData.map((item) {
                                return DataRow(
                                  cells: [
                                    DataCell(Text(item["name"] ?? "N/A")),
                                    DataCell(Text(item["waste_type"] ?? "N/A")),
                                    DataCell(Text("${item["weight"] ?? 0} KG")),
                                    DataCell(
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: _getStatusColor(item["status"] ?? "Pending"),
                                          borderRadius: BorderRadius.circular(30),
                                        ),
                                        child: Text(item["status"] ?? "Pending", style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                                      ),
                                    ),
                                    DataCell(
                                      item["status"] == "Pending"
                                          ? Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          ElevatedButton(
                                            onPressed: () => _updateStatus(item["id"], "Approved"),
                                            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF28A745)),
                                            child: const Text("Approve", style: TextStyle(color: Colors.white, fontSize: 12)),
                                          ),
                                          const SizedBox(width: 6),
                                          ElevatedButton(
                                            onPressed: () => _updateStatus(item["id"], "Rejected"),
                                            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE53935)),
                                            child: const Text("Reject", style: TextStyle(color: Colors.white, fontSize: 12)),
                                          ),
                                        ],
                                      )
                                          : const Text("Processed", style: TextStyle(color: Colors.white38, fontStyle: FontStyle.italic)),
                                    ),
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
      _buildNavButton("Requests", currentActiveTab == "Requests", () {}),
      _buildNavButton("Users", currentActiveTab == "Users", () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AdminUsersScreen()))),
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