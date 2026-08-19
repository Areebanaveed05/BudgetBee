import 'package:flutter/material.dart';

import 'goal_progress.dart';

class GoalCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final int savedAmount;
  final int targetAmount;
  final String deadline;
  final double progress;
  final VoidCallback onTap;

  const GoalCard({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.savedAmount,
    required this.targetAmount,
    required this.deadline,
    required this.progress,
    required this.onTap,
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

  // ============================================================
  // FORMAT AMOUNT
  // ============================================================

  String formatAmount(int amount) {
    if (amount >= 1000000) {
      return "Rs. ${(amount / 1000000).toStringAsFixed(1)}M";
    }

    if (amount >= 1000) {
      return "Rs. ${(amount / 1000).toStringAsFixed(1)}K";
    }

    return "Rs. $amount";
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,

      child: Container(
        margin: const EdgeInsets.only(bottom: 18),
        padding: const EdgeInsets.all(20),

        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),

          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 10,
            ),
          ],
        ),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ==================================================
            // HEADER
            // ==================================================

            Row(
              children: [

                CircleAvatar(
                  radius: 24,
                  backgroundColor:
                      iconColor.withOpacity(0.12),

                  child: Icon(
                    icon,
                    color: iconColor,
                  ),
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,

                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(width: 8),

                Text(
                  "${(safeProgress * 100).round()}%",

                  style: const TextStyle(
                    color: Color(0xFF146C43),
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            // ==================================================
            // PROGRESS BAR
            // ==================================================

            GoalProgress(
              progress: safeProgress,
            ),

            const SizedBox(height: 15),

            // ==================================================
            // SAVED / TARGET
            // ==================================================

            Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,

              children: [

                Text(
                  formatAmount(savedAmount),

                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),

                Text(
                  "Goal ${formatAmount(targetAmount)}",

                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 14,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // ==================================================
            // DEADLINE
            // ==================================================

            Row(
              children: [

                const Icon(
                  Icons.calendar_today_outlined,
                  size: 16,
                  color: Colors.grey,
                ),

                const SizedBox(width: 6),

                Expanded(
                  child: Text(
                    deadline,

                    overflow: TextOverflow.ellipsis,

                    style: const TextStyle(
                      color: Colors.grey,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}