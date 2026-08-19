import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'widgets/profile_header.dart';
import 'widgets/profile_stats.dart';
import 'widgets/profile_option_tile.dart';

import 'security_privacy/security_privacy_screen.dart';
import 'help_support_screen.dart';
import 'rate_budgetbee_screen.dart';


class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // ============================================================
  // API
  // ============================================================

  static const String baseUrl = "http://192.168.1.5:5000";

  // ============================================================
  // STATE
  // ============================================================

  bool isLoading = true;
  bool isUpdating = false;

  String? errorMessage;

  String userName = "User";
  String userEmail = "";

  int transactionCount = 0;
  int totalSavings = 0;
  int goalCount = 0;

  // ============================================================
  // INIT
  // ============================================================

  @override
  void initState() {
    super.initState();
    fetchProfile();
  }

  // ============================================================
  // GET TOKEN
  // ============================================================

  Future<String> _getToken() async {
    final prefs = await SharedPreferences.getInstance();

    final token = prefs.getString("token");

    if (token == null || token.isEmpty) {
      throw Exception("Login session expired. Please login again.");
    }

    return token;
  }

  // ============================================================
  // FETCH PROFILE
  // ============================================================

  Future<void> fetchProfile() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;

      // Reset values before fetching again
      transactionCount = 0;
      totalSavings = 0;
      goalCount = 0;
    });

    try {
      final token = await _getToken();

      // ========================================================
      // FETCH USER PROFILE
      // ========================================================

      final profileResponse = await http.get(
        Uri.parse("$baseUrl/api/auth/profile"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      debugPrint("PROFILE STATUS: ${profileResponse.statusCode}");

      debugPrint("PROFILE RESPONSE: ${profileResponse.body}");

      if (profileResponse.body.isEmpty) {
        throw Exception("Empty response from server.");
      }

      final profileResult = jsonDecode(profileResponse.body);

      if (profileResponse.statusCode >= 200 &&
          profileResponse.statusCode < 300 &&
          profileResult["success"] == true) {
        final data = profileResult["data"];

        if (data is Map<String, dynamic>) {
          userName = data["name"]?.toString() ?? "User";
          userEmail = data["email"]?.toString() ?? "";
        }
      } else {
        throw Exception(
          profileResult["message"]?.toString() ?? "Failed to fetch profile.",
        );
      }

      // ========================================================
      // FETCH EXPENSES
      // ========================================================

      final expenseResponse = await http.get(
        Uri.parse("$baseUrl/api/expenses"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      debugPrint("EXPENSE STATUS: ${expenseResponse.statusCode}");

      if (expenseResponse.body.isNotEmpty) {
        final expenseResult = jsonDecode(expenseResponse.body);

        if (expenseResponse.statusCode >= 200 &&
            expenseResponse.statusCode < 300 &&
            expenseResult["success"] == true) {
          final data = expenseResult["data"];

          if (data is List) {
            transactionCount += data.length;
          }
        }
      }

      // ========================================================
      // FETCH INCOME
      // ========================================================

      final incomeResponse = await http.get(
        Uri.parse("$baseUrl/api/income"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      debugPrint("INCOME STATUS: ${incomeResponse.statusCode}");

      if (incomeResponse.body.isNotEmpty) {
        final incomeResult = jsonDecode(incomeResponse.body);

        if (incomeResponse.statusCode >= 200 &&
            incomeResponse.statusCode < 300 &&
            incomeResult["success"] == true) {
          final data = incomeResult["data"];

          if (data is List) {
            transactionCount += data.length;

            for (final item in data) {
              if (item is Map<String, dynamic>) {
                final amount = item["amount"];

                if (amount is num) {
                  totalSavings += amount.toInt();
                }
              }
            }
          }
        }
      }

      // ========================================================
      // FETCH GOALS
      // ========================================================

      final goalsResponse = await http.get(
        Uri.parse("$baseUrl/api/goals"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      debugPrint("GOALS STATUS: ${goalsResponse.statusCode}");

      if (goalsResponse.body.isNotEmpty) {
        final goalsResult = jsonDecode(goalsResponse.body);

        if (goalsResponse.statusCode >= 200 &&
            goalsResponse.statusCode < 300 &&
            goalsResult["success"] == true) {
          final data = goalsResult["data"];

          if (data is List) {
            goalCount = data.length;
          }
        }
      }

      // ========================================================
      // SUCCESS
      // ========================================================

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });
    } catch (error) {
      debugPrint("PROFILE ERROR: $error");

      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = error.toString().replaceFirst("Exception: ", "");
      });
    }
  }

  // ============================================================
  // UPDATE PROFILE
  // ============================================================

  Future<void> updateProfile({
    required String name,
    required String email,
  }) async {
    if (isUpdating) return;

    setState(() {
      isUpdating = true;
    });

    try {
      final token = await _getToken();

      final response = await http.put(
        Uri.parse("$baseUrl/api/auth/profile"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode({"name": name.trim(), "email": email.trim()}),
      );

      debugPrint("UPDATE PROFILE STATUS: ${response.statusCode}");

      debugPrint("UPDATE PROFILE RESPONSE: ${response.body}");

      if (response.body.isEmpty) {
        throw Exception("Empty response from server.");
      }

      final result = jsonDecode(response.body);

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          result["success"] == true) {
        if (!mounted) return;

        setState(() {
          userName = name.trim();
          userEmail = email.trim();
        });

        Navigator.pop(context);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result["message"]?.toString() ?? "Profile updated successfully.",
            ),
          ),
        );
      } else {
        throw Exception(
          result["message"]?.toString() ?? "Failed to update profile.",
        );
      }
    } catch (error) {
      debugPrint("UPDATE PROFILE ERROR: $error");

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $error")));
    } finally {
      if (mounted) {
        setState(() {
          isUpdating = false;
        });
      }
    }
  }

  // ============================================================
  // EDIT PROFILE DIALOG
  // ============================================================

  void showEditProfileDialog() {
    final nameController = TextEditingController(text: userName);

    final emailController = TextEditingController(text: userEmail);

    showDialog(
      context: context,
      barrierDismissible: !isUpdating,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFFFBECCF),

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),

              title: const Text(
                "Edit Profile",
                style: TextStyle(
                  color: Color(0xFF146C43),
                  fontWeight: FontWeight.bold,
                ),
              ),

              content: SingleChildScrollView(
                child: Column(
                  children: [
                    // ==================================================
                    // NAME
                    // ==================================================
                    TextField(
                      controller: nameController,

                      decoration: InputDecoration(
                        labelText: "Name",

                        prefixIcon: const Icon(
                          Icons.person_outline,
                          color: Color(0xFF146C43),
                        ),

                        filled: true,
                        fillColor: Colors.white,

                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // ==================================================
                    // EMAIL
                    // ==================================================
                    TextField(
                      controller: emailController,

                      keyboardType: TextInputType.emailAddress,

                      decoration: InputDecoration(
                        labelText: "Email",

                        prefixIcon: const Icon(
                          Icons.email_outlined,
                          color: Color(0xFF146C43),
                        ),

                        filled: true,
                        fillColor: Colors.white,

                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              actions: [
                // ====================================================
                // CANCEL
                // ====================================================
                TextButton(
                  onPressed: isUpdating
                      ? null
                      : () {
                          Navigator.pop(dialogContext);
                        },
                  child: const Text("Cancel"),
                ),

                // ====================================================
                // SAVE
                // ====================================================
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF146C43),

                    foregroundColor: Colors.white,

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),

                  onPressed: isUpdating
                      ? null
                      : () async {
                          final name = nameController.text.trim();

                          final email = emailController.text.trim();

                          if (name.isEmpty || email.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Please fill all fields."),
                              ),
                            );

                            return;
                          }

                          if (!email.contains("@")) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Please enter a valid email."),
                              ),
                            );

                            return;
                          }

                          setDialogState(() {});

                          await updateProfile(name: name, email: email);
                        },

                  child: isUpdating
                      ? const SizedBox(
                          width: 20,
                          height: 20,

                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text("Save Changes"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ============================================================
  // FORMAT AMOUNT
  // ============================================================

  String formatAmount(int amount) {
    if (amount >= 1000000) {
      return "${(amount / 1000000).toStringAsFixed(1)}M";
    }

    if (amount >= 1000) {
      return "${(amount / 1000).toStringAsFixed(1)}K";
    }

    return amount.toString();
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBECCF),

      body: SafeArea(
        child: RefreshIndicator(
          color: const Color(0xFF146C43),

          onRefresh: fetchProfile,

          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),

            padding: const EdgeInsets.all(20),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                // ==================================================
                // LOADING
                // ==================================================
                if (isLoading)
                  const SizedBox(
                    height: 500,

                    child: Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF146C43),
                      ),
                    ),
                  ),

                // ==================================================
                // ERROR
                // ==================================================
                if (!isLoading && errorMessage != null)
                  Container(
                    width: double.infinity,

                    padding: const EdgeInsets.all(20),

                    decoration: BoxDecoration(
                      color: Colors.red.shade50,

                      borderRadius: BorderRadius.circular(20),
                    ),

                    child: Column(
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Colors.red,
                          size: 40,
                        ),

                        const SizedBox(height: 10),

                        const Text(
                          "Unable to load profile",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),

                        const SizedBox(height: 8),

                        Text(errorMessage!, textAlign: TextAlign.center),

                        const SizedBox(height: 15),

                        ElevatedButton(
                          onPressed: fetchProfile,

                          child: const Text("Retry"),
                        ),
                      ],
                    ),
                  ),

                // ==================================================
                // PROFILE CONTENT
                // ==================================================
                if (!isLoading && errorMessage == null)
                  Column(
                    children: [
                      // ==================================================
                      // PROFILE HEADER
                      // ==================================================
                      ProfileHeader(
                        name: userName,
                        email: userEmail,
                        onEdit: showEditProfileDialog,
                      ),

                      const SizedBox(height: 24),

                      // ==================================================
                      // OVERVIEW
                      // ==================================================
                      const Align(
                        alignment: Alignment.centerLeft,

                        child: Text(
                          "Overview",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      const SizedBox(height: 18),

                      Row(
                        children: [
                          Expanded(
                            child: ProfileStats(
                              title: "Transactions",
                              value: transactionCount.toString(),
                              icon: Icons.receipt_long,
                              color: Colors.blue,
                            ),
                          ),

                          const SizedBox(width: 10),

                          Expanded(
                            child: ProfileStats(
                              title: "Income",
                              value: "Rs.${formatAmount(totalSavings)}",
                              icon: Icons.savings,
                              color: Colors.green,
                            ),
                          ),

                          const SizedBox(width: 10),

                          Expanded(
                            child: ProfileStats(
                              title: "Goals",
                              value: goalCount.toString(),
                              icon: Icons.flag,
                              color: const Color(0xFFD4AF37),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 28),

                      // ==================================================
                      // ACCOUNT
                      // ==================================================
                      const Align(
                        alignment: Alignment.centerLeft,

                        child: Text(
                          "Account",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // ==================================================
                      // PERSONAL INFORMATION
                      // ==================================================
                      ProfileOptionTile(
                        icon: Icons.person_outline,

                        title: "Personal Information",

                        onTap: showEditProfileDialog,
                      ),                      

                      // ==================================================
                      // SECURITY & PRIVACY
                      // ==================================================
                      ProfileOptionTile(
                        icon: Icons.security,

                        title: "Security & Privacy",

                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SecurityPrivacyScreen(),
                            ),
                          );
                        },
                      ),

                      // ==================================================
                      // HELP & SUPPORT
                      // ==================================================
                      ProfileOptionTile(
                        icon: Icons.help_outline,
                        title: "Help & Support",
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const HelpSupportScreen(),
                            ),
                          );
                        },
                      ),

                      // ==================================================
                      // RATE BUDGETBEE
                      // ==================================================
                      ProfileOptionTile(
                        icon: Icons.star_outline,
                        title: "Rate BudgetBee",
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const RateBudgetBeeScreen(),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 26),

                      // ==================================================
                      // FINANCIAL PERSONALITY
                      // ==================================================
                      Container(
                        width: double.infinity,

                        padding: const EdgeInsets.all(22),

                        decoration: BoxDecoration(
                          color: Colors.white,

                          borderRadius: BorderRadius.circular(24),

                          boxShadow: const [
                            BoxShadow(blurRadius: 10, color: Colors.black12),
                          ],
                        ),

                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,

                          children: [
                            const Row(
                              children: [
                                Text("🐝", style: TextStyle(fontSize: 28)),

                                SizedBox(width: 10),

                                Text(
                                  "Financial Personality",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 20,
                                    color: Color(0xFF146C43),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 15),

                            Text(
                              _financialPersonality(),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 8),

                            Text(
                              _financialPersonalityMessage(),
                              style: const TextStyle(
                                color: Colors.grey,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 30),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // FINANCIAL PERSONALITY
  // ============================================================

  String _financialPersonality() {
    if (totalSavings >= 100000) {
      return "Smart Saver";
    }

    if (totalSavings >= 50000) {
      return "Growing Saver";
    }

    if (totalSavings > 0) {
      return "Getting Started";
    }

    return "Financial Explorer";
  }

  String _financialPersonalityMessage() {
    if (totalSavings >= 100000) {
      return "You are building strong financial habits. Keep saving consistently and stay focused on your goals.";
    }

    if (totalSavings >= 50000) {
      return "You're making good progress. Keep tracking your money and gradually increase your savings.";
    }

    if (totalSavings > 0) {
      return "You've started building your financial journey. Small, consistent steps can make a big difference.";
    }

    return "Start tracking your income and expenses to discover your spending habits and build better financial decisions.";
  }
}
