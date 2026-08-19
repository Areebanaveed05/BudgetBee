import 'package:flutter/material.dart';

class LogoutButton extends StatelessWidget {

  final VoidCallback onPressed;

  const LogoutButton({
    super.key,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {

    return SizedBox(

      width: double.infinity,
      height: 56,

      child: OutlinedButton.icon(

        onPressed: onPressed,

        style: OutlinedButton.styleFrom(

          side: const BorderSide(
            color: Colors.red,
            width: 1.5,
          ),

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),

        icon: const Icon(
          Icons.logout,
          color: Colors.red,
        ),

        label: const Text(
          "Logout",
          style: TextStyle(
            color: Colors.red,
            fontWeight: FontWeight.bold,
            fontSize: 17,
          ),
        ),
      ),
    );
  }
}