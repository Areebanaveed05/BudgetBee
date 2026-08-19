import 'package:flutter/material.dart';

class GoalProgress extends StatelessWidget {
  final double progress;

  const GoalProgress({
    super.key,
    required this.progress,
  });

  // ============================================================
  // SAFE PROGRESS
  // ============================================================

  double get safeProgress {
    if (progress < 0) {
      return 0.0;
    }

    if (progress > 1) {
      return 1.0;
    }

    return progress;
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),

      child: LinearProgressIndicator(
        value: safeProgress,

        minHeight: 10,

        backgroundColor: Colors.grey.shade300,

        valueColor: const AlwaysStoppedAnimation<Color>(
          Color(0xFFD4AF37),
        ),
      ),
    );
  }
}