import 'package:flutter/material.dart';

class BeeTipCard extends StatelessWidget {

  final String tip;

  const BeeTipCard({
    super.key,
    required this.tip,
  });

  @override
  Widget build(BuildContext context) {

    return Container(

      padding: const EdgeInsets.all(22),

      decoration: BoxDecoration(

        color: const Color(0xFFFFF6DA),

        borderRadius: BorderRadius.circular(24),

        border: Border.all(
          color: const Color(0xFFD4AF37),
        ),

      ),

      child: Row(

        crossAxisAlignment: CrossAxisAlignment.start,

        children: [

          const CircleAvatar(

            radius: 24,

            backgroundColor: Color(0xFFD4AF37),

            child: Text(
              "🐝",
              style: TextStyle(fontSize: 22),
            ),

          ),

          const SizedBox(width: 16),

          Expanded(

            child: Column(

              crossAxisAlignment: CrossAxisAlignment.start,

              children: [

                const Text(
                  "Bee Smart Tip",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: Color(0xFF146C43),
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  tip,
                  style: const TextStyle(
                    fontSize: 15,
                    color: Colors.black87,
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