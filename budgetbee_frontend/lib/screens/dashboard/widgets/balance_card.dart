import 'package:flutter/material.dart';

class BalanceCard extends StatelessWidget {
  final double balance;

  const BalanceCard({
    super.key,
    required this.balance,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),

      decoration: BoxDecoration(
        color: const Color(0xFF146C43),

        borderRadius: BorderRadius.circular(28),

        boxShadow: const [
          BoxShadow(
            blurRadius: 18,
            color: Colors.black26,
            offset: Offset(0, 8),
          )
        ],
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [

          const Text(
            "Total Balance",
            style: TextStyle(
              color: Colors.white70,
              fontSize: 16,
            ),
          ),

          const SizedBox(height: 12),

          Text(
            "Rs. ${balance.toStringAsFixed(0)}",
            style: const TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),

          const SizedBox(height: 18),

          Row(
            children: [

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),

                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(20),
                ),

                child: const Row(
                  children: [

                    Icon(
                      Icons.trending_up,
                      color: Colors.white,
                      size: 18,
                    ),

                    SizedBox(width: 4),

                    Text(
                      "12%",
                      style: TextStyle(
                        color: Colors.white,
                      ),
                    ),

                  ],
                ),
              ),

              const SizedBox(width: 10),

              const Text(
                "Compared to last month",
                style: TextStyle(
                  color: Colors.white70,
                ),
              )

            ],
          )

        ],
      ),
    );
  }
}