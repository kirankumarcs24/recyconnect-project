import 'package:flutter/material.dart';
import 'dart:convert'; // ✅ Added for json processing
import 'package:http/http.dart' as http; // ✅ Added for live database connectivity
import 'dashboard_screen.dart';

class ChatbotScreen extends StatefulWidget {
  // 🔑 Enforces constructor user session synchronization down into the chatbot view
  final String userEmail;

  const ChatbotScreen({super.key, this.userEmail = "kiranchavan8350@gmail.com"});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  // ✅ Live Gateway URL matching your working localtunnel instance
  final String baseUrl = "http://127.0.0.1:5000";

  final List<Map<String, dynamic>> _messages = [
    {
      "text": "Hello! I am RecyBot, your AI eco-assistant. Ask me anything about sorting waste, earning Eco Points, or sustainable habits!",
      "isMe": false,
      "time": "Just now"
    }
  ];

  bool _isTyping = false;

  // 📡 Network Request: Routes text questions out to your active Node.js server loop
  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    _messageController.clear();

    setState(() {
      _messages.add({
        "text": text,
        "isMe": true,
        "time": _getCurrentTime(),
      });
      _isTyping = true;
    });
    _scrollToBottom();

    try {
      // ✅ Hits your live internet tunnel server route dynamically!
      final response = await http.post(
        Uri.parse("$baseUrl/chat"),
        headers: {"Content-Type": "application/json"},
        body: json.encode({"message": text}),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        setState(() {
          _isTyping = false;
          _messages.add({
            "text": data["reply"] ?? "No response received.",
            "isMe": false,
            "time": _getCurrentTime(),
          });
        });
      } else {
        throw Exception("Server connection failed");
      }
    } catch (e) {
      debugPrint("Chat Network Error: $e");
      setState(() {
        _isTyping = false;
        _messages.add({
          "text": "Connection issue. Please verify the active backend tunnel instance.",
          "isMe": false,
          "time": _getCurrentTime(),
        });
      });
    }
    _scrollToBottom();
  }

  String _getCurrentTime() {
    final now = DateTime.now();
    return "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}";
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF008B8B), Color(0xFF3FA34D), Color(0xFF1B4332)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // ================= NAVBAR HEADER =================
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(color: Colors.black.withOpacity(0.15)),
                child: Row(
                  children: [
                    const CircleAvatar(
                      backgroundColor: Colors.tealAccent,
                      child: Icon(Icons.smart_toy, color: Colors.black87),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "RecyBot AI",
                            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            _isTyping ? "typing..." : "Online Eco-Expert",
                            style: TextStyle(color: _isTyping ? Colors.tealAccent : Colors.white70, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => DashboardScreen(userEmail: widget.userEmail),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [Color(0xFFFFA500), Color(0xFFB7B700)]),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: const [
                            Icon(Icons.home, color: Colors.black, size: 14),
                            SizedBox(width: 4),
                            Text("Home", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 13)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // ================= CHAT MESSAGES PANEL =================
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(20),
                  physics: const BouncingScrollPhysics(),
                  itemCount: _messages.length,
                  itemBuilder: (context, index) {
                    final msg = _messages[index];
                    final isMe = msg["isMe"] as bool;
                    return _buildChatBubble(msg["text"], isMe, msg["time"]);
                  },
                ),
              ),

              // ================= FOOTER MESSAGE INPUT =================
              Container(
                padding: const EdgeInsets.all(16),
                color: Colors.black.withOpacity(0.24),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF2E4A5C),
                          borderRadius: BorderRadius.circular(25),
                          border: Border.all(color: Colors.white12),
                        ),
                        child: TextField(
                          controller: _messageController,
                          style: const TextStyle(color: Colors.white),
                          onSubmitted: (_) => _sendMessage(),
                          decoration: const InputDecoration(
                            hintText: "Ask about plastics, e-waste, rewards...",
                            hintStyle: TextStyle(color: Colors.white60, fontSize: 15),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: _sendMessage,
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(colors: [Color(0xFFFFA500), Color(0xFFB7B700)]),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.send, color: Colors.black, size: 22),
                      ),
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

  Widget _buildChatBubble(String text, bool isMe, String time) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isMe ? const Color(0xFFFFA500) : Colors.white.withOpacity(0.12),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isMe ? 18 : 0),
            bottomRight: Radius.circular(isMe ? 0 : 18),
          ),
          border: isMe ? null : Border.all(color: Colors.white10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              text,
              style: TextStyle(color: isMe ? Colors.black : Colors.white, fontSize: 16, height: 1.3),
            ),
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.bottomRight,
              child: Text(
                time,
                style: TextStyle(color: isMe ? Colors.black54 : Colors.white54, fontSize: 11),
              ),
            ),
          ],
        ),
      ),
    );
  }
}