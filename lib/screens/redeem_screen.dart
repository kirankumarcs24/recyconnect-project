import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'home_screen.dart';

class RedeemScreen extends StatefulWidget {
  // 🔑 Enforces tracking of the active session email identity without dangerous fallbacks
  final String userEmail;

  const RedeemScreen({super.key, required this.userEmail}); // 👈 CHANGED: Made email strictly required

  @override
  State<RedeemScreen> createState() => _RedeemScreenState();
}

class _RedeemScreenState extends State<RedeemScreen> {
  final String baseUrl = "http://127.0.0.1:5000";// 🔑 Ensure this is consistent!

  // ✅ NEW UPDATED STARTING STATES:
  int pointBalance = 0;
  bool isLoading = true; // This guarantees the loader spinner runs until fetchUserPoints() finishes!

  @override
  void initState() {
    super.initState();
    fetchUserPoints();
  }

  // 📡 Network Request: Pulls real-time live eco points from PostgreSQL
  Future<void> fetchUserPoints() async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/user/${widget.userEmail.trim()}"));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        if (mounted) {
          setState(() {
            pointBalance = int.parse((data["user"]["points"] ?? 0).toString());
            isLoading = false;
          });
        }
      } else {
        if (mounted) setState(() => isLoading = false);
      }
    } catch (e) {
      debugPrint("Points Fetch Exception: $e");
      if (mounted) setState(() => isLoading = false);
    }
  }

  // 🎁 Network Request: Substracts cost from balance when a button is clicked
  Future<void> claimRewardItem(String rewardName, int pointsCost) async {
    if (pointBalance < pointsCost) {
      _showFeedbackDialog("Insufficient Points", "You need $pointsCost pts for this item. Keep recycling! ♻️", isSuccess: false);
      return;
    }

    setState(() => isLoading = true);

    try {
      final response = await http.post(
        Uri.parse("$baseUrl/redeem-reward"),
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          "email": widget.userEmail.trim(),
          "rewardName": rewardName,
          "pointsCost": pointsCost,
        }),
      );

      if (response.statusCode == 200) {
        // Refresh balance live on the screen
        await fetchUserPoints();
        _showFeedbackDialog("Success! 🎉", "Your digital coupon for '$rewardName' has been sent directly to your email inbox!", isSuccess: true);
      } else {
        setState(() => isLoading = false);
        _showFeedbackDialog("Deduction Error", "Server could not process transaction loop points.", isSuccess: false);
      }
    } catch (e) {
      setState(() => isLoading = false);
      debugPrint("Reward Processing Exception: $e");
    }
  }

  void _showFeedbackDialog(String title, String content, {required bool isSuccess}) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF004D40),
        title: Text(title, style: TextStyle(color: isSuccess ? Colors.tealAccent : Colors.orangeAccent, fontWeight: FontWeight.bold)),
        content: Text(content, style: const TextStyle(color: Colors.white)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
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
              Color(0xFFD9A514),
              Color(0xFF3FA34D),
              Color(0xFF00838F),
            ],
          ),
        ),
        child: SafeArea(
          child: isLoading
              ? const Center(child: CircularProgressIndicator(color: Colors.white))
              : Column(
            children: [
              // ================= NAVBAR =================
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(
                  horizontal: isMobile ? 16 : 40,
                  vertical: 20,
                ),
                color: Colors.transparent,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.recycling, color: Colors.white, size: 30),
                        const SizedBox(width: 10),
                        Text(
                          "RecyConnect",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: isMobile ? 22 : 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => HomeScreen(userEmail: widget.userEmail),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: const Text(
                          "Home",
                          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // ================= SCROLLABLE CONTENT =================
              Expanded(
                child: RefreshIndicator(
                  onRefresh: fetchUserPoints,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.symmetric(
                      horizontal: isMobile ? 16 : 40,
                      vertical: 20,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // LIVE BALANCE CARD
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(30),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(25),
                            border: Border.all(color: Colors.white10),
                          ),
                          child: Column(
                            children: [
                              const Text(
                                "Available Eco Points",
                                style: TextStyle(color: Colors.white70, fontSize: 18, fontWeight: FontWeight.w500),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                "$pointBalance",
                                style: const TextStyle(color: Colors.white, fontSize: 55, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 10),
                              const Text(
                                "Keep recycling to earn more rewards",
                                textAlign: TextAlign.center,
                                style: TextStyle(color: Colors.white60, fontSize: 14),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 40),

                        const Text(
                          "Available Rewards",
                          style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                        ),

                        const SizedBox(height: 20),

                        // RESPONSIVE REWARDS LAYOUT
                        if (!isMobile)
                          GridView.count(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisCount: 3,
                            crossAxisSpacing: 20,
                            mainAxisSpacing: 20,
                            childAspectRatio: 0.82,
                            children: [
                              desktopRewardCard("BookMyShow Voucher", "Get free movie tickets.", 150, RewardIconType.movieTicket),
                              desktopRewardCard("Zomato Food Coupon", "Order food and save flat.", 250, RewardIconType.foodCoupon),
                              desktopRewardCard("Amazon Pay Gift Card", "Convert points directly into cash.", 500, RewardIconType.amazonWallet),
                              desktopRewardCard("Myntra Shopping Off", "Claim heavy off coupons.", 350, RewardIconType.shoppingBag),
                              desktopRewardCard("Petrol Fuel Voucher", "Get fuel discounts.", 400, RewardIconType.fuelPump),
                            ],
                          )
                        else
                          Column(
                            children: [
                              mobileRewardCard("BookMyShow Voucher", 150, RewardIconType.movieTicket),
                              const SizedBox(height: 15),
                              mobileRewardCard("Zomato Food Coupon", 250, RewardIconType.foodCoupon),
                              const SizedBox(height: 15),
                              mobileRewardCard("Amazon Pay Gift Card", 500, RewardIconType.amazonWallet),
                              const SizedBox(height: 15),
                              mobileRewardCard("Myntra Shopping Off", 350, RewardIconType.shoppingBag),
                              const SizedBox(height: 15),
                              mobileRewardCard("Petrol Fuel Voucher", 400, RewardIconType.fuelPump),
                            ],
                          ),
                        const SizedBox(height: 50),
                        const Center(
                          child: Text(
                            "© 2026 RecyConnect",
                            style: TextStyle(color: Colors.white38, fontSize: 14),
                          ),
                        ),
                        const SizedBox(height: 20),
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

  // ================= DESKTOP CARD VIEW =================
  Widget desktopRewardCard(String title, String subtitle, int pointsCost, RewardIconType type) {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CustomPaint(size: const Size(55, 45), painter: RewardIconPainter(type: type)),
          const SizedBox(height: 22),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFFFFC107), fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Text(subtitle, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 14)),
          const Spacer(),
          Container(
            width: double.infinity,
            height: 45,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: const LinearGradient(colors: [Color(0xFFFFA500), Color(0xFFB7B700)]),
            ),
            child: ElevatedButton(
              onPressed: () => claimRewardItem(title, pointsCost),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(
                "Redeem ($pointsCost Pts)",
                style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================= MOBILE CARD VIEW =================
  Widget mobileRewardCard(String title, int pointsCost, RewardIconType type) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          CustomPaint(size: const Size(42, 36), painter: RewardIconPainter(type: type)),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text("$pointsCost Points", style: const TextStyle(color: Colors.white70, fontSize: 14)),
              ],
            ),
          ),
          Container(
            height: 38,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(colors: [Color(0xFFFFA500), Color(0xFFB7B700)]),
            ),
            child: ElevatedButton(
              onPressed: () => claimRewardItem(title, pointsCost),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              child: const Text("Redeem", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}

enum RewardIconType { movieTicket, foodCoupon, amazonWallet, shoppingBag, fuelPump }

class RewardIconPainter extends CustomPainter {
  final RewardIconType type;
  RewardIconPainter({required this.type});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill..isAntiAlias = true;

    if (type == RewardIconType.movieTicket) {
      paint.color = const Color(0xFFE53935);
      final ticketRect = RRect.fromRectAndRadius(Rect.fromLTWH(0, size.height * 0.1, size.width, size.height * 0.8), const Radius.circular(8));
      canvas.drawRRect(ticketRect, paint);
      paint.color = Colors.black.withValues(alpha: 0.3);
      canvas.drawCircle(Offset(0, size.height / 2), size.height * 0.16, paint);
      canvas.drawCircle(Offset(size.width, size.height / 2), size.height * 0.16, paint);
    }
    else if (type == RewardIconType.foodCoupon) {
      paint.color = const Color(0xFFFFB300);
      final pizzaPath = Path()..moveTo(size.width / 2, 0)..lineTo(size.width * 0.1, size.height * 0.8)..lineTo(size.width * 0.9, size.height * 0.8)..close();
      canvas.drawPath(pizzaPath, paint);
      paint.color = const Color(0xFFD84315);
      canvas.drawCircle(Offset(size.width * 0.4, size.height * 0.45), 3, paint);
    }
    else if (type == RewardIconType.amazonWallet) {
      paint.color = const Color(0xFF00ACC1);
      final baseCard = RRect.fromRectAndRadius(Rect.fromLTWH(0, size.height * 0.15, size.width, size.height * 0.7), const Radius.circular(6));
      canvas.drawRRect(baseCard, paint);
      paint.color = const Color(0xFFFFD54F);
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(size.width * 0.15, size.height * 0.35, size.width * 0.22, size.height * 0.28), const Radius.circular(3)), paint);
    }
    else if (type == RewardIconType.shoppingBag) {
      paint.color = const Color(0xFFEC407A);
      final bagBody = Path()..moveTo(size.width * 0.2, size.height * 0.3)..lineTo(size.width * 0.8, size.height * 0.3)..lineTo(size.width * 0.88, size.height * 0.95)..lineTo(size.width * 0.12, size.height * 0.95)..close();
      canvas.drawPath(bagBody, paint);
    }
    else if (type == RewardIconType.fuelPump) {
      paint.color = const Color(0xFF26A69A);
      final pumpBody = RRect.fromRectAndRadius(Rect.fromLTWH(size.width * 0.2, size.height * 0.1, size.width * 0.55, size.height * 0.85), const Radius.circular(5));
      canvas.drawRRect(pumpBody, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}