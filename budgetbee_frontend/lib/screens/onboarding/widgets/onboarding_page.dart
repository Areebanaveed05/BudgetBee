import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../onboarding_data.dart';

class OnboardingPage extends StatelessWidget {
  final OnboardingData page;

  const OnboardingPage({
    super.key,
    required this.page,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),

      child: Column(
        children: [

          // Skip Space
          const SizedBox(height: 60),

          // Bee Illustration
          Expanded(
            flex: 5,
            child: Center(
              child: Image.asset(
                page.image,
                fit: BoxFit.contain,
              ),
            ),
          ),

          // Heading
          Text(
            page.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.w700,
              color: AppColors.title,
              height: 1.2,
            ),
          ),

          const SizedBox(height: 18),

          // Subtitle
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              page.subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                color: AppColors.subtitle,
                height: 1.6,
              ),
            ),
          ),

          const Spacer(),

        ],
      ),
    );
  }
}

// final OnboardingData page; Ye variable screen ka sara data rakhega.
/* For example: page.image -> returns: assets/images/onboarding1.png
page.title -> returns: Take Control of Your Money
page.subtitle -> returns: Track your income...
Matlab ek hi widget teeno screens ke liye kaam karega.*/