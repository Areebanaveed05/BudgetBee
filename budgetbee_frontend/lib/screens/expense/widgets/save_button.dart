import 'package:flutter/material.dart';

import '../../../widgets/primary_button.dart';

class SaveButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String text;
  final bool isLoading;

  const SaveButton({
    super.key,
    required this.onPressed,
    this.text = "Save Expense",
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return PrimaryButton(
      text: isLoading ? "Saving..." : text,
      icon: Icons.check_circle_outline,
      isLoading: isLoading,
      onPressed: onPressed,
    );
  }
}