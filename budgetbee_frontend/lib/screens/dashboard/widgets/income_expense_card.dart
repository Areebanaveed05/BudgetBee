import 'package:flutter/material.dart';

class IncomeExpenseCard extends StatelessWidget {

  final String title;
  final String amount;
  final IconData icon;
  final Color color;

  const IncomeExpenseCard({
    super.key,
    required this.title,
    required this.amount,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {

    return Expanded(

      child: Container(

        padding: const EdgeInsets.all(18),

        decoration: BoxDecoration(

          color: Colors.white,

          borderRadius: BorderRadius.circular(22),

          boxShadow: const [

            BoxShadow(
              blurRadius: 10,
              color: Colors.black12,
            )

          ],
        ),

        child: Column(

          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            CircleAvatar(
              radius: 22,
              backgroundColor: color.withOpacity(.12),

              child: Icon(
                icon,
                color: color,
              ),
            ),

            const SizedBox(height: 18),

            Text(
              title,
              style: const TextStyle(
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              amount,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 22,
              ),
            ),

          ],
        ),
      ),
    );
  }
}