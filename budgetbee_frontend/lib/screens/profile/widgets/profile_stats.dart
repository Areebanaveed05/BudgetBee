import 'package:flutter/material.dart';

class ProfileStats extends StatelessWidget {

  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const ProfileStats({
    super.key,
    required this.title,
    required this.value,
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
            ),

          ],

        ),

        child: Column(

          children: [

            CircleAvatar(
              radius: 22,
              backgroundColor: color.withOpacity(.15),

              child: Icon(
                icon,
                color: color,
              ),
            ),

            const SizedBox(height: 12),

            Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 22,
              ),
            ),

            const SizedBox(height: 4),

            Text(
              title,
              style: const TextStyle(
                color: Colors.grey,
              ),
            ),

          ],
        ),
      ),
    );
  }
}