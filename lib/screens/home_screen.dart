import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'dashboard_screen.dart';
import 'submit_waste_screen.dart';
import 'redeem_screen.dart';
import 'register_screen.dart';
import 'chatbot_screen.dart';

class HomeScreen extends StatefulWidget {
  // 🔑 Enforces constructor profile synchronization across screens
  final String userEmail;

  const HomeScreen({super.key, this.userEmail = "kiranchavan8350@gmail.com"});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {

  late AnimationController _controller;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToHowItWorksSection(bool isMobile) {
    _scrollController.animateTo(
      isMobile ? 480 : 650,
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeInOut,
    );
  }

  // ================= NAV BUTTON =================

  Widget navButton(String text, bool active) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 6),
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        gradient: active
            ? const LinearGradient(
          colors: [
            Color(0xFFFFC107),
            Color(0xFFE0B000),
          ],
        )
            : null,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: active ? Colors.black : Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
    );
  }

  // ================= FOOTER BUTTON =================

  Widget footerButton(
      BuildContext context,
      String text,
      VoidCallback onTap,
      ) {
    return GestureDetector(
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  // ================= JOIN BUTTON =================

  Widget joinButton({bool isMobile = false}) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 28 : 35,
        vertical: isMobile ? 14 : 18,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFFFA500),
            Color(0xFFB7B700),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        "Join Now",
        style: TextStyle(
          color: Colors.black,
          fontSize: isMobile ? 20 : 24,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // ================= STAT CARD =================

  Widget statCard(String value, String label, {bool isMobile = false}) {
    return Container(
      width: isMobile ? null : 140,
      padding: EdgeInsets.all(isMobile ? 12 : 18),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: isMobile ? 24 : 30,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white70,
              fontSize: isMobile ? 13 : 16,
            ),
          ),
        ],
      ),
    );
  }

  // ================= HOW CARD =================

  Widget howCard(String title, String subtitle) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.10),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(
          color: Colors.white10,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFFFFB000),
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            subtitle,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // ================= EARTH =================

  Widget earthWidget({double size = 220}) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.rotate(
          angle: _controller.value * 2 * math.pi,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const RadialGradient(
                colors: [
                  Color(0xFF16C79A),
                  Color(0xFF006C84),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.tealAccent.withOpacity(0.25),
                  blurRadius: 40,
                  spreadRadius: 4,
                ),
              ],
            ),
            child: ClipOval(
              child: Stack(
                children: [
                  Positioned(
                    top: size * 0.4,
                    left: size * 0.34,
                    child: Container(
                      width: size * 0.5,
                      height: size * 0.25,
                      decoration: BoxDecoration(
                        color: const Color(0xFFA7B91A),
                        borderRadius: BorderRadius.circular(50),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: size * 0.3,
                    right: size * 0.22,
                    child: Container(
                      width: size * 0.27,
                      height: size * 0.16,
                      decoration: BoxDecoration(
                        color: const Color(0xFF4A8B43),
                        borderRadius: BorderRadius.circular(50),
                      ),
                    ),
                  ),
                  Positioned(
                    top: size * 0.16,
                    right: size * 0.16,
                    child: Container(
                      width: size * 0.1,
                      height: size * 0.1,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Positioned(
                    top: size * 0.25,
                    left: size * 0.2,
                    child: Container(
                      width: size * 0.16,
                      height: size * 0.16,
                      decoration: const BoxDecoration(
                        color: Color(0xFFE0A51A),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: size * 0.16,
                    right: size * 0.11,
                    child: Container(
                      width: size * 0.11,
                      height: size * 0.11,
                      decoration: const BoxDecoration(
                        color: Color(0xFF4DAA57),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ), // 🔑 FIX: Cleanly closed bracket parameters loop
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 900;

    final double computedEarthSize = isMobile ? (width * 0.5).clamp(150.0, 200.0) : 220.0;

    return Scaffold(
      body: Container(
        width: double.infinity,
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
          child: SingleChildScrollView(
            controller: _scrollController,
            physics: const BouncingScrollPhysics(),
            child: Column(
              children: [

                // ================= NAVBAR =================

                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 16 : 25,
                    vertical: isMobile ? 16 : 25,
                  ),
                  color: Colors.black.withOpacity(0.08),
                  child: isMobile
                      ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: const [
                          Icon(
                            Icons.recycling,
                            color: Colors.tealAccent,
                            size: 30,
                          ),
                          SizedBox(width: 10),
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
                      const SizedBox(height: 16),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        child: Row(
                          children: [
                            navButton("Home", true),
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const RegisterScreen(),
                                  ),
                                );
                              },
                              child: navButton("Register", false),
                            ),
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const ChatbotScreen(),
                                  ),
                                );
                              },
                              child: navButton("RecyBot AI 🤖", false),
                            ),
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => SubmitWasteScreen(userEmail: widget.userEmail),
                                  ),
                                );
                              },
                              child: navButton("Submit Waste", false),
                            ),
                            // ✅ REPLACE IT WITH THIS CORRECT MOBILE BLOCK:
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => RedeemScreen(userEmail: widget.userEmail), // 🔑 Passes active user email!
                                  ),
                                );
                              },
                              child: navButton("Redeem", false),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                      : Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: const [
                          Icon(
                            Icons.recycling,
                            color: Colors.tealAccent,
                            size: 45,
                          ),
                          SizedBox(width: 20),
                          Text(
                            "RecyConnect",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 42,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          navButton("Home", true),
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const RegisterScreen(),
                                ),
                              );
                            },
                            child: navButton("Register", false),
                          ),
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const ChatbotScreen(),
                                ),
                              );
                            },
                            child: navButton("RecyBot AI 🤖", false),
                          ),
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  // 🔑 FIXED: Feeds email profile snapshots into submission constructor
                                  builder: (_) => SubmitWasteScreen(userEmail: widget.userEmail),
                                ),
                              );
                            },
                            child: navButton("Submit Waste", false),
                          ),
                          // ✅ REPLACE IT WITH THIS CORRECT DESKTOP BLOCK:
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => RedeemScreen(userEmail: widget.userEmail), // 🔑 Passes active user email!
                                ),
                              );
                            },
                            child: navButton("Redeem", false),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // ================= HERO =================

                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 20 : 60,
                    vertical: isMobile ? 35 : 60,
                  ),
                  child: isMobile
                      ? Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      heroText(isMobile),
                      const SizedBox(height: 40),
                      Center(
                        child: earthWidget(size: computedEarthSize),
                      ),
                    ],
                  )
                      : Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: heroText(isMobile),
                      ),
                      const SizedBox(width: 50),
                      earthWidget(size: computedEarthSize),
                    ],
                  ),
                ),

                // ================= STATS =================

                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 20 : 50,
                  ),
                  child: isMobile
                      ? Row(
                    children: [
                      Expanded(child: statCard("85 kg", "Recycled", isMobile: true)),
                      const SizedBox(width: 10),
                      Expanded(child: statCard("570", "Eco Points", isMobile: true)),
                      const SizedBox(width: 10),
                      Expanded(child: statCard("3", "Partners", isMobile: true)),
                    ],
                  )
                      : Wrap(
                    spacing: 25,
                    runSpacing: 25,
                    children: [
                      statCard("85 kg", "Recycled"),
                      statCard("570", "Eco Points"),
                      statCard("3", "Partners"),
                    ],
                  ),
                ),

                // ================= HOW IT WORKS =================

                const SizedBox(height: 60),

                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 20 : 50,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "How it works",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isMobile ? 32 : 40,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 30),
                      isMobile
                          ? Column(
                        children: [
                          howCard(
                            "1. Add Entry",
                            "Record material type and weight. Points are calculated automatically.",
                          ),
                          const SizedBox(height: 16),
                          howCard(
                            "2. Eco Wallet",
                            "Points are stored in your wallet. Track balance and redeem for vouchers.",
                          ),
                          const SizedBox(height: 16),
                          howCard(
                            "3. Impact",
                            "Visualize your CO₂ savings and environmental contribution.",
                          ),
                        ],
                      )
                          : Row(
                        children: [
                          Expanded(
                            child: howCard(
                              "1. Add Entry",
                              "Record material type and weight. Points are calculated automatically.",
                            ),
                          ),
                          const SizedBox(width: 30),
                          Expanded(
                            child: howCard(
                              "2. Eco Wallet",
                              "Points are stored in your wallet. Track balance and redeem for vouchers.",
                            ),
                          ),
                          const SizedBox(width: 30),
                          Expanded(
                            child: howCard(
                              "3. Impact",
                              "Visualize your CO₂ savings and environmental contribution.",
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // ================= CTA =================

                const SizedBox(height: 60),

                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 20 : 50,
                  ),
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      horizontal: isMobile ? 24 : 45,
                      vertical: isMobile ? 35 : 45,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.22),
                      borderRadius: BorderRadius.circular(35),
                    ),
                    child: isMobile
                        ? Column(
                      children: [
                        const Text(
                          "Ready to start recycling?",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 24),
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const RegisterScreen(),
                              ),
                            );
                          },
                          child: joinButton(isMobile: true),
                        ),
                      ],
                    )
                        : Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Ready to start recycling?",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const RegisterScreen(),
                              ),
                            );
                          },
                          child: joinButton(),
                        ),
                      ],
                    ),
                  ),
                ),

                // ================= FOOTER =================

                const SizedBox(height: 60),

                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 20 : 50,
                    vertical: 30,
                  ),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        color: Colors.white.withOpacity(0.12),
                      ),
                    ),
                  ),
                  child: isMobile
                      ? Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          footerButton(
                            context,
                            "Dashboard",
                                () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  // 🔑 FIXED: Wired user dashboard session payload routing channel
                                  builder: (_) => DashboardScreen(userEmail: widget.userEmail),
                                ),
                              );
                            },
                          ),
                          const SizedBox(width: 30),
                          footerButton(
                            context,
                            "How It Works",
                                () => _scrollToHowItWorksSection(isMobile),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        "© 2026 RecyConnect",
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  )
                      : Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "© 2026 RecyConnect",
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 18,
                        ),
                      ),
                      Row(
                        children: [
                          footerButton(
                            context,
                            "Dashboard",
                                () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => DashboardScreen(userEmail: widget.userEmail),
                                ),
                              );
                            },
                          ),
                          const SizedBox(width: 35),
                          footerButton(
                            context,
                            "How It Works",
                                () => _scrollToHowItWorksSection(isMobile),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ================= HERO TEXT =================

  Widget heroText(bool isMobile) {
    return Column(
      crossAxisAlignment: isMobile ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: double.infinity,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: isMobile ? Alignment.center : Alignment.topLeft,
            child: Text(
              "Turn Waste into",
              maxLines: 1,
              softWrap: false,
              style: TextStyle(
                color: Colors.white,
                fontSize: isMobile ? 42 : 72,
                fontWeight: FontWeight.bold,
                height: 1.1,
              ),
            ),
          ),
        ),

        const SizedBox(height: 5),

        Text(
          "Worth",
          style: TextStyle(
            color: const Color(0xFFFFC107),
            fontSize: isMobile ? 58 : 90,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 20),

        SizedBox(
          width: isMobile ? double.infinity : 650,
          child: Text(
            "RecyConnect connects communities and recyclers — rewarding eco-friendly actions with points that convert to cash or donations.",
            textAlign: isMobile ? TextAlign.center : TextAlign.start,
            style: TextStyle(
              color: Colors.white,
              fontSize: isMobile ? 16 : 28,
              height: 1.6,
            ),
          ),
        ),

        const SizedBox(height: 30),

        Wrap(
          alignment: WrapAlignment.start,
          spacing: 16,
          runSpacing: 16,
          children: [
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const RegisterScreen(),
                  ),
                );
              },
              child: joinButton(isMobile: isMobile),
            ),
            GestureDetector(
              onTap: () => _scrollToHowItWorksSection(isMobile),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: isMobile ? 28 : 35,
                  vertical: isMobile ? 14 : 20,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.white38,
                  ),
                ),
                child: Text(
                  "How it works",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isMobile ? 20 : 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}