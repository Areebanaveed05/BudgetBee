import 'package:flutter/material.dart';

class SavingsGoalCard extends StatelessWidget {
  final double progress;
  final int currentAmount;
  final int goalAmount;

  const SavingsGoalCard({
    super.key,
    required this.progress,
    required this.currentAmount,
    required this.goalAmount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),

        boxShadow: const [
          BoxShadow(
            blurRadius: 10,
            color: Colors.black12,
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          const Row(
            children: [

              Icon(
                Icons.emoji_events_rounded,
                color: Color(0xFFD4AF37),
              ),

              SizedBox(width: 8),

              Text(
                "Savings Goal",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          LinearProgressIndicator(
            value: progress,
            minHeight: 10,
            borderRadius: BorderRadius.circular(20),
            color: const Color(0xFFD4AF37),
            backgroundColor: Colors.grey.shade300,
          ),

          const SizedBox(height: 14),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,

            children: [

              Text(
                "Rs. $currentAmount",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),

              Text(
                "Goal Rs. $goalAmount",
                style: const TextStyle(
                  color: Colors.grey,
                ),
              ),

            ],
          ),

        ],
      ),
    );
  }
}