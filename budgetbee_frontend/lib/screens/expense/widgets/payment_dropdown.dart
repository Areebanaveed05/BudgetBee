import 'package:flutter/material.dart';

class PaymentDropdown extends StatelessWidget {
  final String? value;
  final ValueChanged<String?> onChanged;

  const PaymentDropdown({
    super.key,
    required this.value,
    required this.onChanged,
  });

  static const methods = [
    "Cash",
    "Card",
    "Bank",
    "JazzCash",
    "EasyPaisa",
  ];

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: value,

      decoration: InputDecoration(
        labelText: "Payment Method",

        prefixIcon: const Icon(
          Icons.account_balance_wallet_outlined,
          color: Color(0xFF146C43),
        ),

        filled: true,
        fillColor: Colors.white,

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),

      items: methods
          .map(
            (method) => DropdownMenuItem(
              value: method,
              child: Text(method),
            ),
          )
          .toList(),

      onChanged: onChanged,
    );
  }
}