import 'package:flutter/material.dart';

class NotesField extends StatelessWidget {
  final TextEditingController controller;

  const NotesField({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      maxLines: 4,

      decoration: InputDecoration(
        labelText: "Notes (Optional)",

        hintText: "Write something...",

        prefixIcon: const Padding(
          padding: EdgeInsets.only(bottom: 70),
          child: Icon(
            Icons.notes_outlined,
            color: Color(0xFF146C43),
          ),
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