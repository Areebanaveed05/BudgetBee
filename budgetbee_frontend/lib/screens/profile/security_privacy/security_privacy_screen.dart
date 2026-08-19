import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../change_password_screen.dart';
import '../../login/login_screen.dart';

class SecurityPrivacyScreen extends StatefulWidget {
  const SecurityPrivacyScreen({super.key});

  @override
  State<SecurityPrivacyScreen> createState() => _SecurityPrivacyScreenState();
}

class _SecurityPrivacyScreenState extends State<SecurityPrivacyScreen> {
  // ============================================================
  // LOGOUT
  // ============================================================

  Future<void> logout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFFFBECCF),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: const Text(
            "Logout?",
            style: TextStyle(
              color: Color(0xFF146C43),
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            "Are you sure you want to logout from BudgetBee?",
            style: TextStyle(height: 1.4),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text(
                "Logout",
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (shouldLogout != true) {
      return;
    }

    try {
      // ----------------------------------------------------------
      // REMOVE LOGIN TOKEN
      // ----------------------------------------------------------

      final prefs = await SharedPreferences.getInstance();

      await prefs.remove("token");

      // ----------------------------------------------------------
      // GO TO LOGIN SCREEN
      // CLEAR ENTIRE PREVIOUS NAVIGATION STACK
      // ----------------------------------------------------------

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Logout failed: $error")));
    }
  }

  // ============================================================
  // PRIVACY INFORMATION
  // ============================================================

  void showPrivacyInformation() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFFFBECCF),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Row(
            children: [
              Icon(Icons.shield_outlined, color: Color(0xFF146C43)),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  "Your Privacy",
                  style: TextStyle(
                    color: Color(0xFF146C43),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          content: const Text(
            "Your BudgetBee financial records are associated with your account. Requests to protected account data require your authenticated login session. Your password is stored securely using password hashing rather than plain text.",
            style: TextStyle(height: 1.5, color: Colors.black87),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text(
                "Close",
                style: TextStyle(
                  color: Color(0xFF146C43),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // ============================================================
  // SECURITY INFORMATION
  // ============================================================

  void showSecurityInformation() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFFFBECCF),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Row(
            children: [
              Icon(Icons.lock_outline, color: Color(0xFF146C43)),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  "Account Security",
                  style: TextStyle(
                    color: Color(0xFF146C43),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          content: const Text(
            "BudgetBee uses authenticated API requests to protect account-specific data. Passwords are securely hashed before being stored, and protected requests use your login session token.",
            style: TextStyle(height: 1.5, color: Colors.black87),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text(
                "Close",
                style: TextStyle(
                  color: Color(0xFF146C43),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // ============================================================
  // YOUR DATA
  // ============================================================

  void showDataInformation() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFFFBECCF),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Row(
            children: [
              Icon(Icons.storage_outlined, color: Color(0xFF146C43)),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  "Your Data",
                  style: TextStyle(
                    color: Color(0xFF146C43),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          content: const Text(
            "Your income, expenses and savings goals are linked to your BudgetBee account. Only authenticated requests can access account-specific records.",
            style: TextStyle(height: 1.5, color: Colors.black87),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text(
                "Close",
                style: TextStyle(
                  color: Color(0xFF146C43),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBECCF),

      appBar: AppBar(
        backgroundColor: const Color(0xFFFBECCF),
        elevation: 0,

        iconTheme: const IconThemeData(color: Color(0xFF146C43)),

        title: const Text(
          "Security & Privacy",
          style: TextStyle(
            color: Color(0xFF146C43),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              // ==================================================
              // HEADER
              // ==================================================
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),

                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),

                  boxShadow: const [
                    BoxShadow(color: Colors.black12, blurRadius: 10),
                  ],
                ),

                child: Column(
                  children: [
                    Container(
                      width: 80,
                      height: 80,

                      decoration: BoxDecoration(
                        color: const Color(0xFF146C43).withOpacity(.10),
                        shape: BoxShape.circle,
                      ),

                      child: const Icon(
                        Icons.shield_outlined,
                        size: 45,
                        color: Color(0xFF146C43),
                      ),
                    ),

                    const SizedBox(height: 16),

                    const Text(
                      "Keep Your Account Safe",
                      textAlign: TextAlign.center,

                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF146C43),
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      "Manage your password and understand how BudgetBee protects your account.",
                      textAlign: TextAlign.center,

                      style: TextStyle(
                        color: Colors.grey,
                        height: 1.5,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // ==================================================
              // SECURITY
              // ==================================================
              const Text(
                "Security",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 15),

              _buildOptionTile(
                icon: Icons.lock_outline,
                title: "Change Password",
                subtitle: "Update your account password",
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ChangePasswordScreen(),
                    ),
                  );
                },
              ),

              _buildOptionTile(
                icon: Icons.verified_user_outlined,
                title: "Account Security",
                subtitle: "Learn how BudgetBee protects your account",
                onTap: showSecurityInformation,
              ),

              const SizedBox(height: 30),

              // ==================================================
              // PRIVACY
              // ==================================================
              const Text(
                "Privacy",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 15),

              _buildOptionTile(
                icon: Icons.shield_outlined,
                title: "Privacy Information",
                subtitle: "Learn how your account information is protected",
                onTap: showPrivacyInformation,
              ),

              _buildOptionTile(
                icon: Icons.storage_outlined,
                title: "Your Data",
                subtitle:
                    "Understand how your financial records are associated with your account",
                onTap: showDataInformation,
              ),

              const SizedBox(height: 30),

              // ==================================================
              // SESSION
              // ==================================================
              const Text(
                "Session",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 15),

              _buildOptionTile(
                icon: Icons.logout,
                title: "Log Out",
                subtitle: "Sign out from this device",
                iconColor: Colors.red,
                titleColor: Colors.red,
                onTap: logout,
              ),

              const SizedBox(height: 30),

              // ==================================================
              // FOOTER
              // ==================================================
              Center(
                child: Column(
                  children: [
                    const Text("🐝", style: TextStyle(fontSize: 34)),

                    const SizedBox(height: 6),

                    const Text(
                      "BudgetBee",
                      style: TextStyle(
                        color: Color(0xFF146C43),
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      "Your money. Your goals. Your privacy.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // OPTION TILE
  // ============================================================

  Widget _buildOptionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color iconColor = const Color(0xFF146C43),
    Color titleColor = Colors.black87,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),

        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6)],
      ),

      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),

        leading: Container(
          width: 45,
          height: 45,

          decoration: BoxDecoration(
            color: iconColor.withOpacity(.10),
            borderRadius: BorderRadius.circular(14),
          ),

          child: Icon(icon, color: iconColor),
        ),

        title: Text(
          title,
          style: TextStyle(fontWeight: FontWeight.w600, color: titleColor),
        ),

        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),

          child: Text(
            subtitle,
            style: const TextStyle(color: Colors.grey, fontSize: 13),
          ),
        ),

        trailing: Icon(Icons.chevron_right, color: Colors.grey.shade500),

        onTap: onTap,
      ),
    );
  }
}
