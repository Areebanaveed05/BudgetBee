import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import 'onboarding_data.dart';
import 'widgets/onboarding_page.dart';
import 'widgets/page_indicator.dart';
import 'widgets/next_button.dart';

import '../login/login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {

  final PageController _controller = PageController();

  int currentPage = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void nextPage() {

    if (currentPage < onboardingPages.length - 1) {

      _controller.nextPage(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );

    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const LoginScreen(),
        ),
      );
      

    }

  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: AppColors.background,

      body: SafeArea(

        child: Column(

          children: [

            //---------------------------------------
            // Skip Button
            //---------------------------------------

            Padding(

              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 10,
              ),

              child: Row(

                mainAxisAlignment: MainAxisAlignment.end,

                children: [

                  TextButton(

                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LoginScreen(),
                        ),
                      );
                    },

                    child: const Text(

                      "Skip",

                      style: TextStyle(

                        color: AppColors.subtitle,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,

                      ),
                    ),
                  ),
                ],
              ),
            ),

            //---------------------------------------
            // Pages
            //---------------------------------------

            Expanded(

              child: PageView.builder(

                controller: _controller,

                itemCount: onboardingPages.length,

                onPageChanged: (index) {

                  setState(() {

                    currentPage = index;

                  });

                },

                itemBuilder: (context, index) {

                  return OnboardingPage(

                    page: onboardingPages[index],

                  );

                },

              ),

            ),

            //---------------------------------------
            // Bottom Area
            //---------------------------------------

            Padding(

              padding: const EdgeInsets.only(
                left: 28,
                right: 28,
                bottom: 30,
              ),

              child: Column(

                children: [

                  PageIndicator(
                    currentIndex: currentPage,
                  ),

                  const SizedBox(height: 30),

                  NextButton(

                    text: currentPage == 2
                        ? "Get Started"
                        : "Next",

                    onPressed: nextPage,

                  ),

                ],

              ),

            ),

          ],

        ),

      ),

    );

  }

}

/*_controller.dispose();-> Jab screen close ho jaye memory free kar do. */