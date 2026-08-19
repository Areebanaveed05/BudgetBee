import 'package:flutter/material.dart';

class AddGoalButton extends StatelessWidget {
  final VoidCallback onPressed;
  final bool isLoading;

  const AddGoalButton({
    super.key,
    required this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 65,
      child: ElevatedButton.icon(
        onPressed: isLoading ? null : onPressed,

        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF146C43),
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0xFF146C43).withOpacity(0.6),
          elevation: 4,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
        ),

        icon: isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              )
            : const Icon(
                Icons.add_circle_outline,
                size: 24,
              ),

        label: Text(
          isLoading ? "Creating Goal..." : "Create New Goal",
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}