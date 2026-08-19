import 'package:flutter/material.dart';

class ExpenseDatePicker extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onTap;

  const ExpenseDatePicker({
    super.key,
    required this.controller,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      readOnly: true,

      onTap: onTap,

      decoration: InputDecoration(
        labelText: "Date",

        prefixIcon: const Icon(
          Icons.calendar_today_outlined,
          color: Color(0xFF146C43),
        ),

        filled: true,
        fillColor: Colors.white,

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),
    );
  }
}