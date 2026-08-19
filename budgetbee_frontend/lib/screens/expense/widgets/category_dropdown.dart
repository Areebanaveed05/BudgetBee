import 'package:flutter/material.dart';

class CategoryDropdown extends StatelessWidget {
  final String? value;
  final ValueChanged<String?> onChanged;

  const CategoryDropdown({
    super.key,
    required this.value,
    required this.onChanged,
  });

  static const categories = [
    "Food",
    "Transport",
    "Shopping",
    "Bills",
    "Education",
    "Healthcare",
    "Entertainment",
    "Others",
  ];

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: value,

      decoration: InputDecoration(
        labelText: "Category",

        prefixIcon: const Icon(
          Icons.category_outlined,
          color: Color(0xFF146C43),
        ),

        filled: true,
        fillColor: Colors.white,

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),

      items: categories
          .map(
            (category) => DropdownMenuItem(
              value: category,
              child: Text(category),
            ),
          )
          .toList(),

      onChanged: onChanged,
    );
  }
}