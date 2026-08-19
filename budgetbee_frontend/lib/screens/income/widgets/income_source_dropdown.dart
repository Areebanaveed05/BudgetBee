import 'package:flutter/material.dart';

class IncomeSourceDropdown extends StatelessWidget {
  final String? value;
  final ValueChanged<String?> onChanged;

  const IncomeSourceDropdown({
    super.key,
    required this.value,
    required this.onChanged,
  });

  static const sources = [
    "Salary",
    "Freelancing",
    "Business",
    "Investment",
    "Bonus",
    "Gift",
    "Rental Income",
    "Other",
  ];

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: value,

      decoration: InputDecoration(
        labelText: "Income Source",

        prefixIcon: const Icon(
          Icons.payments_outlined,
          color: Color(0xFF146C43),
        ),

        filled: true,
        fillColor: Colors.white,

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),

      items: sources
          .map(
            (source) => DropdownMenuItem(
              value: source,
              child: Text(source),
            ),
          )
          .toList(),

      onChanged: onChanged,
    );
  }
}