import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dashboard_screen.dart';

class SubmitWasteScreen extends StatefulWidget {
  // Passed down user email from the active login instance to tie records together in PostgreSQL
  final String userEmail;

  const SubmitWasteScreen({super.key, required this.userEmail});

  @override
  State<SubmitWasteScreen> createState() => _SubmitWasteScreenState();
}

class _SubmitWasteScreenState extends State<SubmitWasteScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController weightController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController dateController = TextEditingController();

  // Target reverse-tethered ADB tunnel endpoint routing down the physical USB cord
  // ✅ Update this so your friend can actually create their account!
  final String baseUrl = "http://127.0.0.1:5000";

  String selectedWasteType = "Select waste type";
  int calculatedPoints = 0;
  bool isSubmitting = false;

  final List<String> wasteTypes = [
    "Plastic Bottles",
    "Paper / Cardboard",
    "E-Waste",
    "Metal Cans",
    "Biodegradable Substance",
    "Glass Waste",
    "Old Clothes",
    "Battery Waste",
  ];

  final Map<String, int> pointsMultiplier = {
    "Plastic Bottles": 10,
    "Paper / Cardboard": 5,
    "E-Waste": 25,
    "Metal Cans": 15,
    "Biodegradable Substance": 4,
    "Glass Waste": 12,
    "Old Clothes": 8,
    "Battery Waste": 30,
  };

  @override
  void initState() {
    super.initState();
    weightController.addListener(_calculateLivePoints);
  }

  @override
  void dispose() {
    weightController.dispose();
    addressController.dispose();
    dateController.dispose();
    super.dispose();
  }

  void _calculateLivePoints() {
    final text = weightController.text;
    if (text.isEmpty || selectedWasteType == "Select waste type") {
      setState(() => calculatedPoints = 0);
      return;
    }
    final double? weight = double.tryParse(text);
    if (weight != null && weight > 0) {
      setState(() {
        calculatedPoints = (weight * (pointsMultiplier[selectedWasteType] ?? 0)).round();
      });
    } else {
      setState(() => calculatedPoints = 0);
    }
  }

  Future<void> pickDateTime() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );

    if (pickedDate != null) {
      TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );

      if (pickedTime != null) {
        setState(() {
          // Formats date into standard ISO compliant syntax structure strings cleanly
          dateController.text =
          "${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')}";
        });
      }
    }
  }

  Future<void> _submitPickupRequest() async {
    if (!_formKey.currentState!.validate()) return;
    if (selectedWasteType == "Select waste type") {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please choose a valid waste material category type."), backgroundColor: Colors.orange),
      );
      return;
    }

    setState(() => isSubmitting = true);

    try {
      // 🛠️ FIXED PAYLOAD: Key signatures updated to align with Node backend destructurers
      final Map<String, dynamic> requestPayload = {
        "email": widget.userEmail.trim(),
        "wasteType": selectedWasteType,
        "weight": double.parse(weightController.text),
        "address": addressController.text.trim(),
        "pickupDate": dateController.text,
      };

      final response = await http.post(
        Uri.parse("$baseUrl/submit-waste"),
        headers: {"Content-Type": "application/json"},
        body: json.encode(requestPayload),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("🎉 Pickup Request successfully saved to database!"), backgroundColor: Colors.green),
          );

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => DashboardScreen(userEmail: widget.userEmail)),
          );
        }
      } else {
        final errorData = json.decode(response.body);
        _showError(errorData["error"] ?? "Failed to register request on backend.");
      }
    } catch (e) {
      debugPrint("Submission Exception: $e");
      _showError("Network unreachable. Confirm local IP settings and firewall rules.");
    } finally {
      if (mounted) setState(() => isSubmitting = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: const Color(0xFFE53935)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Color(0xFFD89B12), Color(0xFF3FA34D), Color(0xFF008B8B)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  // ================= NAVBAR =================
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                    decoration: BoxDecoration(color: Colors.black.withOpacity(0.15)),
                    child: Row(
                      children: [
                        const Icon(Icons.recycling, color: Colors.tealAccent, size: 30),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            "RecyConnect",
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                          ),
                        ),

                        GestureDetector(
                          onTap: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(builder: (context) => DashboardScreen(userEmail: widget.userEmail)),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(colors: [Color(0xFFFFA500), Color(0xFFB7B700)]),
                              borderRadius: BorderRadius.circular(30),
                              boxShadow: [BoxShadow(color: Colors.yellow.withOpacity(0.4), blurRadius: 12)],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: const [
                                Icon(Icons.home, color: Colors.black, size: 16),
                                SizedBox(width: 4),
                                Text(
                                  "Home",
                                  style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 14),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ================= FORM BODY CONTAINER =================
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(26),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: Colors.white24),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Schedule Pickup",
                            style: TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 35),

                          _buildFieldTitle("Waste Type"),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2E4A5C),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: const Color(0xFFFFA500)),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: selectedWasteType,
                                dropdownColor: const Color(0xFF2E4A5C),
                                iconEnabledColor: Colors.white,
                                isExpanded: true,
                                style: const TextStyle(color: Colors.white, fontSize: 18),
                                items: [
                                  const DropdownMenuItem(
                                    value: "Select waste type",
                                    child: Text("Select waste type"),
                                  ),
                                  ...wasteTypes.map((type) {
                                    return DropdownMenuItem(value: type, child: Text(type));
                                  }).toList(),
                                ],
                                onChanged: (value) {
                                  setState(() {
                                    selectedWasteType = value!;
                                  });
                                  _calculateLivePoints();
                                },
                              ),
                            ),
                          ),
                          const SizedBox(height: 30),

                          _buildFieldTitle("Approx Weight (kg)"),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: weightController,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            style: const TextStyle(color: Colors.white),
                            decoration: _inputDecoration("e.g. 5"),
                            validator: (v) {
                              if (v == null || v.isEmpty) return "Enter estimated payload weight";
                              if (double.tryParse(v) == null || double.parse(v) <= 0) return "Enter a valid positive number";
                              return null;
                            },
                          ),
                          const SizedBox(height: 30),

                          _buildFieldTitle("Pickup Address"),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: addressController,
                            maxLines: 3,
                            style: const TextStyle(color: Colors.white),
                            decoration: _inputDecoration("Apartment, Street, City"),
                            validator: (v) => (v == null || v.trim().isEmpty) ? "Delivery address context required" : null,
                          ),
                          const SizedBox(height: 30),

                          _buildFieldTitle("Preferred Date"),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: dateController,
                            readOnly: true,
                            onTap: pickDateTime,
                            style: const TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              hintText: "Select pickup date",
                              hintStyle: const TextStyle(color: Colors.white70),
                              suffixIcon: const Icon(Icons.calendar_month, color: Colors.tealAccent),
                              filled: true,
                              fillColor: Colors.white24,
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                            ),
                            validator: (v) => (v == null || v.isEmpty) ? "Please choose slot window allocation" : null,
                          ),
                          const SizedBox(height: 30),

                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(color: Colors.black12, borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.white10)),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text("Estimated Rewards:", style: TextStyle(color: Colors.white70, fontSize: 15, fontWeight: FontWeight.w500)),
                                Text("+$calculatedPoints PTS", style: const TextStyle(color: Color(0xFFFFC107), fontSize: 20, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                          const SizedBox(height: 35),

                          Container(
                            width: double.infinity,
                            height: 60,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(colors: [Color(0xFFFFA500), Color(0xFFB7B700)]),
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: [BoxShadow(color: Colors.yellow.withOpacity(0.3), blurRadius: 10)],
                            ),
                            child: ElevatedButton(
                              onPressed: isSubmitting ? null : _submitPickupRequest,
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent),
                              child: isSubmitting
                                  ? const CircularProgressIndicator(color: Colors.black)
                                  : const Text(
                                "Submit Request",
                                style: TextStyle(color: Colors.black, fontSize: 22, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ],
                      ),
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

  Widget _buildFieldTitle(String label) {
    return Text(label, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold));
  }

  InputDecoration _inputDecoration(String placeholder) {
    return InputDecoration(
      hintText: placeholder,
      hintStyle: const TextStyle(color: Colors.white70),
      filled: true,
      fillColor: Colors.white24,
      errorStyle: const TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
    );
  }
}