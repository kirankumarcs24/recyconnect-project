import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'login_screen.dart';
import 'home_screen.dart';
import 'submit_waste_screen.dart';
import 'chatbot_screen.dart';
import 'redeem_screen.dart';

class DashboardScreen extends StatefulWidget {
  final String userEmail; // 🔑 Enforces tracking of the active session email identity

  const DashboardScreen({super.key, required this.userEmail});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  // ✅ CHANGE THIS LINE IN YOUR FILE:
  final String baseUrl = "http://127.0.0.1:5000";
  String userName = "User";
  int pointBalance = 0;
  double totalRecycledWeight = 0.0;
  List<dynamic> userActivityHistory = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchUserProfileData();
  }

  Future<void> fetchUserProfileData() async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/user/${widget.userEmail.trim()}"));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        if (mounted) {
          setState(() {
            userName = data["user"]["name"] ?? "User";
            pointBalance = int.parse((data["user"]["points"] ?? 0).toString());
            totalRecycledWeight = double.parse((data["user"]["totalRecycled"] ?? 0.0).toString());
            userActivityHistory = data["activity"] ?? [];
            isLoading = false;
          });
        }
      } else {
        if (mounted) setState(() => isLoading = false);
      }
    } catch (e) {
      debugPrint("User Engine Fetch Exception: $e");
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ================= CUSTOM APP DRAWER / NAVBAR NAVIGATION FOR SAFETY =================
      appBar: AppBar(
        title: const Text("User Portal Dashboard", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF3FA34D),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.home, color: Colors.white),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => HomeScreen(userEmail: widget.userEmail)),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.add_box, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => SubmitWasteScreen(userEmail: widget.userEmail)),
              );
            },
          ),
        ],
      ),
      drawer: Drawer(
        backgroundColor: const Color(0xFF1B4332),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(color: Color(0xFF3FA34D)),
              accountName: Text(userName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              accountEmail: Text(widget.userEmail),
              currentAccountPicture: const CircleAvatar(backgroundColor: Colors.tealAccent, child: Icon(Icons.person, color: Colors.black)),
            ),
            ListTile(
              leading: const Icon(Icons.home, color: Colors.white),
              title: const Text("Go to Home Marketplace", style: TextStyle(color: Colors.white)),
              onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomeScreen(userEmail: widget.userEmail))),
            ),
            ListTile(
              leading: const Icon(Icons.recycling, color: Colors.white),
              title: const Text("Schedule Waste Pickup", style: TextStyle(color: Colors.white)),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SubmitWasteScreen(userEmail: widget.userEmail))),
            ),
            ListTile(
              leading: const Icon(Icons.smart_toy, color: Colors.white),
              title: const Text("Chat with RecyBot AI", style: TextStyle(color: Colors.white)),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChatbotScreen(userEmail: widget.userEmail))),
            ),
            ListTile(
              leading: const Icon(Icons.card_giftcard, color: Colors.white),
              title: const Text("Redeem Vouchers Wallet", style: TextStyle(color: Colors.white)),
              onTap: () {
                // 🔑 FIXED: Forward the active context email into the destination constructor
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => RedeemScreen(userEmail: widget.userEmail),
                  ),
                );
              },
            ),
            const Divider(color: Colors.white24),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.redAccent),
              title: const Text("Logout Session", style: TextStyle(color: Colors.redAccent)),
              onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen())),
            ),
          ],
        ),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF3FA34D), Color(0xFF007C91), Color(0xFF034078)],
          ),
        ),
        child: SafeArea(
          child: isLoading
              ? const Center(child: CircularProgressIndicator(color: Colors.white))
              : RefreshIndicator(
            onRefresh: fetchUserProfileData,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // HEADER USER PROFILE SECTION
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Hello, $userName 👋",
                            style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
                          ),
                          const Text("Ready to save the planet today?", style: TextStyle(color: Colors.white70, fontSize: 14)),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.logout, color: Colors.white),
                        onPressed: () {
                          Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
                        },
                      )
                    ],
                  ),

                  const SizedBox(height: 30),

                  // USER STATS CARDS ROW
                  Row(
                    children: [
                      Expanded(child: _buildMetricBox("Eco Points", "$pointBalance pts", Colors.amber)),
                      const SizedBox(width: 16),
                      Expanded(child: _buildMetricBox("Total Recycled", "${totalRecycledWeight.toStringAsFixed(1)} KG", Colors.tealAccent)),
                    ],
                  ),

                  const SizedBox(height: 35),

                  // RECENT ACTIVITY TITLE
                  const Text(
                    "Your Recycling Submissions",
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 15),

                  // USER SUBMISSIONS DATA CARD
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: Colors.white10),
                    ),
                    child: userActivityHistory.isEmpty
                        ? const Center(child: Padding(padding: EdgeInsets.all(20), child: Text("No submissions yet. Start recycling!", style: TextStyle(color: Colors.white60))))
                        : ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: userActivityHistory.length,
                      separatorBuilder: (_, __) => const Divider(color: Colors.white12),
                      itemBuilder: (context, index) {
                        final item = userActivityHistory[index];
                        final String status = item["status"] ?? "Pending";

                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const CircleAvatar(backgroundColor: Colors.white12, child: Icon(Icons.eco, color: Colors.greenAccent)),
                          title: Text(item["waste_type"] ?? "Waste Item", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          subtitle: Text("${item["weight"] ?? 0} KG Recycled", style: const TextStyle(color: Colors.white60)),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: status.toLowerCase() == "approved" ? Colors.green.withValues(alpha: 0.3) : Colors.orange.withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              status,
                              style: TextStyle(color: status.toLowerCase() == "approved" ? Colors.greenAccent : Colors.orangeAccent, fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMetricBox(String label, String value, Color accentColor) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 14)),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(color: accentColor, fontSize: 24, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}