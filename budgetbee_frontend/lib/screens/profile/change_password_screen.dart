import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState
    extends State<ChangePasswordScreen> {
  // ============================================================
  // API
  // ============================================================

  static const String baseUrl =
      "http://192.168.1.7:5000";

  // ============================================================
  // FORM
  // ============================================================

  final _formKey = GlobalKey<FormState>();

  final currentPasswordController =
      TextEditingController();

  final newPasswordController =
      TextEditingController();

  final confirmPasswordController =
      TextEditingController();

  // ============================================================
  // STATE
  // ============================================================

  bool isLoading = false;

  bool obscureCurrentPassword = true;
  bool obscureNewPassword = true;
  bool obscureConfirmPassword = true;

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    currentPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();

    super.dispose();
  }

  // ============================================================
  // CHANGE PASSWORD
  // ============================================================

  Future<void> changePassword() async {
    if (isLoading) return;

    // Validate form
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Make sure new and confirm password match
    if (newPasswordController.text.trim() !=
        confirmPasswordController.text.trim()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "New password and confirm password do not match.",
          ),
        ),
      );

      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      // ----------------------------------------------------------
      // GET TOKEN
      // ----------------------------------------------------------

      final prefs =
          await SharedPreferences.getInstance();

      final token = prefs.getString("token");

      if (token == null || token.isEmpty) {
        throw Exception(
          "Login session expired. Please login again.",
        );
      }

      // ----------------------------------------------------------
      // API REQUEST
      // ----------------------------------------------------------

      final response = await http.put(
        Uri.parse(
          "$baseUrl/api/auth/change-password",
        ),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode({
          "currentPassword":
              currentPasswordController.text.trim(),

          "newPassword":
              newPasswordController.text.trim(),
        }),
      );

      debugPrint(
        "CHANGE PASSWORD STATUS: ${response.statusCode}",
      );

      debugPrint(
        "CHANGE PASSWORD RESPONSE: ${response.body}",
      );

      // ----------------------------------------------------------
      // RESPONSE
      // ----------------------------------------------------------

      if (response.body.isEmpty) {
        throw Exception(
          "Empty response from server.",
        );
      }

      final result =
          jsonDecode(response.body);

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          result["success"] == true) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result["message"] ??
                  "Password changed successfully.",
            ),
          ),
        );

        // Clear fields
        currentPasswordController.clear();
        newPasswordController.clear();
        confirmPasswordController.clear();

        // Go back to Security & Privacy
        Navigator.pop(context);
      } else {
        throw Exception(
          result["message"] ??
              "Failed to change password.",
        );
      }
    } catch (error) {
      debugPrint(
        "CHANGE PASSWORD ERROR: $error",
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Error: $error",
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // ============================================================
  // PASSWORD FIELD
  // ============================================================

  Widget buildPasswordField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required bool obscureText,
    required VoidCallback onToggle,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,

      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return "$label is required";
        }

        if (label != "Current Password" &&
            value.trim().length < 6) {
          return "Password must be at least 6 characters";
        }

        return null;
      },

      decoration: InputDecoration(
        labelText: label,
        hintText: hint,

        prefixIcon: const Icon(
          Icons.lock_outline,
          color: Color(0xFF146C43),
        ),

        suffixIcon: IconButton(
          onPressed: onToggle,

          icon: Icon(
            obscureText
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
            color: Colors.grey,
          ),
        ),

        filled: true,
        fillColor: Colors.white,

        border: OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(18),
          borderSide: const BorderSide(
            color: Color(0xFF146C43),
            width: 1.5,
          ),
        ),

        errorBorder: OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(18),
          borderSide: const BorderSide(
            color: Colors.red,
          ),
        ),

        focusedErrorBorder:
            OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(18),
          borderSide: const BorderSide(
            color: Colors.red,
          ),
        ),
      ),
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          const Color(0xFFFBECCF),

      appBar: AppBar(
        backgroundColor:
            const Color(0xFFFBECCF),

        elevation: 0,

        iconTheme:
            const IconThemeData(
          color: Color(0xFF146C43),
        ),

        title: const Text(
          "Change Password",
          style: TextStyle(
            color: Color(0xFF146C43),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding:
              const EdgeInsets.all(20),

          child: Form(
            key: _formKey,

            child: Column(
              children: [
                // ==================================================
                // HEADER
                // ==================================================

                Container(
                  width: double.infinity,

                  padding:
                      const EdgeInsets.all(24),

                  decoration:
                      BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        BorderRadius.circular(
                      24,
                    ),

                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 10,
                      ),
                    ],
                  ),

                  child: Column(
                    children: [
                      Container(
                        width: 80,
                        height: 80,

                        decoration:
                            BoxDecoration(
                          color:
                              const Color(
                            0xFF146C43,
                          ).withOpacity(.10),

                          shape:
                              BoxShape.circle,
                        ),

                        child: const Icon(
                          Icons.lock_reset,
                          size: 45,
                          color:
                              Color(0xFF146C43),
                        ),
                      ),

                      const SizedBox(
                        height: 16,
                      ),

                      const Text(
                        "Update Your Password",
                        textAlign:
                            TextAlign.center,

                        style: TextStyle(
                          fontSize: 24,
                          fontWeight:
                              FontWeight.bold,
                          color:
                              Color(0xFF146C43),
                        ),
                      ),

                      const SizedBox(
                        height: 8,
                      ),

                      const Text(
                        "Create a strong password to keep your BudgetBee account secure.",
                        textAlign:
                            TextAlign.center,

                        style: TextStyle(
                          color: Colors.grey,
                          height: 1.5,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(
                  height: 30,
                ),

                // ==================================================
                // CURRENT PASSWORD
                // ==================================================

                buildPasswordField(
                  controller:
                      currentPasswordController,
                  label:
                      "Current Password",
                  hint:
                      "Enter your current password",
                  obscureText:
                      obscureCurrentPassword,
                  onToggle: () {
                    setState(() {
                      obscureCurrentPassword =
                          !obscureCurrentPassword;
                    });
                  },
                ),

                const SizedBox(
                  height: 18,
                ),

                // ==================================================
                // NEW PASSWORD
                // ==================================================

                buildPasswordField(
                  controller:
                      newPasswordController,
                  label:
                      "New Password",
                  hint:
                      "Enter your new password",
                  obscureText:
                      obscureNewPassword,
                  onToggle: () {
                    setState(() {
                      obscureNewPassword =
                          !obscureNewPassword;
                    });
                  },
                ),

                const SizedBox(
                  height: 18,
                ),

                // ==================================================
                // CONFIRM PASSWORD
                // ==================================================

                TextFormField(
                  controller:
                      confirmPasswordController,

                  obscureText:
                      obscureConfirmPassword,

                  validator: (value) {
                    if (value == null ||
                        value.trim().isEmpty) {
                      return "Please confirm your password";
                    }

                    if (value.trim() !=
                        newPasswordController
                            .text
                            .trim()) {
                      return "Passwords do not match";
                    }

                    return null;
                  },

                  decoration:
                      InputDecoration(
                    labelText:
                        "Confirm New Password",
                    hintText:
                        "Re-enter your new password",

                    prefixIcon:
                        const Icon(
                      Icons
                          .lock_outline,
                      color:
                          Color(0xFF146C43),
                    ),

                    suffixIcon:
                        IconButton(
                      onPressed: () {
                        setState(() {
                          obscureConfirmPassword =
                              !obscureConfirmPassword;
                        });
                      },

                      icon: Icon(
                        obscureConfirmPassword
                            ? Icons
                                .visibility_off_outlined
                            : Icons
                                .visibility_outlined,
                        color:
                            Colors.grey,
                      ),
                    ),

                    filled: true,
                    fillColor:
                        Colors.white,

                    border:
                        OutlineInputBorder(
                      borderRadius:
                          BorderRadius
                              .circular(
                        18,
                      ),
                      borderSide:
                          BorderSide.none,
                    ),

                    enabledBorder:
                        OutlineInputBorder(
                      borderRadius:
                          BorderRadius
                              .circular(
                        18,
                      ),
                      borderSide:
                          BorderSide.none,
                    ),

                    focusedBorder:
                        OutlineInputBorder(
                      borderRadius:
                          BorderRadius
                              .circular(
                        18,
                      ),
                      borderSide:
                          const BorderSide(
                        color:
                            Color(
                          0xFF146C43,
                        ),
                        width: 1.5,
                      ),
                    ),
                  ),
                ),

                const SizedBox(
                  height: 15,
                ),

                // ==================================================
                // PASSWORD REQUIREMENT
                // ==================================================

                Container(
                  width: double.infinity,

                  padding:
                      const EdgeInsets.all(
                    16,
                  ),

                  decoration:
                      BoxDecoration(
                    color:
                        Colors.white
                            .withOpacity(.7),

                    borderRadius:
                        BorderRadius.circular(
                      16,
                    ),
                  ),

                  child: const Row(
                    crossAxisAlignment:
                        CrossAxisAlignment
                            .start,

                    children: [
                      Icon(
                        Icons.info_outline,
                        size: 20,
                        color:
                            Color(0xFFD4AF37),
                      ),

                      SizedBox(
                        width: 10,
                      ),

                      Expanded(
                        child: Text(
                          "Your new password must contain at least 6 characters.",
                          style:
                              TextStyle(
                            color:
                                Colors.grey,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(
                  height: 30,
                ),

                // ==================================================
                // CHANGE PASSWORD BUTTON
                // ==================================================

                SizedBox(
                  width: double.infinity,
                  height: 58,

                  child:
                      ElevatedButton(
                    onPressed:
                        isLoading
                            ? null
                            : changePassword,

                    style:
                        ElevatedButton
                            .styleFrom(
                      backgroundColor:
                          const Color(
                        0xFF146C43,
                      ),

                      foregroundColor:
                          Colors.white,

                      disabledBackgroundColor:
                          const Color(
                        0xFF146C43,
                      ).withOpacity(.6),

                      elevation: 4,

                      shape:
                          RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius
                                .circular(
                          18,
                        ),
                      ),
                    ),

                    child: isLoading
                        ? const SizedBox(
                            width: 24,
                            height: 24,

                            child:
                                CircularProgressIndicator(
                              color:
                                  Colors.white,
                              strokeWidth:
                                  2.5,
                            ),
                          )
                        : const Row(
                            mainAxisAlignment:
                                MainAxisAlignment
                                    .center,

                            children: [
                              Text(
                                "Change Password",
                                style:
                                    TextStyle(
                                  fontSize:
                                      17,
                                  fontWeight:
                                      FontWeight
                                          .bold,
                                ),
                              ),

                              SizedBox(
                                width: 8,
                              ),

                              Icon(
                                Icons
                                    .check_circle_outline,
                                size: 22,
                              ),
                            ],
                          ),
                  ),
                ),

                const SizedBox(
                  height: 30,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}