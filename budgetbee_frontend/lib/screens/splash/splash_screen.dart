import 'dart:async';

import 'package:flutter/material.dart';
import '../onboarding/onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {

  @override
  void initState() {
    super.initState();

    Timer(const Duration(seconds: 3), () {

      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 700),

          pageBuilder: (_, animation, __) =>
              const OnboardingScreen(),

          transitionsBuilder:
              (_, animation, __, child) {

            return FadeTransition(
              opacity: animation,
              child: child,
            );

          },
        ),
      );

    });
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: const Color(0xFFFBECCF),

      body: SafeArea(

        child: Center(

          child: Column(

            mainAxisAlignment: MainAxisAlignment.center,

            children: [

              // Logo
              Image.asset(
                "assets/images/bee_logo.png",
                height: 205,
              ),

              // 👇 Pehle 20 tha
              const SizedBox(height: 6),

              const Text(
                "BudgetBee",
                style: TextStyle(
                  fontSize: 42,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF146C43),
                  letterSpacing: -0.3,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                "Budget Better. Live Better.",
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF8A8A8A),
                  letterSpacing: 0.3,
                ),
              ),

              const SizedBox(height: 32),

              Container(
                width: 90,
                height: 4,

                decoration: BoxDecoration(
                  color: const Color(0xFFD4AF37),
                  borderRadius: BorderRadius.circular(20),
                ),
              ),

            ],
          ),
        ),
      ),
    );
  }
}