import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../widgets/custom_text.dart';
import '../../widgets/custom_textfield.dart';
import '../../widgets/google_button.dart';
import '../../widgets/primary_button.dart';

import '../../core/utils/validators.dart';

import '../../services/api_service.dart';

import '../signup/signup_screen.dart';
import '../dashboard/dashboard_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final ApiService apiService = ApiService();

  bool obscurePassword = true;
  bool isLoading = false;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (isLoading) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final result = await apiService.login(
        emailController.text.trim(),
        passwordController.text.trim(),
      );

      debugPrint("LOGIN RESPONSE: $result");

      if (!mounted) return;

      if (result["success"] == true) {
        final data = result["data"];

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Data received: ${data.toString()}"),
            duration: const Duration(seconds: 10),
          ),
        );

        final token = data?["token"];

        if (token != null) {
          final prefs = await SharedPreferences.getInstance();

          await prefs.setString("token", token.toString());

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const DashboardScreen()),
          );
        }
      } else {
        final message = result["message"] ?? "Login failed";

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message.toString())));
      }
    } catch (error) {
      debugPrint("LOGIN ERROR: $error");

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $error")));
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBECCF),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),

          child: Form(
            key: _formKey,

            child: Column(
              children: [
                const SizedBox(height: 25),

                Image.asset("assets/images/login_bee.png", height: 250),

                const SizedBox(height: 5),

                const CustomText(
                  text: "Welcome Back!",
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF146C43),
                ),

                const SizedBox(height: 8),

                const CustomText(
                  text: "Manage your finances with confidence.",
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF7B7B7B),
                ),

                const SizedBox(height: 35),

                CustomTextField(
                  controller: emailController,
                  hintText: "Email Address",
                  prefixIcon: Icons.email_outlined,
                  validator: Validators.validateEmail,
                ),

                const SizedBox(height: 18),

                CustomTextField(
                  controller: passwordController,
                  hintText: "Password",
                  prefixIcon: Icons.lock_outline,
                  obscureText: obscurePassword,
                  validator: Validators.validatePassword,

                  suffixIcon: IconButton(
                    icon: Icon(
                      obscurePassword ? Icons.visibility_off : Icons.visibility,
                      color: Colors.grey,
                    ),

                    onPressed: () {
                      setState(() {
                        obscurePassword = !obscurePassword;
                      });
                    },
                  ),
                ),

                const SizedBox(height: 12),

                Align(
                  alignment: Alignment.centerRight,

                  child: TextButton(
                    onPressed: () {},

                    child: const Text(
                      "Forgot Password?",

                      style: TextStyle(
                        color: Color(0xFF146C43),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                PrimaryButton(
                  text: isLoading ? "Logging in..." : "Log In",

                  onPressed: _login,
                ),

                const SizedBox(height: 25),

                Row(
                  children: const [
                    Expanded(child: Divider()),

                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10),

                      child: Text("OR"),
                    ),

                    Expanded(child: Divider()),
                  ],
                ),

                const SizedBox(height: 25),

                GoogleButton(onPressed: () {}),

                const SizedBox(height: 35),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,

                  children: [
                    const Text("Don't have an account?"),

                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,

                          MaterialPageRoute(
                            builder: (context) => const SignupScreen(),
                          ),
                        );
                      },

                      child: const Text(
                        "Sign Up",

                        style: TextStyle(
                          color: Color(0xFF146C43),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
