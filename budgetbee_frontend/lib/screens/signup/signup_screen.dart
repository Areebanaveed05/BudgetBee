import 'package:flutter/material.dart';

import '../../widgets/custom_text.dart';
import '../../widgets/custom_textfield.dart';
import '../../widgets/google_button.dart';
import '../../widgets/primary_button.dart';

import '../../core/utils/validators.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool obscurePassword = true;
  bool obscureConfirmPassword = true;
  bool agreeTerms = false;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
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

                const SizedBox(height: 15),

                Image.asset(
                  "assets/images/login_bee.png",
                  height: 150,
                ),

                const SizedBox(height: 18),

                const CustomText(
                  text: "Create Account",
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF146C43),
                  letterSpacing: -0.5,
                ),

                const SizedBox(height: 8),

                const CustomText(
                  text:
                      "Start your financial journey today.",
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF7B7B7B),
                  height: 1.5,
                ),

                const SizedBox(height: 30),

                CustomTextField(
                  controller: nameController,
                  hintText: "Full Name",
                  prefixIcon: Icons.person_outline,
                  validator: Validators.validateName,
                ),

                const SizedBox(height: 18),

                CustomTextField(
                  controller: emailController,
                  hintText: "Email Address",
                  prefixIcon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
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
                      obscurePassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                      color: Colors.grey,
                    ),

                    onPressed: () {
                      setState(() {
                        obscurePassword = !obscurePassword;
                      });
                    },
                  ),
                ),

                const SizedBox(height: 18),

                CustomTextField(
                  controller: confirmPasswordController,
                  hintText: "Confirm Password",
                  prefixIcon: Icons.lock_outline,
                  obscureText: obscureConfirmPassword,

                  validator: (value) {
                    return Validators.validateConfirmPassword(
                      value,
                      passwordController.text,
                    );
                  },

                  suffixIcon: IconButton(
                    icon: Icon(
                      obscureConfirmPassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                      color: Colors.grey,
                    ),

                    onPressed: () {
                      setState(() {
                        obscureConfirmPassword =
                            !obscureConfirmPassword;
                      });
                    },
                  ),
                ),

                const SizedBox(height: 10),

                CheckboxListTile(
                  value: agreeTerms,

                  activeColor: const Color(0xFF146C43),

                  contentPadding: EdgeInsets.zero,

                  controlAffinity:
                      ListTileControlAffinity.leading,

                  title: const Text(
                    "I agree to the Terms & Conditions",
                    style: TextStyle(
                      fontSize: 14,
                    ),
                  ),

                  onChanged: (value) {
                    setState(() {
                      agreeTerms = value!;
                    });
                  },
                ),

                const SizedBox(height: 10),

                PrimaryButton(
                  text: "Create Account",

                  onPressed: () {
                    if (_formKey.currentState!.validate()) {

                      if (!agreeTerms) {

                        ScaffoldMessenger.of(context)
                            .showSnackBar(
                          const SnackBar(
                            content: Text(
                              "Please accept the Terms & Conditions.",
                            ),
                          ),
                        );

                        return;
                      }

                      // Firebase Signup Logic
                    }
                  },
                ),

                const SizedBox(height: 25),

                const Row(
                  children: [
                    Expanded(child: Divider()),
                    Padding(
                      padding:
                          EdgeInsets.symmetric(horizontal: 10),
                      child: Text("OR"),
                    ),
                    Expanded(child: Divider()),
                  ],
                ),

                const SizedBox(height: 25),

                GoogleButton(
                  onPressed: () {},
                ),

                const SizedBox(height: 30),

                Row(
                  mainAxisAlignment:
                      MainAxisAlignment.center,

                  children: [

                    const Text(
                      "Already have an account?",
                    ),

                    TextButton(
                      onPressed: () {

                        Navigator.pop(context);

                      },

                      child: const Text(
                        "Log In",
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