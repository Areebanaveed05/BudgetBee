import 'package:flutter/material.dart';

class FinancialHealthCard extends StatelessWidget {
  final int score;

  const FinancialHealthCard({
    super.key,
    required this.score,
  });

  Color get scoreColor {
    if (score >= 80) {
      return Colors.green;
    } else if (score >= 50) {
      return Colors.orange;
    } else {
      return Colors.red;
    }
  }

  String get status {
    if (score >= 80) {
      return "Excellent";
    } else if (score >= 50) {
      return "Good";
    } else {
      return "Needs Improvement";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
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

      child: Row(
        children: [

          CircleAvatar(
            radius: 34,
            backgroundColor: scoreColor.withOpacity(.15),

            child: Text(
              "$score",
              style: TextStyle(
                color: scoreColor,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(width: 18),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                const Text(
                  "Financial Health",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  status,
                  style: TextStyle(
                    color: scoreColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  "Keep tracking your expenses to improve your financial health.",
                  style: TextStyle(
                    color: Colors.grey,
                  ),
                ),

              ],
            ),
          ),

        ],
      ),
    );
  }
}