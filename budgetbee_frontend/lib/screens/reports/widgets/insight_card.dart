import 'package:flutter/material.dart';

class InsightCard extends StatelessWidget {

  final String insight;

  const InsightCard({
    super.key,
    required this.insight,
  });

  @override
  Widget build(BuildContext context) {

    return Container(

      padding: const EdgeInsets.all(22),

      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E6),

        borderRadius: BorderRadius.circular(24),

        border: Border.all(
          color: const Color(0xFFD4AF37),
        ),
      ),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          const Text(
            "🐝",
            style: TextStyle(fontSize: 34),
          ),

          const SizedBox(width: 15),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                const Text(
                  "BudgetBee Insight",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: Color(0xFF146C43),
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  insight,
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.5,
                  ),
                ),

              ],
            ),
          )

        ],
      ),
    );
  }
}