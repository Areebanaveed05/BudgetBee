class OnboardingData {
  final String image;
  final String title;
  final String subtitle;

  OnboardingData({
    required this.image,
    required this.title,
    required this.subtitle,
  });
}

// Flutter Concept
/*Ye class kya hai? Ye sirf data hold karti hai. Instead of writing Image, Title, Subtitle 3 baar hum object bana denge.*/

final List<OnboardingData> onboardingPages = [

  OnboardingData(
    image: "assets/images/onboarding1.png",
    title: "Take Control\nof Your Money",
    subtitle:
        "Track your income, expenses and savings all in one place.",
  ),

  OnboardingData(
    image: "assets/images/onboarding2.png",
    title: "Track Every\nExpense",
    subtitle:
        "Organize spending into categories and understand where your money goes.",
  ),

  OnboardingData(
    image: "assets/images/onboarding3.png",
    title: "Save More,\nStress Less",
    subtitle:
        "Set savings goals and watch your money grow with beautiful insights.",
  ),

];