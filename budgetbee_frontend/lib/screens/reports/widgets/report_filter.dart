import 'package:flutter/material.dart';

class ReportFilter extends StatelessWidget {
  final String value;
  final ValueChanged<String?> onChanged;

  const ReportFilter({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: value,

      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white,

        prefixIcon: const Icon(
          Icons.calendar_month,
          color: Color(0xFF146C43),
        ),

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),

      items: const [

        DropdownMenuItem(
          value: "This Week",
          child: Text("This Week"),
        ),

        DropdownMenuItem(
          value: "This Month",
          child: Text("This Month"),
        ),

        DropdownMenuItem(
          value: "This Year",
          child: Text("This Year"),
        ),

      ],

      onChanged: onChanged,
    );
  }
}