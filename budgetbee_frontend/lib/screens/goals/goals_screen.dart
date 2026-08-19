import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'widgets/add_goal_button.dart';
import 'widgets/goal_card.dart';

class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key});

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

// ============================================================
// GOAL MODEL
// ============================================================

class _Goal {
  final String id;
  String title;
  int savedAmount;
  int targetAmount;
  String deadline;
  IconData icon;
  Color iconColor;

  _Goal({
    required this.id,
    required this.title,
    required this.savedAmount,
    required this.targetAmount,
    required this.deadline,
    required this.icon,
    required this.iconColor,
  });

  double get progress {
    if (targetAmount <= 0) {
      return 0.0;
    }

    final value = savedAmount / targetAmount;

    if (value < 0.0) {
      return 0.0;
    }

    if (value > 1.0) {
      return 1.0;
    }

    return value;
  }

  factory _Goal.fromJson(Map<String, dynamic> json) {
    final saved = json["savedAmount"];
    final target = json["targetAmount"];

    final String iconName =
        json["icon"]?.toString().toLowerCase() ?? "laptop";

    return _Goal(
      id: json["_id"]?.toString() ??
          json["id"]?.toString() ??
          "",
      title: json["title"]?.toString() ?? "Untitled Goal",
      savedAmount: saved is num ? saved.toInt() : 0,
      targetAmount: target is num ? target.toInt() : 0,
      deadline: _formatDeadline(json["deadline"]),
      icon: _getIconFromName(iconName),
      iconColor: _getColorFromName(
        json["iconColor"]?.toString().toLowerCase() ?? "blue",
      ),
    );
  }

  static String _formatDeadline(dynamic value) {
    if (value == null || value.toString().isEmpty) {
      return "No deadline";
    }

    try {
      final date = DateTime.parse(value.toString());

      return "${date.day.toString().padLeft(2, '0')} "
          "${_monthName(date.month)} "
          "${date.year}";
    } catch (_) {
      return value.toString();
    }
  }

  static String _monthName(int month) {
    const months = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec",
    ];

    if (month < 1 || month > 12) {
      return "";
    }

    return months[month - 1];
  }

  static IconData _getIconFromName(String value) {
    switch (value) {
      case "travel":
      case "flight":
        return Icons.flight_takeoff;

      case "phone":
      case "iphone":
        return Icons.phone_iphone;

      case "home":
        return Icons.home_outlined;

      case "car":
        return Icons.directions_car;

      case "education":
        return Icons.school_outlined;

      case "wedding":
        return Icons.favorite_outline;

      case "emergency":
        return Icons.health_and_safety_outlined;

      case "laptop":
      default:
        return Icons.laptop_mac;
    }
  }

  static Color _getColorFromName(String value) {
    switch (value) {
      case "orange":
        return Colors.orange;

      case "green":
        return Colors.green;

      case "purple":
        return Colors.purple;

      case "red":
        return Colors.red;

      case "teal":
        return Colors.teal;

      case "pink":
        return Colors.pink;

      case "blue":
      default:
        return Colors.blue;
    }
  }
}

// ============================================================
// GOALS SCREEN
// ============================================================

class _GoalsScreenState extends State<GoalsScreen> {
  final List<_Goal> goals = [];

  bool isLoading = true;
  bool isCreating = false;
  bool isAddingSavings = false;
  bool isDeleting = false;

  String? errorMessage;

  static const String baseUrl = "http://192.168.1.5:5000";

  // ============================================================
  // INIT
  // ============================================================

  @override
  void initState() {
    super.initState();
    fetchGoals();
  }

  // ============================================================
  // GET TOKEN
  // ============================================================

  Future<String> _getToken() async {
    final prefs = await SharedPreferences.getInstance();

    final token = prefs.getString("token");

    if (token == null || token.isEmpty) {
      throw Exception(
        "Login session expired. Please login again.",
      );
    }

    return token;
  }

  // ============================================================
  // FETCH GOALS
  // ============================================================

  Future<void> fetchGoals() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final token = await _getToken();

