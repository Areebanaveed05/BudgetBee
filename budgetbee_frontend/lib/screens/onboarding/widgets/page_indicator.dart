import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class PageIndicator extends StatelessWidget {
  final int currentIndex;

  const PageIndicator({
    super.key,
    required this.currentIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        3,
        (index) => AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 5),

          height: 10,

          width: currentIndex == index ? 28 : 10,

          decoration: BoxDecoration(
            color: currentIndex == index
                ? AppColors.gold
                : AppColors.inactiveDot,

            borderRadius: BorderRadius.circular(30),
          ),
        ),
      ),
    );
  }
}