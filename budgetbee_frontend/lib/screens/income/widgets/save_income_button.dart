import 'package:flutter/material.dart';

import '../../../widgets/primary_button.dart';

class SaveIncomeButton extends StatelessWidget {
  final VoidCallback onPressed;
  final bool isLoading;

  const SaveIncomeButton({
    super.key,
    required this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return PrimaryButton(
      text: "Save Income",
      onPressed: onPressed,
      isLoading: isLoading,
    );
  }
}