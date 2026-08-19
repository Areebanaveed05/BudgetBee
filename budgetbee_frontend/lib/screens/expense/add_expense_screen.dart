import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'widgets/amount_field.dart';
import 'widgets/category_dropdown.dart';
import 'widgets/date_picker.dart';
import 'widgets/payment_dropdown.dart';
import 'widgets/notes_field.dart';
import 'widgets/save_button.dart';

import '../../widgets/custom_textfield.dart';

class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _formKey = GlobalKey<FormState>();

  final titleController = TextEditingController();
  final amountController = TextEditingController();
  final dateController = TextEditingController();
  final notesController = TextEditingController();

  String? selectedCategory;
  String? selectedPayment;

  bool isLoading = false;

  static const String baseUrl = "http://192.168.1.7:5000";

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
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2023),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      dateController.text = DateFormat('dd MMM yyyy').format(picked);
    }
  }

  // ============================================================
  // SAVE EXPENSE
  // ============================================================

  Future<void> saveExpense() async {
    if (isLoading) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Check category
    if (selectedCategory == null || selectedCategory!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select an expense category")),
      );
      return;
    }

    // Check payment method
    if (selectedPayment == null || selectedPayment!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a payment method")),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      // ----------------------------------------------------------
      // Get saved JWT token
      // ----------------------------------------------------------

      final prefs = await SharedPreferences.getInstance();

      final token = prefs.getString("token");

      if (token == null || token.isEmpty) {
        throw Exception("Login session expired. Please login again.");
      }

      // ----------------------------------------------------------
      // Convert amount
      // ----------------------------------------------------------

      final amount = double.tryParse(amountController.text.trim());

      if (amount == null || amount <= 0) {
        throw Exception("Please enter a valid amount");
      }

      // ----------------------------------------------------------
      // Send request to backend
      // ----------------------------------------------------------

      final response = await http.post(
        Uri.parse("$baseUrl/api/expenses"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode({
          "title": titleController.text.trim(),
          "amount": amount,
          "category": selectedCategory,
          "date": dateController.text.trim(),
          "paymentMethod": selectedPayment,
          "notes": notesController.text.trim(),
        }),
      );

      print("EXPENSE STATUS: ${response.statusCode}");
      print("EXPENSE RESPONSE: ${response.body}");

      final result = jsonDecode(response.body);

      // ----------------------------------------------------------
      // Success
      // ----------------------------------------------------------

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          result["success"] == true) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result["message"] ?? "Expense saved successfully"),
          ),
        );

        // Return to Dashboard
        Navigator.pop(context);
      } else {
        throw Exception(result["message"] ?? "Failed to save expense");
      }
    } catch (error) {
      print("EXPENSE ERROR: $error");

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $error")));
    } finally {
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
      backgroundColor: const Color(0xFFFBECCF),

      appBar: AppBar(
        backgroundColor: const Color(0xFFFBECCF),
        elevation: 0,

        title: const Text(
          "Add Expense",
          style: TextStyle(
            color: Color(0xFF146C43),
            fontWeight: FontWeight.bold,
          ),
        ),

        iconTheme: const IconThemeData(color: Color(0xFF146C43)),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),

          child: Form(
            key: _formKey,

            child: Column(
              children: [
                // =================================================
                // Illustration
                // =================================================
                Image.asset("assets/images/expense_bee.png", height: 170),

                const SizedBox(height: 20),

                const Text(
                  "Track Every Rupee",
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF146C43),
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  "Record your expense to stay within budget.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey, fontSize: 16),
                ),

                const SizedBox(height: 35),

                // =================================================
                // Expense Title
                // =================================================
                CustomTextField(
                  controller: titleController,
                  hintText: "Expense Title",
                  prefixIcon: Icons.edit_note_outlined,
                ),

                const SizedBox(height: 18),

                // =================================================
                // Amount
                // =================================================
                AmountField(controller: amountController),

                const SizedBox(height: 18),

                // =================================================
                // Category
                // =================================================
                CategoryDropdown(
                  value: selectedCategory,

                  onChanged: (value) {
                    setState(() {
                      selectedCategory = value;
                    });
                  },
                ),

                const SizedBox(height: 18),

                // =================================================
                // Date
                // =================================================
                ExpenseDatePicker(controller: dateController, onTap: pickDate),

                const SizedBox(height: 18),

                // =================================================
                // Payment
                // =================================================
                PaymentDropdown(
                  value: selectedPayment,

                  onChanged: (value) {
                    setState(() {
                      selectedPayment = value;
                    });
                  },
                ),

                const SizedBox(height: 18),

                // =================================================
                // Notes
                // =================================================
                NotesField(controller: notesController),

                const SizedBox(height: 30),

                // =================================================
                // Save Button
                // =================================================
                SaveButton(isLoading: isLoading, onPressed: saveExpense),

                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
