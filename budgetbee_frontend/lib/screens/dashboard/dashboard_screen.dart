import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'widgets/greeting_section.dart';
import 'widgets/balance_card.dart';
import 'widgets/income_expense_card.dart';
import 'widgets/financial_health_card.dart';
import 'widgets/savings_goal_card.dart';
import 'widgets/quick_actions.dart';
import 'widgets/transaction_tile.dart';
import 'widgets/bee_tip_card.dart';
import 'widgets/bottom_navbar.dart';

import '../expense/add_expense_screen.dart';
import '../income/add_income_screen.dart';
import '../goals/goals_screen.dart';
import '../reports/reports_screen.dart';
import '../profile/profile_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() =>
      _DashboardScreenState();
}

class _DashboardScreenState
    extends State<DashboardScreen> {
  // ============================================================
  // BEE TIPS
  // ============================================================

  final List<String> beeTips = [
    "Small savings today can create a big difference tomorrow. 🐝💰",
    "Before buying something, ask yourself: Do I need it or just want it? 💭",
    "Saving even Rs.100 a day can help you build a healthy financial habit. 🌱",
    "A budget doesn't stop you from spending — it helps you spend wisely. 💚",
    "Track your expenses regularly so your money never feels like a mystery. 🔍",
    "Try setting aside a small amount every time you receive income. 🐝",
    "Your future self will thank you for the money you save today. 💰",
    "Small financial habits become big financial results over time. ✨",
    "Give every rupee a purpose — that's the BudgetBee way! 🐝",
    "Before making an impulse purchase, wait 24 hours. You might change your mind. 🛍️",
    "Keep your needs ahead of your wants when your budget is tight. 🌿",
    "Saving isn't about having more money; it's about making better use of what you have. 💚",
    "Every expense you track is one step closer to better financial control. 📊",
    "Consistency matters more than how much you save. Start small and keep going! 🌱",
    "Your money should work for your goals, not disappear without a plan. 🎯",
  ];

  String get randomBeeTip {
    return beeTips[
        Random().nextInt(beeTips.length)];
  }

  // ============================================================
  // GENERAL
  // ============================================================

  int currentIndex = 0;

  static const String baseUrl =
      "http://192.168.1.5:5000";

  // ============================================================
  // DASHBOARD SUMMARY
  // ============================================================

  double totalIncome = 0;
  double totalExpenses = 0;
  double balance = 0;

  bool isLoading = true;

  // ============================================================
  // TRANSACTIONS
  // ============================================================

  List<dynamic> recentExpenses = [];
  List<dynamic> recentIncome = [];

  bool isLoadingTransactions = true;

  // ============================================================
  // GOALS
  // ============================================================

  List<dynamic> goals = [];

  bool isLoadingGoals = true;

  // ============================================================
  // GOAL VALUES
  // ============================================================

  double _toDouble(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(
          value?.toString() ?? "0",
        ) ??
        0;
  }

  double get goalCurrentAmount {
    if (goals.isEmpty) {
      return 0;
    }

    double totalSaved = 0;

    for (final item in goals) {
      final goal =
          Map<String, dynamic>.from(item);

      totalSaved += _toDouble(
        goal["savedAmount"] ??
            goal["currentAmount"] ??
            goal["saved"] ??
            0,
      );
    }

    return totalSaved;
  }

  double get goalTargetAmount {
    if (goals.isEmpty) {
      return 0;
    }

    double totalTarget = 0;

    for (final item in goals) {
      final goal =
          Map<String, dynamic>.from(item);

      totalTarget += _toDouble(
        goal["targetAmount"] ??
            goal["target"] ??
            0,
      );
    }

    return totalTarget;
  }

  double get goalProgress {
    if (goalTargetAmount <= 0) {
      return 0;
    }

    return (goalCurrentAmount /
            goalTargetAmount)
        .clamp(0.0, 1.0)
        .toDouble();
  }

  // ============================================================
  // FINANCIAL HEALTH
  // ============================================================

  int get financialHealthScore {
    // No income and no expense yet
    if (totalIncome <= 0 &&
        totalExpenses <= 0) {
      return 0;
    }

    // Expenses exist but income doesn't
    if (totalIncome <= 0 &&
        totalExpenses > 0) {
      return 0;
    }

    // ----------------------------------------------------------
    // SAVINGS RATE
    // 70% OF FINANCIAL HEALTH SCORE
    // ----------------------------------------------------------

    final savings =
        totalIncome - totalExpenses;

    double savingsRate =
        savings / totalIncome;

    savingsRate =
        savingsRate.clamp(0.0, 1.0);

    // ----------------------------------------------------------
    // GOAL PROGRESS
    // 30% OF FINANCIAL HEALTH SCORE
    // ----------------------------------------------------------

    final double goalFactor =
        goals.isEmpty
            ? 0
            : goalProgress;

    // ----------------------------------------------------------
    // FINAL SCORE
    // ----------------------------------------------------------

    final double score =
        (savingsRate * 70) +
            (goalFactor * 30);

    return score
        .clamp(0.0, 100.0)
        .round();
  }

  // ============================================================
  // INIT
  // ============================================================

  @override
  void initState() {
    super.initState();

    _refreshDashboard();
  }

  // ============================================================
  // GET DASHBOARD SUMMARY
  // ============================================================

  Future<void> _loadDashboardData() async {
    try {
      final prefs =
          await SharedPreferences
              .getInstance();

      final token =
          prefs.getString("token");

      if (token == null ||
          token.isEmpty) {
        throw Exception(
          "Token not found. Please login again.",
        );
      }

      final response = await http
          .get(
            Uri.parse(
              "$baseUrl/api/dashboard/summary",
            ),
            headers: {
              "Content-Type":
                  "application/json",
              "Authorization":
                  "Bearer $token",
            },
          )
          .timeout(
            const Duration(
              seconds: 10,
            ),
          );

      print(
        "DASHBOARD STATUS: ${response.statusCode}",
      );

      print(
        "DASHBOARD BODY: ${response.body}",
      );

      final result =
          jsonDecode(response.body);

      if (result["success"] == true) {
        final data = result["data"];

        if (!mounted) return;

        setState(() {
          totalIncome =
              double.tryParse(
                data["totalIncome"]
                        ?.toString() ??
                    "0",
              ) ??
              0;

          totalExpenses =
              double.tryParse(
                data["totalExpenses"]
                        ?.toString() ??
                    "0",
              ) ??
              0;

          balance =
              double.tryParse(
                data["balance"]
                        ?.toString() ??
                    "0",
              ) ??
              0;

          isLoading = false;
        });
      } else {
        throw Exception(
          result["message"] ??
              "Failed to load dashboard",
        );
      }
    } catch (error) {
      print(
        "DASHBOARD ERROR: $error",
      );

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            "Unable to load dashboard data: $error",
          ),
        ),
      );
    }
  }

  // ============================================================
  // GET EXPENSES
  // ============================================================

  Future<void>
      _loadRecentExpenses() async {
    try {
      final prefs =
          await SharedPreferences
              .getInstance();

      final token =
          prefs.getString("token");

      if (token == null ||
          token.isEmpty) {
        throw Exception(
          "Token not found. Please login again.",
        );
      }

      final response = await http
          .get(
            Uri.parse(
              "$baseUrl/api/expenses",
            ),
            headers: {
              "Content-Type":
                  "application/json",
              "Authorization":
                  "Bearer $token",
            },
          )
          .timeout(
            const Duration(
              seconds: 10,
            ),
          );

      print(
        "EXPENSE STATUS: ${response.statusCode}",
      );

      print(
        "EXPENSE BODY: ${response.body}",
      );

      final result =
          jsonDecode(response.body);

      if (response.statusCode == 200 &&
          result["success"] == true) {
        if (!mounted) return;

        setState(() {
          recentExpenses =
              result["data"] ?? [];
        });
      } else {
        throw Exception(
          result["message"] ??
              "Failed to load expenses",
        );
      }
    } catch (error) {
      print(
        "RECENT EXPENSES ERROR: $error",
      );
    }
  }

  // ============================================================
  // GET INCOME
  // ============================================================

  Future<void>
      _loadRecentIncome() async {
    try {
      final prefs =
          await SharedPreferences
              .getInstance();

      final token =
          prefs.getString("token");

      if (token == null ||
          token.isEmpty) {
        throw Exception(
          "Token not found. Please login again.",
        );
      }

      final response = await http
          .get(
            Uri.parse(
              "$baseUrl/api/income",
            ),
            headers: {
              "Content-Type":
                  "application/json",
              "Authorization":
                  "Bearer $token",
            },
          )
          .timeout(
            const Duration(
              seconds: 10,
            ),
          );

      print(
        "INCOME STATUS: ${response.statusCode}",
      );

      print(
        "INCOME BODY: ${response.body}",
      );

      final result =
          jsonDecode(response.body);

      if (response.statusCode == 200 &&
          result["success"] == true) {
        if (!mounted) return;

        setState(() {
          recentIncome =
              result["data"] ?? [];
        });
      } else {
        throw Exception(
          result["message"] ??
              "Failed to load income",
        );
      }
    } catch (error) {
      print(
        "RECENT INCOME ERROR: $error",
      );
    }
  }

  // ============================================================
  // GET GOALS
  // ============================================================

  Future<void> _loadGoals() async {
    try {
      final prefs =
          await SharedPreferences
              .getInstance();

      final token =
          prefs.getString("token");

      if (token == null ||
          token.isEmpty) {
        throw Exception(
          "Token not found. Please login again.",
        );
      }

      final response = await http
          .get(
            Uri.parse(
              "$baseUrl/api/goals",
            ),
            headers: {
              "Content-Type":
                  "application/json",
              "Authorization":
                  "Bearer $token",
            },
          )
          .timeout(
            const Duration(
              seconds: 10,
            ),
          );

      print(
        "GOALS STATUS: ${response.statusCode}",
      );

      print(
        "GOALS BODY: ${response.body}",
      );

      final result =
          jsonDecode(response.body);

      if (response.statusCode == 200 &&
          result["success"] == true) {
        if (!mounted) return;

        setState(() {
          goals =
              result["data"] ?? [];

          isLoadingGoals = false;
        });
      } else {
        throw Exception(
          result["message"] ??
              "Failed to load goals",
        );
      }
    } catch (error) {
      print(
        "GOALS ERROR: $error",
      );

      if (!mounted) return;

      setState(() {
        goals = [];
        isLoadingGoals = false;
      });
    }
  }

  // ============================================================
  // REFRESH EVERYTHING
  // ============================================================

  Future<void>
      _refreshDashboard() async {
    if (mounted) {
      setState(() {
        isLoadingTransactions = true;
        isLoadingGoals = true;
      });
    }

    await Future.wait([
      _loadDashboardData(),
      _loadRecentExpenses(),
      _loadRecentIncome(),
      _loadGoals(),
    ]);

    if (mounted) {
      setState(() {
        isLoadingTransactions = false;
        isLoadingGoals = false;
      });
    }
  }

  // ============================================================
  // DELETE EXPENSE
  // ============================================================

  Future<void> _deleteExpense(
    String expenseId,
  ) async {
    try {
      final prefs =
          await SharedPreferences
              .getInstance();

      final token =
          prefs.getString("token");

      if (token == null ||
          token.isEmpty) {
        throw Exception(
          "Login session expired.",
        );
      }

      final response = await http
          .delete(
            Uri.parse(
              "$baseUrl/api/expenses/$expenseId",
            ),
            headers: {
              "Content-Type":
                  "application/json",
              "Authorization":
                  "Bearer $token",
            },
          )
          .timeout(
            const Duration(
              seconds: 10,
            ),
          );

      print(
        "DELETE EXPENSE STATUS: ${response.statusCode}",
      );

      print(
        "DELETE EXPENSE BODY: ${response.body}",
      );

      final result =
          jsonDecode(response.body);

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          result["success"] == true) {
        if (!mounted) return;

        ScaffoldMessenger.of(context)
            .showSnackBar(
          SnackBar(
            content: Text(
              result["message"] ??
                  "Expense deleted successfully",
            ),
          ),
        );

        await _refreshDashboard();
      } else {
        throw Exception(
          result["message"] ??
              "Failed to delete expense",
        );
      }
    } catch (error) {
      print(
        "DELETE EXPENSE ERROR: $error",
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            "Error: $error",
          ),
        ),
      );
    }
  }

  // ============================================================
  // DELETE INCOME
  // ============================================================

  Future<void> _deleteIncome(
    String incomeId,
  ) async {
    try {
      final prefs =
          await SharedPreferences
              .getInstance();

      final token =
          prefs.getString("token");

      if (token == null ||
          token.isEmpty) {
        throw Exception(
          "Login session expired.",
        );
      }

      final response = await http
          .delete(
            Uri.parse(
              "$baseUrl/api/income/$incomeId",
            ),
            headers: {
              "Content-Type":
                  "application/json",
              "Authorization":
                  "Bearer $token",
            },
          )
          .timeout(
            const Duration(
              seconds: 10,
            ),
          );

      print(
        "DELETE INCOME STATUS: ${response.statusCode}",
      );

      print(
        "DELETE INCOME BODY: ${response.body}",
      );

      final result =
          jsonDecode(response.body);

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          result["success"] == true) {
        if (!mounted) return;

        ScaffoldMessenger.of(context)
            .showSnackBar(
          SnackBar(
            content: Text(
              result["message"] ??
                  "Income deleted successfully",
            ),
          ),
        );

        await _refreshDashboard();
      } else {
        throw Exception(
          result["message"] ??
              "Failed to delete income",
        );
      }
    } catch (error) {
      print(
        "DELETE INCOME ERROR: $error",
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            "Error: $error",
          ),
        ),
      );
    }
  }

  // ============================================================
  // CONFIRM DELETE EXPENSE
  // ============================================================

  Future<void>
      _confirmDeleteExpense(
    String expenseId,
    String title,
  ) async {
    final shouldDelete =
        await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            "Delete Expense?",
            style: TextStyle(
              color:
                  Color(0xFF146C43),
              fontWeight:
                  FontWeight.bold,
            ),
          ),
          content: Text(
            'Are you sure you want to delete "$title"?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  false,
                );
              },
              child: const Text(
                "Cancel",
                style: TextStyle(
                  color: Colors.grey,
                ),
              ),
            ),
            ElevatedButton(
              style:
                  ElevatedButton
                      .styleFrom(
                backgroundColor:
                    Colors.red,
                foregroundColor:
                    Colors.white,
              ),
              onPressed: () {
                Navigator.pop(
                  context,
                  true,
                );
              },
              child:
                  const Text(
                "Delete",
              ),
            ),
          ],
        );
      },
    );

    if (shouldDelete == true) {
      await _deleteExpense(
        expenseId,
      );
    }
  }

  // ============================================================
  // CONFIRM DELETE INCOME
  // ============================================================

  Future<void>
      _confirmDeleteIncome(
    String incomeId,
    String title,
  ) async {
    final shouldDelete =
        await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            "Delete Income?",
            style: TextStyle(
              color:
                  Color(0xFF146C43),
              fontWeight:
                  FontWeight.bold,
            ),
          ),
          content: Text(
            'Are you sure you want to delete "$title"?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  false,
                );
              },
              child: const Text(
                "Cancel",
                style: TextStyle(
                  color: Colors.grey,
                ),
              ),
            ),
            ElevatedButton(
              style:
                  ElevatedButton
                      .styleFrom(
                backgroundColor:
                    Colors.red,
                foregroundColor:
                    Colors.white,
              ),
              onPressed: () {
                Navigator.pop(
                  context,
                  true,
                );
              },
              child:
                  const Text(
                "Delete",
              ),
            ),
          ],
        );
      },
    );

    if (shouldDelete == true) {
      await _deleteIncome(
        incomeId,
      );
    }
  }

  // ============================================================
  // EDIT EXPENSE
  // ============================================================

  Future<void> _editExpense(
    Map<String, dynamic> expense,
  ) async {
    final expenseId =
        expense["_id"]?.toString();

    if (expenseId == null ||
        expenseId.isEmpty) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content:
              Text("Invalid expense ID"),
        ),
      );

      return;
    }

    final titleController =
        TextEditingController(
      text:
          expense["title"]?.toString() ??
              "",
    );

    final amountController =
        TextEditingController(
      text:
          expense["amount"]?.toString() ??
              "",
    );

    final categoryController =
        TextEditingController(
      text:
          expense["category"]
                  ?.toString() ??
              "",
    );

    final descriptionController =
        TextEditingController(
      text:
          expense["description"]
                  ?.toString() ??
              "",
    );

    bool isUpdating = false;

    final updated =
        await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (
            dialogContext,
            setDialogState,
          ) {
            return AlertDialog(
              title: const Text(
                "Edit Expense",
                style: TextStyle(
                  color:
                      Color(0xFF146C43),
                  fontWeight:
                      FontWeight.bold,
                ),
              ),
              content:
                  SingleChildScrollView(
                child: Column(
                  mainAxisSize:
                      MainAxisSize.min,
                  children: [
                    TextField(
                      controller:
                          titleController,
                      enabled:
                          !isUpdating,
                      decoration:
                          const InputDecoration(
                        labelText:
                            "Expense Title",
                        prefixIcon: Icon(
                          Icons
                              .edit_note_outlined,
                        ),
                      ),
                    ),
                    const SizedBox(
                      height: 14,
                    ),
                    TextField(
                      controller:
                          amountController,
                      enabled:
                          !isUpdating,
                      keyboardType:
                          const TextInputType
                              .numberWithOptions(
                        decimal: true,
                      ),
                      decoration:
                          const InputDecoration(
                        labelText:
                            "Amount",
                        prefixIcon: Icon(
                          Icons
                              .payments_outlined,
                        ),
                      ),
                    ),
                    const SizedBox(
                      height: 14,
                    ),
                    TextField(
                      controller:
                          categoryController,
                      enabled:
                          !isUpdating,
                      decoration:
                          const InputDecoration(
                        labelText:
                            "Category",
                        prefixIcon: Icon(
                          Icons
                              .category_outlined,
                        ),
                      ),
                    ),
                    const SizedBox(
                      height: 14,
                    ),
                    TextField(
                      controller:
                          descriptionController,
                      enabled:
                          !isUpdating,
                      maxLines: 3,
                      decoration:
                          const InputDecoration(
                        labelText:
                            "Description",
                        prefixIcon: Icon(
                          Icons
                              .notes_outlined,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed:
                      isUpdating
                          ? null
                          : () {
                              Navigator.of(
                                dialogContext,
                              ).pop(
                                false,
                              );
                            },
                  child: const Text(
                    "Cancel",
                  ),
                ),
                ElevatedButton(
                  style:
                      ElevatedButton
                          .styleFrom(
                    backgroundColor:
                        const Color(
                      0xFF146C43,
                    ),
                    foregroundColor:
                        Colors.white,
                  ),
                  onPressed:
                      isUpdating
                          ? null
                          : () async {
                              final title =
                                  titleController
                                      .text
                                      .trim();

                              final amount =
                                  double.tryParse(
                                amountController
                                    .text
                                    .trim(),
                              );

                              final category =
                                  categoryController
                                      .text
                                      .trim();

                              final description =
                                  descriptionController
                                      .text
                                      .trim();

                              if (title
                                  .isEmpty) {
                                ScaffoldMessenger.of(
                                  context,
                                ).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      "Please enter expense title",
                                    ),
                                  ),
                                );
                                return;
                              }

                              if (amount ==
                                      null ||
                                  amount <=
                                      0) {
                                ScaffoldMessenger.of(
                                  context,
                                ).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      "Please enter a valid amount",
                                    ),
                                  ),
                                );
                                return;
                              }

                              if (category
                                  .isEmpty) {
                                ScaffoldMessenger.of(
                                  context,
                                ).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      "Please enter category",
                                    ),
                                  ),
                                );
                                return;
                              }

                              setDialogState(
                                () {
                                  isUpdating =
                                      true;
                                },
                              );

                              try {
                                final prefs =
                                    await SharedPreferences
                                        .getInstance();

                                final token =
                                    prefs.getString(
                                  "token",
                                );

                                if (token ==
                                        null ||
                                    token
                                        .isEmpty) {
                                  throw Exception(
                                    "Login session expired. Please login again.",
                                  );
                                }

                                final response =
                                    await http
                                        .put(
                                          Uri.parse(
                                            "$baseUrl/api/expenses/$expenseId",
                                          ),
                                          headers: {
                                            "Content-Type":
                                                "application/json",
                                            "Authorization":
                                                "Bearer $token",
                                          },
                                          body:
                                              jsonEncode(
                                            {
                                              "title":
                                                  title,
                                              "amount":
                                                  amount,
                                              "category":
                                                  category,
                                              "date":
                                                  expense["date"],
                                              "description":
                                                  description,
                                            },
                                          ),
                                        )
                                        .timeout(
                                          const Duration(
                                            seconds:
                                                10,
                                          ),
                                        );

                                print(
                                  "UPDATE EXPENSE STATUS: ${response.statusCode}",
                                );

                                print(
                                  "UPDATE EXPENSE BODY: ${response.body}",
                                );

                                final result =
                                    jsonDecode(
                                  response
                                      .body,
                                );

                                if (response.statusCode >=
                                        200 &&
                                    response.statusCode <
                                        300 &&
                                    result["success"] ==
                                        true) {
                                  if (dialogContext
                                      .mounted) {
                                    Navigator.of(
                                      dialogContext,
                                    ).pop(
                                      true,
                                    );
                                  }

                                  return;
                                }

                                throw Exception(
                                  result["message"] ??
                                      "Failed to update expense",
                                );
                              } catch (error) {
                                print(
                                  "UPDATE EXPENSE ERROR: $error",
                                );

                                if (!dialogContext
                                    .mounted) {
                                  return;
                                }

                                setDialogState(
                                  () {
                                    isUpdating =
                                        false;
                                  },
                                );

                                ScaffoldMessenger.of(
                                  context,
                                ).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      "Error: $error",
                                    ),
                                  ),
                                );
                              }
                            },
                  child: Text(
                    isUpdating
                        ? "Updating..."
                        : "Update",
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    titleController.dispose();
    amountController.dispose();
    categoryController.dispose();
    descriptionController.dispose();

    if (updated == true &&
        mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            "Expense updated successfully",
          ),
        ),
      );

      await _refreshDashboard();
    }
  }

  // ============================================================
  // EDIT INCOME
  // ============================================================

  Future<void> _editIncome(
    Map<String, dynamic> income,
  ) async {
    final incomeId =
        income["_id"]?.toString();

    if (incomeId == null ||
        incomeId.isEmpty) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content:
              Text("Invalid income ID"),
        ),
      );

      return;
    }

    final sourceController =
        TextEditingController(
      text:
          income["source"]?.toString() ??
              "",
    );

    final amountController =
        TextEditingController(
      text:
          income["amount"]?.toString() ??
              "",
    );

    final descriptionController =
        TextEditingController(
      text:
          income["description"]
                  ?.toString() ??
              "",
    );

    bool isUpdating = false;

    final updated =
        await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (
            dialogContext,
            setDialogState,
          ) {
            return AlertDialog(
              title: const Text(
                "Edit Income",
                style: TextStyle(
                  color:
                      Color(0xFF146C43),
                  fontWeight:
                      FontWeight.bold,
                ),
              ),
              content:
                  SingleChildScrollView(
                child: Column(
                  mainAxisSize:
                      MainAxisSize.min,
                  children: [
                    TextField(
                      controller:
                          sourceController,
                      enabled:
                          !isUpdating,
                      decoration:
                          const InputDecoration(
                        labelText:
                            "Income Source",
                        prefixIcon: Icon(
                          Icons
                              .payments_outlined,
                        ),
                      ),
                    ),
                    const SizedBox(
                      height: 14,
                    ),
                    TextField(
                      controller:
                          amountController,
                      enabled:
                          !isUpdating,
                      keyboardType:
                          const TextInputType
                              .numberWithOptions(
                        decimal: true,
                      ),
                      decoration:
                          const InputDecoration(
                        labelText:
                            "Amount",
                        prefixIcon: Icon(
                          Icons
                              .account_balance_wallet_outlined,
                        ),
                      ),
                    ),
                    const SizedBox(
                      height: 14,
                    ),
                    TextField(
                      controller:
                          descriptionController,
                      enabled:
                          !isUpdating,
                      maxLines: 3,
                      decoration:
                          const InputDecoration(
                        labelText:
                            "Description",
                        prefixIcon: Icon(
                          Icons
                              .notes_outlined,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed:
                      isUpdating
                          ? null
                          : () {
                              Navigator.of(
                                dialogContext,
                              ).pop(
                                false,
                              );
                            },
                  child: const Text(
                    "Cancel",
                  ),
                ),
                ElevatedButton(
                  style:
                      ElevatedButton
                          .styleFrom(
                    backgroundColor:
                        const Color(
                      0xFF146C43,
                    ),
                    foregroundColor:
                        Colors.white,
                  ),
                  onPressed:
                      isUpdating
                          ? null
                          : () async {
                              final source =
                                  sourceController
                                      .text
                                      .trim();

                              final amount =
                                  double.tryParse(
                                amountController
                                    .text
                                    .trim(),
                              );

                              final description =
                                  descriptionController
                                      .text
                                      .trim();

                              if (source
                                  .isEmpty) {
                                ScaffoldMessenger.of(
                                  context,
                                ).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      "Please enter income source",
                                    ),
                                  ),
                                );
                                return;
                              }

                              if (amount ==
                                      null ||
                                  amount <=
                                      0) {
                                ScaffoldMessenger.of(
                                  context,
                                ).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      "Please enter a valid amount",
                                    ),
                                  ),
                                );
                                return;
                              }

                              setDialogState(
                                () {
                                  isUpdating =
                                      true;
                                },
                              );

                              try {
                                final prefs =
                                    await SharedPreferences
                                        .getInstance();

                                final token =
                                    prefs.getString(
                                  "token",
                                );

                                if (token ==
                                        null ||
                                    token
                                        .isEmpty) {
                                  throw Exception(
                                    "Login session expired. Please login again.",
                                  );
                                }

                                final response =
                                    await http
                                        .put(
                                          Uri.parse(
                                            "$baseUrl/api/income/$incomeId",
                                          ),
                                          headers: {
                                            "Content-Type":
                                                "application/json",
                                            "Authorization":
                                                "Bearer $token",
                                          },
                                          body:
                                              jsonEncode(
                                            {
                                              "source":
                                                  source,
                                              "amount":
                                                  amount,
                                              "date":
                                                  income["date"],
                                              "description":
                                                  description,
                                            },
                                          ),
                                        )
                                        .timeout(
                                          const Duration(
                                            seconds:
                                                10,
                                          ),
                                        );

                                print(
                                  "UPDATE INCOME STATUS: ${response.statusCode}",
                                );

                                print(
                                  "UPDATE INCOME BODY: ${response.body}",
                                );

                                final result =
                                    jsonDecode(
                                  response
                                      .body,
                                );

                                if (response.statusCode >=
                                        200 &&
                                    response.statusCode <
                                        300 &&
                                    result["success"] ==
                                        true) {
                                  if (dialogContext
                                      .mounted) {
                                    Navigator.of(
                                      dialogContext,
                                    ).pop(
                                      true,
                                    );
                                  }

                                  return;
                                }

                                throw Exception(
                                  result["message"] ??
                                      "Failed to update income",
                                );
                              } catch (error) {
                                print(
                                  "UPDATE INCOME ERROR: $error",
                                );

                                if (!dialogContext
                                    .mounted) {
                                  return;
                                }

                                setDialogState(
                                  () {
                                    isUpdating =
                                        false;
                                  },
                                );

                                ScaffoldMessenger.of(
                                  context,
                                ).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      "Error: $error",
                                    ),
                                  ),
                                );
                              }
                            },
                  child: Text(
                    isUpdating
                        ? "Updating..."
                        : "Update",
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    sourceController.dispose();
    amountController.dispose();
    descriptionController.dispose();

    if (updated == true &&
        mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            "Income updated successfully",
          ),
        ),
      );

      await _refreshDashboard();
    }
  }

  // ============================================================
  // EXPENSE OPTIONS
  // ============================================================

  void _showExpenseOptions(
    Map<String, dynamic> expense,
  ) {
    final expenseId =
        expense["_id"]?.toString() ??
            "";

    final title =
        expense["title"]?.toString() ??
            "Expense";

    showModalBottomSheet(
      context: context,
      shape:
          const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(
          top: Radius.circular(28),
        ),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding:
                const EdgeInsets.all(
              24,
            ),
            child: Column(
              mainAxisSize:
                  MainAxisSize.min,
              children: [
                Text(
                  title,
                  style:
                      const TextStyle(
                    fontSize: 20,
                    fontWeight:
                        FontWeight.bold,
                    color: Color(
                      0xFF146C43,
                    ),
                  ),
                ),
                const SizedBox(
                  height: 20,
                ),
                ListTile(
                  leading:
                      const CircleAvatar(
                    backgroundColor:
                        Color(
                      0xFFE8F5E9,
                    ),
                    child: Icon(
                      Icons
                          .edit_outlined,
                      color: Color(
                        0xFF146C43,
                      ),
                    ),
                  ),
                  title:
                      const Text(
                    "Edit Expense",
                    style: TextStyle(
                      fontWeight:
                          FontWeight.w600,
                    ),
                  ),
                  onTap: () async {
                    Navigator.pop(
                      context,
                    );

                    await _editExpense(
                      expense,
                    );
                  },
                ),
                ListTile(
                  leading:
                      const CircleAvatar(
                    backgroundColor:
                        Color(
                      0xFFFFEBEE,
                    ),
                    child: Icon(
                      Icons
                          .delete_outline,
                      color:
                          Colors.red,
                    ),
                  ),
                  title:
                      const Text(
                    "Delete Expense",
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight:
                          FontWeight.w600,
                    ),
                  ),
                  onTap: () async {
                    Navigator.pop(
                      context,
                    );

                    await _confirmDeleteExpense(
                      expenseId,
                      title,
                    );
                  },
                ),
                const SizedBox(
                  height: 10,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // INCOME OPTIONS
  // ============================================================

  void _showIncomeOptions(
    Map<String, dynamic> income,
  ) {
    final incomeId =
        income["_id"]?.toString() ??
            "";

    final title =
        income["title"]?.toString() ??
            income["source"]
                ?.toString() ??
            "Income";

    showModalBottomSheet(
      context: context,
      shape:
          const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(
          top: Radius.circular(28),
        ),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding:
                const EdgeInsets.all(
              24,
            ),
            child: Column(
              mainAxisSize:
                  MainAxisSize.min,
              children: [
                Text(
                  title,
                  style:
                      const TextStyle(
                    fontSize: 20,
                    fontWeight:
                        FontWeight.bold,
                    color: Color(
                      0xFF146C43,
                    ),
                  ),
                ),
                const SizedBox(
                  height: 20,
                ),
                ListTile(
                  leading:
                      const CircleAvatar(
                    backgroundColor:
                        Color(
                      0xFFE8F5E9,
                    ),
                    child: Icon(
                      Icons
                          .edit_outlined,
                      color: Color(
                        0xFF146C43,
                      ),
                    ),
                  ),
                  title:
                      const Text(
                    "Edit Income",
                    style: TextStyle(
                      fontWeight:
                          FontWeight.w600,
                    ),
                  ),
                  onTap: () async {
                    Navigator.pop(
                      context,
                    );

                    await _editIncome(
                      income,
                    );
                  },
                ),
                ListTile(
                  leading:
                      const CircleAvatar(
                    backgroundColor:
                        Color(
                      0xFFFFEBEE,
                    ),
                    child: Icon(
                      Icons
                          .delete_outline,
                      color:
                          Colors.red,
                    ),
                  ),
                  title:
                      const Text(
                    "Delete Income",
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight:
                          FontWeight.w600,
                    ),
                  ),
                  onTap: () async {
                    Navigator.pop(
                      context,
                    );

                    await _confirmDeleteIncome(
                      incomeId,
                      title,
                    );
                  },
                ),
                const SizedBox(
                  height: 10,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // ADD BOTTOM SHEET
  // ============================================================

  void _showAddBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape:
          const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(
          top: Radius.circular(28),
        ),
      ),
      builder: (context) {
        return Padding(
          padding:
              const EdgeInsets.all(24),
          child: Column(
            mainAxisSize:
                MainAxisSize.min,
            children: [
              const Text(
                "Add New",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight:
                      FontWeight.bold,
                  color: Color(
                    0xFF146C43,
                  ),
                ),
              ),
              const SizedBox(
                height: 30,
              ),
              Row(
                children: [
                  Expanded(
                    child:
                        ElevatedButton
                            .icon(
                      style:
                          ElevatedButton
                              .styleFrom(
                        backgroundColor:
                            Colors
                                .redAccent,
                        foregroundColor:
                            Colors.white,
                        minimumSize:
                            const Size(
                          0,
                          60,
                        ),
                      ),
                      icon:
                          const Icon(
                        Icons.remove,
                      ),
                      label:
                          const Text(
                        "Expense",
                      ),
                      onPressed:
                          () async {
                        Navigator.pop(
                          context,
                        );

                        await Navigator
                            .push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                const AddExpenseScreen(),
                          ),
                        );

                        await _refreshDashboard();
                      },
                    ),
                  ),
                  const SizedBox(
                    width: 16,
                  ),
                  Expanded(
                    child:
                        ElevatedButton
                            .icon(
                      style:
                          ElevatedButton
                              .styleFrom(
                        backgroundColor:
                            Colors.green,
                        foregroundColor:
                            Colors.white,
                        minimumSize:
                            const Size(
                          0,
                          60,
                        ),
                      ),
                      icon:
                          const Icon(
                        Icons.add,
                      ),
                      label:
                          const Text(
                        "Income",
                      ),
                      onPressed:
                          () async {
                        Navigator.pop(
                          context,
                        );

                        await Navigator
                            .push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                const AddIncomeScreen(),
                          ),
                        );

                        await _refreshDashboard();
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(
                height: 20,
              ),
            ],
          ),
        );
      },
    );
  }

  // ============================================================
  // FORMAT MONEY
  // ============================================================

  String _formatAmount(
    double amount,
  ) {
    return "Rs. ${amount.toStringAsFixed(0)}";
  }

  // ============================================================
  // TRANSACTION ICON
  // ============================================================

  IconData _getExpenseIcon(
    String category,
  ) {
    final value =
        category.toLowerCase();

    if (value.contains("food") ||
        value.contains("grocery") ||
        value.contains("groceries")) {
      return Icons.shopping_cart;
    }

    if (value.contains("transport") ||
        value.contains("travel") ||
        value.contains("fuel")) {
      return Icons.directions_car;
    }

    if (value.contains("shopping")) {
      return Icons.shopping_bag;
    }

    if (value.contains("health") ||
        value.contains("medical")) {
      return Icons.health_and_safety;
    }

    if (value.contains("education")) {
      return Icons.school;
    }

    if (value.contains("bills") ||
        value.contains("bill")) {
      return Icons.receipt_long;
    }

    if (value
        .contains("entertainment")) {
      return Icons.movie;
    }

    return Icons.receipt_long;
  }

  // ============================================================
  // EXPENSE ICON COLOR
  // ============================================================

  Color _getExpenseIconColor(
    String category,
  ) {
    final value =
        category.toLowerCase();

    if (value.contains("food") ||
        value.contains("grocery") ||
        value.contains("groceries")) {
      return Colors.orange;
    }

    if (value.contains("transport") ||
        value.contains("travel") ||
        value.contains("fuel")) {
      return Colors.blue;
    }

    if (value.contains("shopping")) {
      return Colors.purple;
    }

    if (value.contains("health") ||
        value.contains("medical")) {
      return Colors.red;
    }

    if (value.contains("education")) {
      return Colors.indigo;
    }

    if (value.contains("bills") ||
        value.contains("bill")) {
      return Colors.teal;
    }

    if (value
        .contains("entertainment")) {
      return Colors.pink;
    }

    return Colors.orange;
  }

  // ============================================================
  // FORMAT DATE
  // ============================================================

  String _formatDate(
    dynamic value,
  ) {
    if (value == null) {
      return "";
    }

    try {
      final date =
          DateTime.parse(
        value.toString(),
      );

      return DateFormat(
        "dd MMM yyyy",
      ).format(date);
    } catch (_) {
      return "";
    }
  }

  // ============================================================
  // BUILD RECENT TRANSACTIONS
  // ============================================================

  Widget
      _buildRecentTransactions() {
    if (isLoadingTransactions) {
      return const Center(
        child: Padding(
          padding:
              EdgeInsets.all(20),
          child:
              CircularProgressIndicator(
            color:
                Color(0xFF146C43),
          ),
        ),
      );
    }

    final List<
            Map<String, dynamic>>
        transactions = [];

    for (final expense
        in recentExpenses) {
      final item =
          Map<String, dynamic>.from(
        expense,
      );

      transactions.add({
        "type": "expense",
        "data": item,
        "date":
            _parseTransactionDate(
          item["date"],
        ),
      });
    }

    for (final income
        in recentIncome) {
      final item =
          Map<String, dynamic>.from(
        income,
      );

      transactions.add({
        "type": "income",
        "data": item,
        "date":
            _parseTransactionDate(
          item["date"],
        ),
      });
    }

    transactions.sort(
      (a, b) =>
          (b["date"] as DateTime)
              .compareTo(
        a["date"] as DateTime,
      ),
    );

    if (transactions.isEmpty) {
      return Container(
        width: double.infinity,
        padding:
            const EdgeInsets.all(
          24,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius:
              BorderRadius.circular(
            18,
          ),
        ),
        child: const Column(
          children: [
            Icon(
              Icons
                  .receipt_long_outlined,
              size: 42,
              color: Colors.grey,
            ),
            SizedBox(height: 10),
            Text(
              "No transactions yet",
              style: TextStyle(
                color: Colors.grey,
                fontSize: 16,
                fontWeight:
                    FontWeight.w500,
              ),
            ),
            SizedBox(height: 5),
            Text(
              "Your income and expenses will appear here.",
              textAlign:
                  TextAlign.center,
              style: TextStyle(
                color: Colors.grey,
                fontSize: 13,
              ),
            ),
          ],
        ),
      );
    }

    final visibleTransactions =
        transactions
            .take(5)
            .toList();

    return Column(
      children:
          visibleTransactions
              .map<Widget>(
        (transaction) {
          final type =
              transaction["type"];

          final data =
              transaction["data"]
                  as Map<String,
                      dynamic>;

          final isIncome =
              type == "income";

          final title =
              data["title"]
                      ?.toString() ??
                  (isIncome
                      ? data["source"]
                              ?.toString() ??
                          "Income"
                      : "Expense");

          final category =
              isIncome
                  ? data["source"]
                          ?.toString() ??
                      "Income"
                  : data["category"]
                          ?.toString() ??
                      "Other";

          final amount =
              double.tryParse(
                data["amount"]
                        ?.toString() ??
                    "0",
              ) ??
              0;

          final formattedDate =
              _formatDate(
            data["date"],
          );

          return GestureDetector(
            onTap: () {
              if (isIncome) {
                _showIncomeOptions(
                  data,
                );
              } else {
                _showExpenseOptions(
                  data,
                );
              }
            },
            child:
                TransactionTile(
              icon: isIncome
                  ? Icons
                      .arrow_downward
                  : _getExpenseIcon(
                      category,
                    ),
              iconColor: isIncome
                  ? Colors.green
                  : _getExpenseIconColor(
                      category,
                    ),
              title: title,
              category: category,
              amount: amount
                  .toStringAsFixed(0),
              date: formattedDate,
              isExpense: !isIncome,
            ),
          );
        },
      ).toList(),
    );
  }

  // ============================================================
  // PARSE TRANSACTION DATE
  // ============================================================

  DateTime _parseTransactionDate(
    dynamic value,
  ) {
    if (value == null) {
      return DateTime(2000);
    }

    try {
      return DateTime.parse(
        value.toString(),
      );
    } catch (_) {
      return DateTime(2000);
    }
  }

  // ============================================================
  // OPEN GOALS
  // ============================================================

  Future<void>
      _openGoalsScreen() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            const GoalsScreen(),
      ),
    );

    // Refresh goals when user comes back
    // after creating/updating/deleting a goal.
    await _refreshDashboard();
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      backgroundColor:
          const Color(
        0xFFFBECCF,
      ),

      // ========================================================
      // BOTTOM NAVIGATION
      // ========================================================

      bottomNavigationBar:
          DashboardBottomNav(
        currentIndex:
            currentIndex,
        onTap: (index) async {
          setState(() {
            currentIndex = index;
          });

          switch (index) {
            case 0:
              break;

            case 1:
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      const ReportsScreen(),
                ),
              );

              if (mounted) {
                await _refreshDashboard();
              }

              break;

            case 2:
              _showAddBottomSheet();
              break;

            case 3:
              await _openGoalsScreen();
              break;

            case 4:
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      const ProfileScreen(),
                ),
              );

              if (mounted) {
                await _refreshDashboard();
              }

              break;
          }
        },
      ),

      // ========================================================
      // BODY
      // ========================================================

      body: SafeArea(
        child: RefreshIndicator(
          onRefresh:
              _refreshDashboard,
          child:
              SingleChildScrollView(
            physics:
                const AlwaysScrollableScrollPhysics(),
            padding:
                const EdgeInsets.all(
              20,
            ),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,
              children: [
                // =================================================
                // GREETING
                // =================================================

                const GreetingSection(
                  userName: "Areeba",
                ),

                const SizedBox(
                  height: 24,
                ),

                // =================================================
                // BALANCE
                // =================================================

                isLoading
                    ? const Center(
                        child:
                            CircularProgressIndicator(
                          color: Color(
                            0xFF146C43,
                          ),
                        ),
                      )
                    : BalanceCard(
                        balance:
                            balance,
                      ),

                const SizedBox(
                  height: 22,
                ),

                // =================================================
                // INCOME / EXPENSE
                // =================================================

                Row(
                  children: [
                    Expanded(
                      child:
                          IncomeExpenseCard(
                        title:
                            "Income",
                        amount:
                            _formatAmount(
                          totalIncome,
                        ),
                        icon: Icons
                            .arrow_downward,
                        color:
                            Colors.green,
                      ),
                    ),
                    const SizedBox(
                      width: 16,
                    ),
                    Expanded(
                      child:
                          IncomeExpenseCard(
                        title:
                            "Expense",
                        amount:
                            _formatAmount(
                          totalExpenses,
                        ),
                        icon: Icons
                            .arrow_upward,
                        color:
                            Colors.red,
                      ),
                    ),
                  ],
                ),

                const SizedBox(
                  height: 22,
                ),

                // =================================================
                // FINANCIAL HEALTH - DYNAMIC
                // =================================================

                FinancialHealthCard(
                  score:
                      financialHealthScore,
                ),

                const SizedBox(
                  height: 22,
                ),

                // =================================================
                // SAVINGS GOAL - DYNAMIC
                // =================================================

                isLoadingGoals
                    ? const Center(
                        child: Padding(
                          padding:
                              EdgeInsets
                                  .all(
                            20,
                          ),
                          child:
                              CircularProgressIndicator(
                            color: Color(
                              0xFF146C43,
                            ),
                          ),
                        ),
                      )
                    : goals.isEmpty
                        ? Container(
                            width:
                                double
                                    .infinity,
                            padding:
                                const EdgeInsets
                                    .all(
                              22,
                            ),
                            decoration:
                                BoxDecoration(
                              color:
                                  Colors
                                      .white,
                              borderRadius:
                                  BorderRadius
                                      .circular(
                                22,
                              ),
                              boxShadow:
                                  const [
                                BoxShadow(
                                  color:
                                      Colors.black12,
                                  blurRadius:
                                      8,
                                ),
                              ],
                            ),
                            child:
                                Column(
                              children: [
                                const Icon(
                                  Icons
                                      .flag_outlined,
                                  size:
                                      42,
                                  color:
                                      Color(
                                    0xFFD4AF37,
                                  ),
                                ),
                                const SizedBox(
                                  height:
                                      10,
                                ),
                                const Text(
                                  "No Savings Goal Yet",
                                  style:
                                      TextStyle(
                                    fontSize:
                                        18,
                                    fontWeight:
                                        FontWeight.bold,
                                    color:
                                        Color(
                                      0xFF146C43,
                                    ),
                                  ),
                                ),
                                const SizedBox(
                                  height:
                                      6,
                                ),
                                const Text(
                                  "Create a savings goal to start tracking your progress.",
                                  textAlign:
                                      TextAlign.center,
                                  style:
                                      TextStyle(
                                    color:
                                        Colors.grey,
                                  ),
                                ),
                                const SizedBox(
                                  height:
                                      16,
                                ),
                                ElevatedButton.icon(
                                  onPressed:
                                      _openGoalsScreen,
                                  style:
                                      ElevatedButton.styleFrom(
                                    backgroundColor:
                                        const Color(
                                      0xFF146C43,
                                    ),
                                    foregroundColor:
                                        Colors.white,
                                  ),
                                  icon:
                                      const Icon(
                                    Icons.add,
                                  ),
                                  label:
                                      const Text(
                                    "Create Goal",
                                  ),
                                ),
                              ],
                            ),
                          )
                        : GestureDetector(
                            onTap:
                                _openGoalsScreen,
                            child:
                                SavingsGoalCard(
                              progress:
                                  goalProgress,
                              currentAmount:
                                  goalCurrentAmount.round(),
                              goalAmount:
                                  goalTargetAmount.round(),
                            ),
                          ),

                const SizedBox(
                  height: 25,
                ),

                // =================================================
                // QUICK ACTIONS
                // =================================================

                const Text(
                  "Quick Actions",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),

                const SizedBox(
                  height: 16,
                ),

                Row(
                  children: [
                    Expanded(
                      child:
                          QuickActionCard(
                        icon: Icons
                            .remove_circle_outline,
                        title:
                            "Expense",
                        onTap:
                            () async {
                          await Navigator
                              .push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (context) =>
                                      const AddExpenseScreen(),
                            ),
                          );

                          await _refreshDashboard();
                        },
                      ),
                    ),
                    const SizedBox(
                      width: 12,
                    ),
                    Expanded(
                      child:
                          QuickActionCard(
                        icon: Icons
                            .add_circle_outline,
                        title:
                            "Income",
                        onTap:
                            () async {
                          await Navigator
                              .push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (context) =>
                                      const AddIncomeScreen(),
                            ),
                          );

                          await _refreshDashboard();
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(
                  height: 14,
                ),

                Row(
                  children: [
                    Expanded(
                      child:
                          QuickActionCard(
                        icon: Icons
                            .flag_outlined,
                        title:
                            "Goals",
                        onTap:
                            _openGoalsScreen,
                      ),
                    ),
                    const SizedBox(
                      width: 12,
                    ),
                    Expanded(
                      child:
                          QuickActionCard(
                        icon: Icons
                            .bar_chart,
                        title:
                            "Reports",
                        onTap: () {
                          Navigator
                              .push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (context) =>
                                      const ReportsScreen(),
                            ),
                          )
                              .then(
                            (_) =>
                                _refreshDashboard(),
                          );
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(
                  height: 28,
                ),

                // =================================================
                // RECENT TRANSACTIONS
                // =================================================

                const Text(
                  "Recent Transactions",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),

                const SizedBox(
                  height: 8,
                ),

                const Text(
                  "Tap a transaction to edit or delete it.",
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(
                  height: 16,
                ),

                _buildRecentTransactions(),

                const SizedBox(
                  height: 24,
                ),

                // =================================================
                // BEE TIP
                // =================================================

                BeeTipCard(
                  tip:
                      randomBeeTip,
                ),

                const SizedBox(
                  height: 30,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}