      final response = await http.get(
        Uri.parse("$baseUrl/api/goals"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      debugPrint("====================================");
      debugPrint("GET GOALS STATUS: ${response.statusCode}");
      debugPrint("GET GOALS RESPONSE: ${response.body}");
      debugPrint("====================================");

      if (response.body.isEmpty) {
        throw Exception("Empty response from server.");
      }

      final dynamic decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception("Invalid response format from server.");
      }

      final result = decoded;

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          result["success"] == true) {
        final dynamic rawData = result["data"];

        final List<dynamic> data =
            rawData is List ? rawData : [];

        final List<_Goal> loadedGoals = [];

        for (final item in data) {
          if (item is Map<String, dynamic>) {
            loadedGoals.add(
              _Goal.fromJson(item),
            );
          }
        }

        if (!mounted) return;

        setState(() {
          goals
            ..clear()
            ..addAll(loadedGoals);

          isLoading = false;
        });
      } else {
        throw Exception(
          result["message"]?.toString() ??
              "Failed to load savings goals.",
        );
      }
    } catch (error) {
      debugPrint("GET GOALS ERROR: $error");

      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = error.toString();
      });
    }
  }

  // ============================================================
  // CREATE GOAL
  // ============================================================

  Future<bool> createGoal({
    required String title,
    required int targetAmount,
    required int savedAmount,
    required DateTime? deadline,
    required String icon,
    required String iconColor,
  }) async {
    if (isCreating) {
      return false;
    }

    setState(() {
      isCreating = true;
    });

    try {
      final token = await _getToken();

      final body = {
        "title": title,
        "targetAmount": targetAmount,
        "savedAmount": savedAmount,
        "deadline": deadline?.toIso8601String(),
        "icon": icon,
        "iconColor": iconColor,
      };

      debugPrint("CREATE GOAL BODY: ${jsonEncode(body)}");

      final response = await http.post(
        Uri.parse("$baseUrl/api/goals"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode(body),
      );

      debugPrint("CREATE GOAL STATUS: ${response.statusCode}");
      debugPrint("CREATE GOAL RESPONSE: ${response.body}");

      if (response.body.isEmpty) {
        throw Exception("Empty response from server.");
      }

      final dynamic decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception("Invalid response format from server.");
      }

      final result = decoded;

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          result["success"] == true) {
        if (!mounted) return true;

        Navigator.of(context).pop();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result["message"]?.toString() ??
                  "Goal created successfully!",
            ),
          ),
        );

        await fetchGoals();

        return true;
      }

      throw Exception(
        result["message"]?.toString() ??
            "Failed to create goal.",
      );
    } catch (error) {
      debugPrint("CREATE GOAL ERROR: $error");

      if (!mounted) return false;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Error: $error",
          ),
        ),
      );

      return false;
    } finally {
      if (mounted) {
        setState(() {
          isCreating = false;
        });
      }
    }
  }

  // ============================================================
  // DELETE GOAL
  // ============================================================

  Future<void> deleteGoal(_Goal goal) async {
    if (isDeleting) return;

    setState(() {
      isDeleting = true;
    });

    try {
      final token = await _getToken();

      final response = await http.delete(
        Uri.parse("$baseUrl/api/goals/${goal.id}"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      debugPrint("DELETE GOAL STATUS: ${response.statusCode}");
      debugPrint("DELETE GOAL RESPONSE: ${response.body}");

      if (response.body.isEmpty) {
        throw Exception("Empty response from server.");
      }

      final dynamic decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception("Invalid response format from server.");
      }

      final result = decoded;

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          result["success"] == true) {
        if (!mounted) return;

        setState(() {
          goals.removeWhere(
            (item) => item.id == goal.id,
          );
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result["message"]?.toString() ??
                  "Goal deleted successfully.",
            ),
          ),
        );
      } else {
        throw Exception(
          result["message"]?.toString() ??
              "Failed to delete goal.",
        );
      }
    } catch (error) {
      debugPrint("DELETE GOAL ERROR: $error");

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Error: $error",
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isDeleting = false;
        });
      }
    }
  }

  // ============================================================
  // ADD SAVINGS
  // ============================================================

  Future<void> addSavings(
    _Goal goal,
    int amount,
  ) async {
    if (isAddingSavings) return;

    setState(() {
      isAddingSavings = true;
    });

    try {
      final token = await _getToken();

      final newSavedAmount =
          goal.savedAmount + amount;

      if (newSavedAmount > goal.targetAmount) {
        throw Exception(
          "Amount exceeds the remaining goal.",
        );
      }

      final body = {
        "title": goal.title,
        "targetAmount": goal.targetAmount,
        "savedAmount": newSavedAmount,
        "deadline": _deadlineToIso(goal.deadline),
        "icon": _iconNameFromIcon(goal.icon),
        "iconColor": _colorNameFromColor(goal.iconColor),
      };

      debugPrint(
        "UPDATE GOAL BODY: ${jsonEncode(body)}",
      );

      final response = await http.put(
        Uri.parse("$baseUrl/api/goals/${goal.id}"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode(body),
      );

      debugPrint(
        "UPDATE GOAL STATUS: ${response.statusCode}",
      );

      debugPrint(
        "UPDATE GOAL RESPONSE: ${response.body}",
      );

      if (response.body.isEmpty) {
        throw Exception("Empty response from server.");
      }

      final dynamic decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception("Invalid response format from server.");
      }

      final result = decoded;

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          result["success"] == true) {
        if (!mounted) return;

        Navigator.of(context).pop();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "Savings added successfully!",
            ),
          ),
        );

        await fetchGoals();
      } else {
        throw Exception(
          result["message"]?.toString() ??
              "Failed to update goal.",
        );
      }
    } catch (error) {
      debugPrint("ADD SAVINGS ERROR: $error");

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Error: $error",
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isAddingSavings = false;
        });
      }
    }
  }

  // ============================================================
  // DEADLINE TO ISO
  // ============================================================

  String? _deadlineToIso(String deadline) {
    if (deadline == "No deadline") {
      return null;
    }

    try {
      final parts = deadline.split(" ");

      if (parts.length != 3) {
        return null;
      }

      final day = int.parse(parts[0]);
      final month = _monthNumber(parts[1]);
      final year = int.parse(parts[2]);

      return DateTime(
        year,
        month,
        day,
      ).toIso8601String();
    } catch (_) {
      return null;
    }
  }

  int _monthNumber(String month) {
    const months = {
      "Jan": 1,
      "Feb": 2,
      "Mar": 3,
      "Apr": 4,
      "May": 5,
      "Jun": 6,
      "Jul": 7,
      "Aug": 8,
      "Sep": 9,
      "Oct": 10,
      "Nov": 11,
      "Dec": 12,
    };

    return months[month] ?? 1;
  }

  // ============================================================
  // ICON NAME
  // ============================================================

  String _iconNameFromIcon(IconData icon) {
    if (icon == Icons.flight_takeoff) {
      return "travel";
    }

    if (icon == Icons.phone_iphone) {
      return "phone";
    }

    if (icon == Icons.home_outlined) {
      return "home";
    }

    if (icon == Icons.directions_car) {
      return "car";
    }

    if (icon == Icons.school_outlined) {
      return "education";
    }

    if (icon == Icons.favorite_outline) {
      return "wedding";
    }

    if (icon == Icons.health_and_safety_outlined) {
      return "emergency";
    }

    return "laptop";
  }

  // ============================================================
  // COLOR NAME
  // ============================================================

  String _colorNameFromColor(Color color) {
    if (color == Colors.orange) {
      return "orange";
    }

    if (color == Colors.green) {
      return "green";
    }

    if (color == Colors.purple) {
      return "purple";
    }

    if (color == Colors.red) {
      return "red";
    }

    if (color == Colors.teal) {
      return "teal";
    }

    if (color == Colors.pink) {
      return "pink";
    }

    return "blue";
  }

  // ============================================================
  // FORMAT AMOUNT
  // ============================================================

  String formatAmount(num amount) {
    if (amount >= 1000000) {
      return "Rs.${(amount / 1000000).toStringAsFixed(1)}M";
    }

    if (amount >= 1000) {
      return "Rs.${(amount / 1000).toStringAsFixed(1)}K";
    }

    return "Rs.${amount.toStringAsFixed(0)}";
  }

  // ============================================================
  // TOTAL TARGET
  // ============================================================

  int get totalTarget {
    int total = 0;

    for (final goal in goals) {
      total += goal.targetAmount;
    }

    return total;
  }

  // ============================================================
  // TOTAL SAVED
  // ============================================================

  int get totalSaved {
    int total = 0;

    for (final goal in goals) {
      total += goal.savedAmount;
    }

    return total;
  }

  // ============================================================
  // OVERALL PROGRESS
  // ============================================================

  double get overallProgress {
    if (totalTarget <= 0) {
      return 0.0;
    }

    final double progress =
        totalSaved / totalTarget;

    if (progress < 0.0) {
      return 0.0;
    }

    if (progress > 1.0) {
      return 1.0;
    }

    return progress;
  }

  // ============================================================
  // ADD GOAL DIALOG
  // ============================================================

  void showAddGoalDialog() {
    final titleController =
        TextEditingController();

    final targetController =
        TextEditingController();

    final savedController =
        TextEditingController(text: "0");

    DateTime? selectedDeadline;

    String selectedIcon = "laptop";
    String selectedColor = "blue";

    showDialog(
      context: context,
      barrierDismissible: !isCreating,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (
            context,
            setDialogState,
          ) {
            return AlertDialog(
              backgroundColor:
                  const Color(0xFFFBECCF),
              shape:
                  RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.circular(24),
              ),
              title: const Text(
                "Create Savings Goal",
                style: TextStyle(
                  color: Color(0xFF146C43),
                  fontWeight: FontWeight.bold,
                ),
              ),
              content:
                  SingleChildScrollView(
                child: Column(
                  children: [
                    TextField(
                      controller:
                          titleController,
                      decoration:
                          InputDecoration(
                        labelText: "Goal Name",
                        prefixIcon:
                            const Icon(
                          Icons.flag_outlined,
                          color:
                              Color(0xFF146C43),
                        ),
                        filled: true,
                        fillColor:
                            Colors.white,
                        border:
                            OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(
                            16,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    TextField(
                      controller:
                          targetController,
                      keyboardType:
                          TextInputType.number,
                      decoration:
                          InputDecoration(
                        labelText:
                            "Target Amount",
                        prefixIcon:
                            const Icon(
                          Icons
                              .savings_outlined,
                          color:
                              Color(0xFF146C43),
                        ),
                        filled: true,
                        fillColor:
                            Colors.white,
                        border:
                            OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(
                            16,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    TextField(
                      controller:
                          savedController,
                      keyboardType:
                          TextInputType.number,
                      decoration:
                          InputDecoration(
                        labelText:
                            "Already Saved",
                        prefixIcon:
                            const Icon(
                          Icons
                              .account_balance_wallet_outlined,
                          color:
                              Color(0xFF146C43),
                        ),
                        filled: true,
                        fillColor:
                            Colors.white,
                        border:
                            OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(
                            16,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    TextField(
                      readOnly: true,
                      controller:
                          TextEditingController(
                        text: selectedDeadline ==
                                null
                            ? ""
                            : "${selectedDeadline!.day.toString().padLeft(2, '0')} "
                                "${_monthName(selectedDeadline!.month)} "
                                "${selectedDeadline!.year}",
                      ),
                      onTap: () async {
                        final picked =
                            await showDatePicker(
                          context: context,
                          initialDate:
                              DateTime.now(),
                          firstDate:
                              DateTime.now(),
                          lastDate:
                              DateTime(2100),
                        );

                        if (picked != null) {
                          setDialogState(() {
                            selectedDeadline =
                                picked;
                          });
                        }
                      },
                      decoration:
                          InputDecoration(
                        labelText:
                            "Target Date",
                        prefixIcon:
                            const Icon(
                          Icons
                              .calendar_month_outlined,
                          color:
                              Color(0xFF146C43),
                        ),
                        filled: true,
                        fillColor:
                            Colors.white,
                        border:
                            OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(
                            16,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    Align(
                      alignment:
                          Alignment.centerLeft,
                      child: Text(
                        "Choose Icon",
                        style: TextStyle(
                          fontWeight:
                              FontWeight.w600,
                          color:
                              Colors.grey.shade700,
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        _iconChoice(
                          "laptop",
                          Icons.laptop_mac,
                          Colors.blue,
                          selectedIcon,
                          (value) {
                            setDialogState(() {
                              selectedIcon =
                                  value;
                              selectedColor =
                                  "blue";
                            });
                          },
                        ),

                        _iconChoice(
                          "travel",
                          Icons.flight_takeoff,
                          Colors.orange,
                          selectedIcon,
                          (value) {
                            setDialogState(() {
                              selectedIcon =
                                  value;
                              selectedColor =
                                  "orange";
                            });
                          },
                        ),

                        _iconChoice(
                          "phone",
                          Icons.phone_iphone,
                          Colors.green,
                          selectedIcon,
                          (value) {
                            setDialogState(() {
                              selectedIcon =
                                  value;
                              selectedColor =
                                  "green";
                            });
                          },
                        ),

                        _iconChoice(
                          "home",
                          Icons.home_outlined,
                          Colors.purple,
                          selectedIcon,
                          (value) {
                            setDialogState(() {
                              selectedIcon =
                                  value;
                              selectedColor =
                                  "purple";
                            });
                          },
                        ),

                        _iconChoice(
                          "car",
                          Icons.directions_car,
                          Colors.red,
                          selectedIcon,
                          (value) {
                            setDialogState(() {
                              selectedIcon =
                                  value;
                              selectedColor =
                                  "red";
                            });
                          },
                        ),

                        _iconChoice(
                          "education",
                          Icons.school_outlined,
                          Colors.teal,
                          selectedIcon,
                          (value) {
                            setDialogState(() {
                              selectedIcon =
                                  value;
                              selectedColor =
                                  "teal";
                            });
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isCreating
                      ? null
                      : () {
                          Navigator.pop(
                            dialogContext,
                          );
                        },
                  child:
                      const Text("Cancel"),
                ),

                ElevatedButton(
                  style:
                      ElevatedButton.styleFrom(
                    backgroundColor:
                        const Color(
                      0xFF146C43,
                    ),
                    foregroundColor:
                        Colors.white,
                    shape:
                        RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(
                        14,
                      ),
                    ),
                  ),
                  onPressed: isCreating
                      ? null
                      : () async {
                          final title =
                              titleController
                                  .text
                                  .trim();

                          final target =
                              int.tryParse(
                            targetController
                                .text
                                .trim(),
                          );

                          final saved =
                              int.tryParse(
                            savedController
                                .text
                                .trim(),
                          );

                          if (title.isEmpty ||
                              target == null ||
                              target <= 0) {
                            ScaffoldMessenger
                                    .of(context)
                                .showSnackBar(
                              const SnackBar(
                                content: Text(
                                  "Please enter a valid goal name and target amount.",
                                ),
                              ),
                            );
                            return;
                          }

                          final savedAmount =
                              saved == null ||
                                      saved < 0
                                  ? 0
                                  : saved;

                          if (savedAmount >
                              target) {
                            ScaffoldMessenger
                                    .of(context)
                                .showSnackBar(
                              const SnackBar(
                                content: Text(
                                  "Saved amount cannot be greater than target.",
                                ),
                              ),
                            );
                            return;
                          }

                          final success =
                              await createGoal(
                            title: title,
                            targetAmount:
                                target,
                            savedAmount:
                                savedAmount,
                            deadline:
                                selectedDeadline,
                            icon:
                                selectedIcon,
                            iconColor:
                                selectedColor,
                          );

                          if (success) {
                            titleController
                                .dispose();
                            targetController
                                .dispose();
                            savedController
                                .dispose();
                          }
                        },
                  child: isCreating
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child:
                              CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          "Create Goal",
                        ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ============================================================
  // ICON CHOICE
  // ============================================================

  Widget _iconChoice(
    String value,
    IconData icon,
    Color color,
    String selectedValue,
    ValueChanged<String> onSelected,
  ) {
    final isSelected =
        value == selectedValue;

    return GestureDetector(
      onTap: () {
        onSelected(value);
      },
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: isSelected
              ? color.withOpacity(0.15)
              : Colors.white,
          borderRadius:
              BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? color
                : Colors.grey.shade300,
            width:
                isSelected ? 2 : 1,
          ),
        ),
        child: Icon(
          icon,
          color: color,
        ),
      ),
    );
  }

  // ============================================================
  // ADD SAVINGS DIALOG
  // ============================================================

  void showAddSavingsDialog(
    _Goal goal,
  ) {
    final amountController =
        TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(20),
          ),
          title: Text(
            "Add to ${goal.title}",
            style: const TextStyle(
              color: Color(0xFF146C43),
              fontWeight: FontWeight.bold,
            ),
          ),
          content: TextField(
            controller:
                amountController,
            keyboardType:
                TextInputType.number,
            decoration:
                InputDecoration(
              labelText: "Amount",
              prefixText: "Rs. ",
              filled: true,
              fillColor:
                  const Color(0xFFFBECCF),
              border:
                  OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(
                  16,
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                );
              },
              child:
                  const Text("Cancel"),
            ),
            ElevatedButton(
              style:
                  ElevatedButton.styleFrom(
                backgroundColor:
                    const Color(0xFF146C43),
                foregroundColor:
                    Colors.white,
              ),
              onPressed: isAddingSavings
                  ? null
                  : () async {
                      final amount =
                          int.tryParse(
                        amountController
                            .text
                            .trim(),
                      );

                      if (amount == null ||
                          amount <= 0) {
                        ScaffoldMessenger
                                .of(context)
                            .showSnackBar(
                          const SnackBar(
                            content: Text(
                              "Please enter a valid amount.",
                            ),
                          ),
                        );
                        return;
                      }

                      final remaining =
                          goal.targetAmount -
                              goal.savedAmount;

                      if (amount >
                          remaining) {
                        ScaffoldMessenger
                                .of(context)
                            .showSnackBar(
                          const SnackBar(
                            content: Text(
                              "Amount exceeds the remaining goal.",
                            ),
                          ),
                        );
                        return;
                      }

                      await addSavings(
                        goal,
                        amount,
                      );
                    },
              child: isAddingSavings
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child:
                          CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text("Add"),
            ),
          ],
        );
      },
    );
  }

  // ============================================================
  // DELETE CONFIRMATION
  // ============================================================

  void confirmDeleteGoal(
    _Goal goal,
  ) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(20),
          ),
          title:
              const Text(
            "Delete Goal?",
            style: TextStyle(
              fontWeight:
                  FontWeight.bold,
            ),
          ),
          content: Text(
            'Are you sure you want to delete "${goal.title}"?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                );
              },
              child:
                  const Text("Cancel"),
            ),
            TextButton(
              onPressed: isDeleting
                  ? null
                  : () async {
                      Navigator.pop(
                        dialogContext,
                      );

                      await deleteGoal(
                        goal,
                      );
                    },
              child: const Text(
                "Delete",
                style: TextStyle(
                  color: Colors.red,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // ============================================================
  // MONTH NAME
  // ============================================================

  String _monthName(int month) {
    const months = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec",
    ];

    if (month < 1 || month > 12) {
      return "";
    }

    return months[month - 1];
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
          const Color(0xFFFBECCF),

      appBar: AppBar(
        backgroundColor:
            const Color(0xFFFBECCF),
        elevation: 0,
        centerTitle: true,

        title: const Text(
          "Savings Goals",
          style: TextStyle(
            color: Color(0xFF146C43),
            fontWeight:
                FontWeight.bold,
          ),
        ),

        iconTheme:
            const IconThemeData(
          color: Color(0xFF146C43),
        ),

        actions: [
          IconButton(
            onPressed:
                isLoading
                    ? null
                    : fetchGoals,
            icon: const Icon(
              Icons.refresh,
            ),
          ),
        ],
      ),

      body: SafeArea(
        child: RefreshIndicator(
          color:
              const Color(0xFF146C43),

          onRefresh:
              fetchGoals,

          child:
              SingleChildScrollView(
            physics:
                const AlwaysScrollableScrollPhysics(),

            padding:
                const EdgeInsets.all(20),

            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                // ==================================================
                // ILLUSTRATION
                // ==================================================

                Center(
                  child:
                      Image.asset(
                    "assets/images/goals_bee.png",
                    height: 180,
                  ),
                ),

                const SizedBox(
                  height: 20,
                ),

                const Center(
                  child: Text(
                    "Turn Dreams Into Reality",
                    textAlign:
                        TextAlign.center,
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight:
                          FontWeight.bold,
                      color:
                          Color(0xFF146C43),
                    ),
                  ),
                ),

                const SizedBox(
                  height: 8,
                ),

                const Center(
                  child: Text(
                    "Create savings goals and stay motivated every day.",
                    textAlign:
                        TextAlign.center,
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 16,
                      height: 1.5,
                    ),
                  ),
                ),

                const SizedBox(
                  height: 30,
                ),

                // ==================================================
                // ERROR
                // ==================================================

                if (errorMessage != null)
                  Container(
                    width:
                        double.infinity,
                    padding:
                        const EdgeInsets.all(
                      16,
                    ),
                    margin:
                        const EdgeInsets.only(
                      bottom: 20,
                    ),
                    decoration:
                        BoxDecoration(
                      color:
                          Colors.red.shade50,
                      borderRadius:
                          BorderRadius.circular(
                        16,
                      ),
                    ),
                    child:
                        Column(
                      children: [
                        const Icon(
                          Icons
                              .error_outline,
                          color:
                              Colors.red,
                          size: 30,
                        ),

                        const SizedBox(
                          height: 8,
                        ),

                        Text(
                          "Unable to load goals.",
                          textAlign:
                              TextAlign.center,
                          style:
                              TextStyle(
                            color: Colors
                                .red
                                .shade700,
                            fontWeight:
                                FontWeight
                                    .w600,
                          ),
                        ),

                        const SizedBox(
                          height: 8,
                        ),

                        Text(
                          errorMessage!
                              .replaceFirst(
                            "Exception: ",
                            "",
                          ),
                          textAlign:
                              TextAlign.center,
                          style:
                              TextStyle(
                            color: Colors
                                .grey
                                .shade700,
                            fontSize: 13,
                          ),
                        ),

                        const SizedBox(
                          height: 12,
                        ),

                        ElevatedButton(
                          onPressed:
                              fetchGoals,
                          child:
                              const Text(
                            "Retry",
                          ),
                        ),
                      ],
                    ),
                  ),

                // ==================================================
                // LOADING
                // ==================================================

                if (isLoading)
                  const Padding(
                    padding:
                        EdgeInsets.symmetric(
                      vertical: 40,
                    ),
                    child:
                        Center(
                      child:
                          CircularProgressIndicator(
                        color:
                            Color(
                          0xFF146C43,
                        ),
                      ),
                    ),
                  ),

                // ==================================================
                // MAIN CONTENT
                // ==================================================

                if (!isLoading)
                  Column(
                    children: [
                      // ==================================================
                      // OVERVIEW
                      // ==================================================

                      Container(
                        width:
                            double.infinity,
                        padding:
                            const EdgeInsets.all(
                          22,
                        ),
                        decoration:
                            BoxDecoration(
                          color:
                              Colors.white,
                          borderRadius:
                              BorderRadius
                                  .circular(
                            24,
                          ),
                          boxShadow:
                              const [
                            BoxShadow(
                              blurRadius:
                                  10,
                              color:
                                  Colors.black12,
                            ),
                          ],
                        ),
                        child:
                            Column(
                          crossAxisAlignment:
                              CrossAxisAlignment
                                  .start,
                          children: [
                            const Text(
                              "Goals Overview",
                              style:
                                  TextStyle(
                                fontSize:
                                    22,
                                fontWeight:
                                    FontWeight
                                        .bold,
                              ),
                            ),

                            const SizedBox(
                              height: 20,
                            ),

                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment
                                      .spaceBetween,
                              children: [
                                _summaryItem(
                                  value:
                                      goals
                                          .length
                                          .toString(),
                                  label:
                                      "Active",
                                  color:
                                      const Color(
                                    0xFF146C43,
                                  ),
                                ),

                                _summaryItem(
                                  value:
                                      formatAmount(
                                    totalTarget,
                                  ),
                                  label:
                                      "Target",
                                  color:
                                      const Color(
                                    0xFFD4AF37,
                                  ),
                                ),

                                _summaryItem(
                                  value:
                                      "${(overallProgress * 100).round()}%",
                                  label:
                                      "Progress",
                                  color:
                                      Colors
                                          .green,
                                ),
                              ],
                            ),

                            const SizedBox(
                              height: 20,
                            ),

                            ClipRRect(
                              borderRadius:
                                  BorderRadius
                                      .circular(
                                20,
                              ),
                              child:
                                  LinearProgressIndicator(
                                minHeight:
                                    9,
                                value:
                                    overallProgress,
                                backgroundColor:
                                    Colors.grey
                                        .shade200,
                                valueColor:
                                    const AlwaysStoppedAnimation<
                                        Color>(
                                  Color(
                                    0xFF146C43,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(
                              height: 10,
                            ),

                            Text(
                              "${formatAmount(totalSaved)} saved of ${formatAmount(totalTarget)}",
                              style:
                                  TextStyle(
                                color: Colors
                                    .grey
                                    .shade600,
                                fontSize:
                                    14,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(
                        height: 28,
                      ),

                      // ==================================================
                      // CREATE NEW GOAL
                      // ==================================================

                      AddGoalButton(
                        onPressed:
                            showAddGoalDialog,
                      ),

                      const SizedBox(
                        height: 30,
                      ),

                      // ==================================================
                      // GOALS HEADING
                      // ==================================================

                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment
                                .spaceBetween,
                        children: [
                          const Text(
                            "Your Goals",
                            style:
                                TextStyle(
                              fontSize:
                                  24,
                              fontWeight:
                                  FontWeight
                                      .bold,
                            ),
                          ),

                          Text(
                            "${goals.length} ${goals.length == 1 ? "goal" : "goals"}",
                            style:
                                const TextStyle(
                              color:
                                  Color(
                                0xFF146C43,
                              ),
                              fontWeight:
                                  FontWeight
                                      .w600,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(
                        height: 18,
                      ),

                      // ==================================================
                      // EMPTY STATE
                      // ==================================================

                      if (goals.isEmpty)
                        _buildEmptyState(),

                      // ==================================================
                      // DYNAMIC GOAL CARDS
                      // ==================================================

                      ...goals.map(
                        (goal) {
                          return Padding(
                            padding:
                                const EdgeInsets
                                    .only(
                              bottom: 16,
                            ),
                            child:
                                Column(
                              children: [
                                GoalCard(
                                  icon:
                                      goal.icon,
                                  iconColor:
                                      goal.iconColor,
                                  title:
                                      goal.title,
                                  savedAmount:
                                      goal.savedAmount,
                                  targetAmount:
                                      goal.targetAmount,
                                  deadline:
                                      goal.deadline,
                                  progress:
                                      goal.progress,
                                  onTap: () {
                                    showAddSavingsDialog(
                                      goal,
                                    );
                                  },
                                ),

                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment
                                          .end,
                                  children: [
                                    TextButton
                                        .icon(
                                      onPressed:
                                          () {
                                        showAddSavingsDialog(
                                          goal,
                                        );
                                      },
                                      icon:
                                          const Icon(
                                        Icons
                                            .add_circle_outline,
                                        size:
                                            19,
                                      ),
                                      label:
                                          const Text(
                                        "Add Savings",
                                      ),
                                      style:
                                          TextButton
                                              .styleFrom(
                                        foregroundColor:
                                            const Color(
                                          0xFF146C43,
                                        ),
                                      ),
                                    ),

                                    TextButton
                                        .icon(
                                      onPressed:
                                          isDeleting
                                              ? null
                                              : () {
                                                  confirmDeleteGoal(
                                                    goal,
                                                  );
                                                },
                                      icon:
                                          const Icon(
                                        Icons
                                            .delete_outline,
                                        size:
                                            19,
                                      ),
                                      label:
                                          const Text(
                                        "Delete",
                                      ),
                                      style:
                                          TextButton
                                              .styleFrom(
                                        foregroundColor:
                                            Colors.red,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),

                      const SizedBox(
                        height: 20,
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // SUMMARY ITEM
  // ============================================================

  Widget _summaryItem({
    required String value,
    required String label,
    required Color color,
  }) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 23,
            fontWeight:
                FontWeight.bold,
            color: color,
          ),
        ),

        const SizedBox(
          height: 5,
        ),

        Text(
          label,
          style: TextStyle(
            color:
                Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // EMPTY STATE
  // ============================================================

  Widget _buildEmptyState() {
    return Container(
      width:
          double.infinity,
      padding:
          const EdgeInsets.symmetric(
        vertical: 45,
        horizontal: 25,
      ),
      decoration:
          BoxDecoration(
        color:
            Colors.white,
        borderRadius:
            BorderRadius.circular(
          24,
        ),
        boxShadow:
            const [
          BoxShadow(
            blurRadius: 8,
            color:
                Colors.black12,
          ),
        ],
      ),
      child:
          Column(
        children: [
          Icon(
            Icons.savings_outlined,
            size: 60,
            color:
                Colors.grey.shade400,
          ),

          const SizedBox(
            height: 15,
          ),

          const Text(
            "No Savings Goals Yet",
            style:
                TextStyle(
              fontSize: 20,
              fontWeight:
                  FontWeight.bold,
            ),
          ),

          const SizedBox(
            height: 8,
          ),

          Text(
            "Create your first savings goal and start working towards something you really want.",
            textAlign:
                TextAlign.center,
            style:
                TextStyle(
              color:
                  Colors.grey.shade600,
              height: 1.4,
            ),
          ),

          const SizedBox(
            height: 20,
          ),

          ElevatedButton.icon(
            onPressed:
                showAddGoalDialog,
            icon:
                const Icon(Icons.add),
            label:
                const Text(
              "Create Goal",
            ),
            style:
                ElevatedButton.styleFrom(
              backgroundColor:
                  const Color(
                0xFF146C43,
              ),
              foregroundColor:
                  Colors.white,
              shape:
                  RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.circular(
                  14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}