import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../expense/widgets/amount_field.dart';
import '../expense/widgets/date_picker.dart';
import '../expense/widgets/notes_field.dart';

import '../../widgets/custom_textfield.dart';

import 'widgets/income_source_dropdown.dart';
import 'widgets/save_income_button.dart';

class AddIncomeScreen extends StatefulWidget {
  const AddIncomeScreen({super.key});

  @override
  State<AddIncomeScreen> createState() => _AddIncomeScreenState();
}

class _AddIncomeScreenState extends State<AddIncomeScreen> {
  // ============================================================
  // FORM
  // ============================================================

  final _formKey = GlobalKey<FormState>();

  final titleController = TextEditingController();
  final amountController = TextEditingController();
  final dateController = TextEditingController();
  final notesController = TextEditingController();

  String? selectedSource;

  bool isLoading = false;

  // ============================================================
  // API
  // ============================================================

  static const String baseUrl = "http://192.168.1.7:5000";

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    titleController.dispose();
    amountController.dispose();
    dateController.dispose();
    notesController.dispose();

    super.dispose();
  }

  // ============================================================
  // PICK DATE
  // ============================================================

  Future<void> pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2023),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      dateController.text =
          DateFormat('dd MMM yyyy').format(picked);
    }
  }

  // ============================================================
  // SAVE INCOME
  // ============================================================

  Future<void> saveIncome() async {
    if (isLoading) {
      return;
    }

    // ----------------------------------------------------------
    // VALIDATE FORM
    // ----------------------------------------------------------

    if (!_formKey.currentState!.validate()) {
      return;
    }

    // ----------------------------------------------------------
    // VALIDATE SOURCE
    // ----------------------------------------------------------

    if (selectedSource == null ||
        selectedSource!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Please select an income source",
          ),
        ),
      );

      return;
    }

    // ----------------------------------------------------------
    // VALIDATE AMOUNT
    // ----------------------------------------------------------

    final amount = double.tryParse(
      amountController.text.trim(),
    );

    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Please enter a valid amount",
          ),
        ),
      );

      return;
    }

    // ----------------------------------------------------------
    // START LOADING
    // ----------------------------------------------------------

    setState(() {
      isLoading = true;
    });

    try {
      // ========================================================
      // GET JWT TOKEN
      // ========================================================

      final prefs =
          await SharedPreferences.getInstance();

      final token = prefs.getString("token");

      if (token == null || token.isEmpty) {
        throw Exception(
          "Login session expired. Please login again.",
        );
      }

      // ========================================================
      // SEND INCOME TO BACKEND
      // ========================================================

      final response = await http
          .post(
            Uri.parse("$baseUrl/api/income"),

            headers: {
              "Content-Type": "application/json",
              "Authorization": "Bearer $token",
            },

            body: jsonEncode({
              "title": titleController.text.trim(),
              "source": selectedSource,
              "amount": amount,
              "date": dateController.text.trim(),
              "description": notesController.text.trim(),
            }),
          )
          .timeout(
            const Duration(seconds: 10),
          );

      // ========================================================
      // DEBUG
      // ========================================================

      print(
        "INCOME STATUS: ${response.statusCode}",
      );

      print(
        "INCOME RESPONSE: ${response.body}",
      );

      // ========================================================
      // DECODE RESPONSE
      // ========================================================

      final result = jsonDecode(response.body);

      // ========================================================
      // SUCCESS
      // ========================================================

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          result["success"] == true) {
        if (!mounted) {
          return;
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result["message"] ??
                  "Income saved successfully",
            ),
          ),
        );

        // Return to dashboard
        Navigator.pop(context);
      }

      // ========================================================
      // BACKEND ERROR
      // ========================================================

      else {
        throw Exception(
          result["message"] ??
              "Failed to save income",
        );
      }
    }

    // ==========================================================
    // ERROR
    // ==========================================================

    catch (error) {
      print(
        "INCOME ERROR: $error",
      );

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Error: $error",
          ),
        ),
      );
    }

    // ==========================================================
    // STOP LOADING
    // ==========================================================

    finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          const Color(0xFFFBECCF),

      // ========================================================
      // APP BAR
      // ========================================================

      appBar: AppBar(
        backgroundColor:
            const Color(0xFFFBECCF),

        elevation: 0,

        title: const Text(
          "Add Income",
          style: TextStyle(
            color: Color(0xFF146C43),
            fontWeight: FontWeight.bold,
          ),
        ),

        iconTheme: const IconThemeData(
          color: Color(0xFF146C43),
        ),
      ),

      // ========================================================
      // BODY
      // ========================================================

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),

          child: Form(
            key: _formKey,

            child: Column(
              children: [
                // =================================================
                // ILLUSTRATION
                // =================================================

                Image.asset(
                  "assets/images/income_bee.png",
                  height: 180,
                ),

                const SizedBox(height: 20),

                // =================================================
                // HEADING
                // =================================================

                const Text(
                  "Grow Your Income",
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF146C43),
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  "Keep track of every rupee you earn.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 16,
                  ),
                ),

                const SizedBox(height: 35),

                // =================================================
                // INCOME TITLE
                // =================================================

                CustomTextField(
                  controller: titleController,
                  hintText: "Income Title",
                  prefixIcon: Icons.title,
                ),

                const SizedBox(height: 18),

                // =================================================
                // INCOME SOURCE
                // =================================================

                IncomeSourceDropdown(
                  value: selectedSource,

                  onChanged: (value) {
                    setState(() {
                      selectedSource = value;
                    });
                  },
                ),

                const SizedBox(height: 18),

                // =================================================
                // AMOUNT
                // =================================================

                AmountField(
                  controller: amountController,
                ),

                const SizedBox(height: 18),

                // =================================================
                // DATE
                // =================================================

                ExpenseDatePicker(
                  controller: dateController,
                  onTap: pickDate,
                ),

                const SizedBox(height: 18),

                // =================================================
                // NOTES
                // =================================================

                NotesField(
                  controller: notesController,
                ),

                const SizedBox(height: 30),

                // =================================================
                // SAVE BUTTON
                // =================================================

                SaveIncomeButton(
                  onPressed: saveIncome,
                  isLoading: isLoading,
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}