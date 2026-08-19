import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  // ============================================================
  // API
  // ============================================================

  static const String baseUrl = "http://192.168.1.5:5000";

  // ============================================================
  // FILTER
  // ============================================================

  String selectedFilter = "This Month";

  final List<String> filters = [
    "This Week",
    "This Month",
    "Last Month",
    "Last 3 Months",
    "This Year",
  ];

  // ============================================================
  // DATA
  // ============================================================

  List<dynamic> allExpenses = [];
  List<dynamic> allIncome = [];

  List<dynamic> filteredExpenses = [];
  List<dynamic> filteredIncome = [];

  // ============================================================
  // TOTALS
  // ============================================================

  double totalIncome = 0;
  double totalExpense = 0;
  double totalSavings = 0;

  // ============================================================
  // CATEGORY DATA
  // ============================================================

  Map<String, double> categoryTotals = {};

  // ============================================================
  // CHART DATA
  // ============================================================

  List<double> trendIncome = [];
  List<double> trendExpense = [];
  List<String> trendLabels = [];

  List<double> weeklySpending = [];
  List<String> weeklyLabels = [];

  // ============================================================
  // STATE
  // ============================================================

  bool isLoading = true;
  String? errorMessage;

  // ============================================================
  // INIT
  // ============================================================

  @override
  void initState() {
    super.initState();
    loadReports();
  }

  // ============================================================
  // LOAD DATA
  // ============================================================

  Future<void> loadReports() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();

      final token = prefs.getString("token");

      if (token == null || token.isEmpty) {
        throw Exception(
          "Login session expired. Please login again.",
        );
      }

      // ========================================================
      // EXPENSES
      // ========================================================

      final expenseResponse = await http.get(
        Uri.parse("$baseUrl/api/expenses"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      print(
        "REPORT EXPENSE STATUS: ${expenseResponse.statusCode}",
      );

      if (expenseResponse.statusCode < 200 ||
          expenseResponse.statusCode >= 300) {
        throw Exception(
          "Unable to load expenses",
        );
      }

      final expenseResult =
          jsonDecode(expenseResponse.body);

      if (expenseResult["success"] != true) {
        throw Exception(
          expenseResult["message"] ??
              "Unable to load expenses",
        );
      }

      // ========================================================
      // INCOME
      // ========================================================

      final incomeResponse = await http.get(
        Uri.parse("$baseUrl/api/income"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      print(
        "REPORT INCOME STATUS: ${incomeResponse.statusCode}",
      );

      if (incomeResponse.statusCode < 200 ||
          incomeResponse.statusCode >= 300) {
        throw Exception(
          "Unable to load income",
        );
      }

      final incomeResult =
          jsonDecode(incomeResponse.body);

      if (incomeResult["success"] != true) {
        throw Exception(
          incomeResult["message"] ??
              "Unable to load income",
        );
      }

      // ========================================================
      // SAVE DATA
      // ========================================================

      allExpenses =
          expenseResult["data"] ?? [];

      allIncome =
          incomeResult["data"] ?? [];

      // ========================================================
      // APPLY CURRENT FILTER
      // ========================================================

      applyFilter();

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });
    } catch (error) {
      print("REPORT ERROR: $error");

      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = error.toString();
      });
    }
  }

  // ============================================================
  // APPLY FILTER
  // ============================================================

  void applyFilter() {
    final now = DateTime.now();

    DateTime startDate;
    DateTime endDate = DateTime(
      now.year,
      now.month,
      now.day,
      23,
      59,
      59,
    );

    // ==========================================================
    // THIS WEEK
    // ==========================================================

    if (selectedFilter == "This Week") {
      final today = DateTime(
        now.year,
        now.month,
        now.day,
      );

      final monday =
          today.subtract(
        Duration(
          days: today.weekday - 1,
        ),
      );

      startDate = monday;

      endDate = monday.add(
        const Duration(days: 6),
      );

      endDate = DateTime(
        endDate.year,
        endDate.month,
        endDate.day,
        23,
        59,
        59,
      );
    }

    // ==========================================================
    // THIS MONTH
    // ==========================================================

    else if (selectedFilter == "This Month") {
      startDate = DateTime(
        now.year,
        now.month,
        1,
      );

      endDate = DateTime(
        now.year,
        now.month + 1,
        0,
        23,
        59,
        59,
      );
    }

    // ==========================================================
    // LAST MONTH
    // ==========================================================

    else if (selectedFilter == "Last Month") {
      startDate = DateTime(
        now.year,
        now.month - 1,
        1,
      );

      endDate = DateTime(
        now.year,
        now.month,
        0,
        23,
        59,
        59,
      );
    }

    // ==========================================================
    // LAST 3 MONTHS
    // ==========================================================

    else if (selectedFilter == "Last 3 Months") {
      startDate = DateTime(
        now.year,
        now.month - 2,
        1,
      );

      endDate = DateTime(
        now.year,
        now.month + 1,
        0,
        23,
        59,
        59,
      );
    }

    // ==========================================================
    // THIS YEAR
    // ==========================================================

    else {
      startDate = DateTime(
        now.year,
        1,
        1,
      );

      endDate = DateTime(
        now.year,
        12,
        31,
        23,
        59,
        59,
      );
    }

    // ==========================================================
    // FILTER EXPENSES
    // ==========================================================

    filteredExpenses =
        allExpenses.where((expense) {
      final date =
          parseDate(expense["date"]);

      if (date == null) {
        return false;
      }

      return !date.isBefore(startDate) &&
          !date.isAfter(endDate);
    }).toList();

    // ==========================================================
    // FILTER INCOME
    // ==========================================================

    filteredIncome =
        allIncome.where((income) {
      final date =
          parseDate(income["date"]);

      if (date == null) {
        return false;
      }

      return !date.isBefore(startDate) &&
          !date.isAfter(endDate);
    }).toList();

    calculateTotals();
    calculateCategories();
    buildTrendData();
    buildWeeklyData();
  }

  // ============================================================
  // PARSE DATE
  // ============================================================

  DateTime? parseDate(dynamic value) {
    if (value == null) {
      return null;
    }

    try {
      return DateTime.parse(
        value.toString(),
      );
    } catch (_) {
      return null;
    }
  }

  // ============================================================
  // AMOUNT
  // ============================================================

  double getAmount(dynamic item) {
    return double.tryParse(
          item["amount"].toString(),
        ) ??
        0;
  }

  // ============================================================
  // TOTALS
  // ============================================================

  void calculateTotals() {
    totalIncome = 0;
    totalExpense = 0;

    for (final income in filteredIncome) {
      totalIncome += getAmount(income);
    }

    for (final expense in filteredExpenses) {
      totalExpense += getAmount(expense);
    }

    totalSavings =
        totalIncome - totalExpense;
  }

  // ============================================================
  // CATEGORY TOTALS
  // ============================================================

  void calculateCategories() {
    categoryTotals = {};

    for (final expense in filteredExpenses) {
      final category =
          expense["category"]?.toString() ??
              "Other";

      final amount =
          getAmount(expense);

      categoryTotals[category] =
          (categoryTotals[category] ?? 0) +
              amount;
    }
  }

  // ============================================================
  // TREND DATA
  // ============================================================

  void buildTrendData() {
    trendIncome = [];
    trendExpense = [];
    trendLabels = [];

    final now = DateTime.now();

    // ==========================================================
    // THIS WEEK
    // ==========================================================

    if (selectedFilter == "This Week") {
      final today = DateTime(
        now.year,
        now.month,
        now.day,
      );

      final monday =
          today.subtract(
        Duration(
          days: today.weekday - 1,
        ),
      );

      for (int i = 0; i < 7; i++) {
        final day =
            monday.add(
          Duration(days: i),
        );

        trendLabels.add(
          weekdayShort(day.weekday),
        );

        trendIncome.add(
          totalForDate(
            filteredIncome,
            day,
          ),
        );

        trendExpense.add(
          totalForDate(
            filteredExpenses,
            day,
          ),
        );
      }

      return;
    }

    // ==========================================================
    // THIS MONTH / LAST MONTH
    // ==========================================================

    if (selectedFilter == "This Month" ||
        selectedFilter == "Last Month") {
      final targetMonth =
          selectedFilter == "This Month"
              ? now.month
              : now.month - 1;

      final targetYear =
          selectedFilter == "This Month"
              ? now.year
              : targetMonth <= 0
                  ? now.year - 1
                  : now.year;

      final actualMonth =
          targetMonth <= 0
              ? 12
              : targetMonth;

      final daysInMonth =
          DateTime(
        targetYear,
        actualMonth + 1,
        0,
      ).day;

      for (int day = 1;
          day <= daysInMonth;
          day++) {
        final date = DateTime(
          targetYear,
          actualMonth,
          day,
        );

        trendLabels.add(
          day.toString(),
        );

        trendIncome.add(
          totalForDate(
            filteredIncome,
            date,
          ),
        );

        trendExpense.add(
          totalForDate(
            filteredExpenses,
            date,
          ),
        );
      }

      return;
    }

    // ==========================================================
    // LAST 3 MONTHS / THIS YEAR
    // ==========================================================

    final monthCount =
        selectedFilter == "Last 3 Months"
            ? 3
            : 12;

    for (int i = monthCount - 1;
        i >= 0;
        i--) {
      final date = DateTime(
        now.year,
        now.month - i,
        1,
      );

      trendLabels.add(
        monthShort(date.month),
      );

      trendIncome.add(
        totalForMonth(
          filteredIncome,
          date.year,
          date.month,
        ),
      );

      trendExpense.add(
        totalForMonth(
          filteredExpenses,
          date.year,
          date.month,
        ),
      );
    }
  }

  // ============================================================
  // WEEKLY DATA
  // ============================================================

  void buildWeeklyData() {
    weeklySpending = [];
    weeklyLabels = [];

    final now = DateTime.now();

    final today = DateTime(
      now.year,
      now.month,
      now.day,
    );

    final monday =
        today.subtract(
      Duration(
        days: today.weekday - 1,
      ),
    );

    for (int i = 0; i < 7; i++) {
      final day =
          monday.add(
        Duration(days: i),
      );

      weeklyLabels.add(
        weekdayShort(day.weekday),
      );

      weeklySpending.add(
        totalForDate(
          filteredExpenses,
          day,
        ),
      );
    }
  }

  // ============================================================
  // TOTAL FOR DATE
  // ============================================================

  double totalForDate(
    List<dynamic> list,
    DateTime target,
  ) {
    double total = 0;

    for (final item in list) {
      final date =
          parseDate(item["date"]);

      if (date == null) {
        continue;
      }

      if (date.year == target.year &&
          date.month == target.month &&
          date.day == target.day) {
        total += getAmount(item);
      }
    }

    return total;
  }

  // ============================================================
  // TOTAL FOR MONTH
  // ============================================================

  double totalForMonth(
    List<dynamic> list,
    int year,
    int month,
  ) {
    double total = 0;

    for (final item in list) {
      final date =
          parseDate(item["date"]);

      if (date == null) {
        continue;
      }

      if (date.year == year &&
          date.month == month) {
        total += getAmount(item);
      }
    }

    return total;
  }

  // ============================================================
  // WEEKDAY
  // ============================================================

  String weekdayShort(int weekday) {
    const names = [
      "Mon",
      "Tue",
      "Wed",
      "Thu",
      "Fri",
      "Sat",
      "Sun",
    ];

    return names[weekday - 1];
  }

  // ============================================================
  // MONTH
  // ============================================================

  String monthShort(int month) {
    const names = [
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

    return names[month - 1];
  }

  // ============================================================
  // MONEY FORMAT
  // ============================================================

  String formatMoney(double amount) {
    final absAmount =
        amount.abs();

    String result;

    if (absAmount >= 1000000) {
      result =
          "Rs.${(amount / 1000000).toStringAsFixed(1)}M";
    } else if (absAmount >= 1000) {
      result =
          "Rs.${(amount / 1000).toStringAsFixed(1)}K";
    } else {
      result =
          "Rs.${amount.toStringAsFixed(0)}";
    }

    return result;
  }

  // ============================================================
  // CATEGORY ICON
  // ============================================================

  IconData getCategoryIcon(
    String category,
  ) {
    switch (category.toLowerCase()) {
      case "food":
        return Icons.fastfood;

      case "transport":
        return Icons.directions_car;

      case "shopping":
        return Icons.shopping_bag;

      case "bills":
        return Icons.receipt_long;

      case "entertainment":
        return Icons.movie;

      case "health":
        return Icons.health_and_safety;

      case "education":
        return Icons.school;

      case "groceries":
        return Icons.shopping_cart;

      case "rent":
        return Icons.home;

      default:
        return Icons.category;
    }
  }

  // ============================================================
  // CATEGORY COLOR
  // ============================================================

  Color getCategoryColor(
    String category,
  ) {
    switch (category.toLowerCase()) {
      case "food":
        return Colors.orange;

      case "transport":
        return Colors.blue;

      case "shopping":
        return Colors.purple;

      case "bills":
        return Colors.teal;

      case "entertainment":
        return Colors.pink;

      case "health":
        return Colors.red;

      case "education":
        return Colors.indigo;

      case "groceries":
        return Colors.green;

      case "rent":
        return Colors.brown;

      default:
        return const Color(
          0xFF146C43,
        );
    }
  }

  // ============================================================
  // INSIGHT
  // ============================================================

  // ============================================================
  // DYNAMIC BUDGETBEE INSIGHTS
  // ============================================================
  //
  // These insights are generated from the CURRENTLY selected
  // filter. Therefore, changing This Week / This Month /
  // Last Month / Last 3 Months / This Year automatically changes
  // the insight as well.
  //
  List<String> getInsights() {
    final List<String> insights = [];

    // ------------------------------------------------------------
    // No data
    // ------------------------------------------------------------
    if (totalIncome == 0 && totalExpense == 0) {
      return [
        "Start adding your income and expenses to receive personalized BudgetBee insights.",
        "Once you record some transactions, BudgetBee will analyze your spending and savings for this period.",
      ];
    }

    // ------------------------------------------------------------
    // Income exists but no expense
    // ------------------------------------------------------------
    if (totalExpense == 0 && totalIncome > 0) {
      insights.add(
        "Great start! You have income recorded but no expenses for this period.",
      );
      insights.add(
        "Your current savings are ${formatMoney(totalSavings)}. Keep tracking your spending to get a clearer picture.",
      );
      return insights;
    }

    // ------------------------------------------------------------
    // Expense exists but no income
    // ------------------------------------------------------------
    if (totalIncome == 0 && totalExpense > 0) {
      insights.add(
        "You have recorded ${formatMoney(totalExpense)} in expenses but no income for this period.",
      );
      insights.add(
        "Add your income to see your complete financial picture and savings rate.",
      );
      return insights;
    }

    // ------------------------------------------------------------
    // Basic calculations
    // ------------------------------------------------------------
    final double savingPercentage =
        totalIncome == 0
            ? 0
            : (totalSavings / totalIncome) * 100;

    final double expensePercentage =
        totalIncome == 0
            ? 0
            : (totalExpense / totalIncome) * 100;

    // ------------------------------------------------------------
    // Overall financial position
    // ------------------------------------------------------------
    if (totalSavings < 0) {
      insights.add(
        "Your expenses are higher than your income in ${selectedFilter.toLowerCase()}. Your current shortfall is ${formatMoney(totalSavings.abs())}.",
      );
    } else if (savingPercentage >= 30) {
      insights.add(
        "Excellent! You are saving ${savingPercentage.toStringAsFixed(0)}% of your income in ${selectedFilter.toLowerCase()}.",
      );
    } else if (savingPercentage >= 20) {
      insights.add(
        "Great job! Your savings rate is ${savingPercentage.toStringAsFixed(0)}% for ${selectedFilter.toLowerCase()}.",
      );
    } else if (savingPercentage >= 10) {
      insights.add(
        "You are saving ${savingPercentage.toStringAsFixed(0)}% of your income. A little more control over spending could improve your savings.",
      );
    } else {
      insights.add(
        "Your savings rate is ${savingPercentage.toStringAsFixed(0)}%. Consider reviewing your largest spending categories.",
      );
    }

    // ------------------------------------------------------------
    // Spending vs income
    // ------------------------------------------------------------
    if (expensePercentage > 80) {
      insights.add(
        "Your expenses are using about ${expensePercentage.toStringAsFixed(0)}% of your income. Try to keep some extra room for unexpected costs.",
      );
    } else if (expensePercentage <= 50) {
      insights.add(
        "Your expenses are currently around ${expensePercentage.toStringAsFixed(0)}% of your income, which leaves a good portion available for savings.",
      );
    }

    // ------------------------------------------------------------
    // Top spending category
    // ------------------------------------------------------------
    if (categoryTotals.isNotEmpty) {
      final entries =
          categoryTotals.entries.toList()
            ..sort(
              (a, b) => b.value.compareTo(a.value),
            );

      final topCategory = entries.first;
      final categoryPercentage =
          totalExpense == 0
              ? 0
              : (topCategory.value / totalExpense) * 100;

      insights.add(
        "${topCategory.key} is your highest spending category with ${formatMoney(topCategory.value)} (${categoryPercentage.toStringAsFixed(0)}% of your expenses).",
      );

      // ----------------------------------------------------------
      // Second category recommendation
      // ----------------------------------------------------------
      if (entries.length >= 2) {
        final secondCategory = entries[1];

        insights.add(
          "After ${topCategory.key}, ${secondCategory.key} is your next biggest expense at ${formatMoney(secondCategory.value)}.",
        );
      }
    }

    // ------------------------------------------------------------
    // Filter-specific motivational insight
    // ------------------------------------------------------------
    switch (selectedFilter) {
      case "This Week":
        insights.add(
          "This insight is based on your transactions from this week. Keep logging every expense so BudgetBee can spot your weekly spending patterns.",
        );
        break;

      case "This Month":
        insights.add(
          "Your monthly insight updates automatically as you add or remove transactions during the month.",
        );
        break;

      case "Last Month":
        insights.add(
          "This insight summarizes your actual transactions from last month and can help you compare your previous spending habits.",
        );
        break;

      case "Last 3 Months":
        insights.add(
          "The 3-month view helps reveal broader spending patterns instead of focusing on only one month.",
        );
        break;

      case "This Year":
        insights.add(
          "Your yearly view gives you a broader picture of your income, expenses and savings across this year.",
        );
        break;
    }

    return insights;
  }

  // ============================================================
  // REFRESH
  // ============================================================

  Future<void> refreshReports() async {
    await loadReports();
  }

  // ============================================================
  // FILTER DROPDOWN
  // ============================================================

  Widget buildFilter() {
    return Container(
      width: double.infinity,
      padding:
          const EdgeInsets.symmetric(
        horizontal: 16,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(20),
        border: Border.all(
          color: const Color(
            0xFF7653A6,
          ),
          width: 2,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedFilter,
          isExpanded: true,
          menuMaxHeight: 300,

          icon: const Icon(
            Icons.keyboard_arrow_down,
            color: Colors.grey,
          ),

          items: filters.map(
            (filter) {
              return DropdownMenuItem<String>(
                value: filter,
                child: Row(
                  children: [
                    const Icon(
                      Icons.calendar_month,
                      color: Color(
                        0xFF146C43,
                      ),
                    ),
                    const SizedBox(
                      width: 14,
                    ),
                    Text(
                      filter,
                      style:
                          const TextStyle(
                        fontSize: 17,
                        fontWeight:
                            FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              );
            },
          ).toList(),

          onChanged: (value) {
            if (value == null) {
              return;
            }

            setState(() {
              selectedFilter = value;
              applyFilter();
            });
          },
        ),
      ),
    );
  }

  // ============================================================
  // SUMMARY CARD
  // ============================================================

  Widget buildSummaryCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String amount,
  }) {
    return Expanded(
      child: Container(
        height: 145,
        padding:
            const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius:
              BorderRadius.circular(22),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: iconColor
                    .withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: iconColor,
                size: 30,
              ),
            ),
            const SizedBox(
              height: 12,
            ),
            Text(
              amount,
              style: const TextStyle(
                fontSize: 20,
                fontWeight:
                    FontWeight.bold,
              ),
            ),
            const SizedBox(
              height: 5,
            ),
            Text(
              title,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // PIE CHART
  // ============================================================

  Widget buildPieChart() {
    if (categoryTotals.isEmpty) {
      return buildEmptyChart(
        "No expense data for this period.",
      );
    }

    final entries =
        categoryTotals.entries.toList()
          ..sort(
            (a, b) =>
                b.value.compareTo(
              a.value,
            ),
          );

    final total = categoryTotals.values
        .fold(
      0.0,
      (sum, value) => sum + value,
    );

    return Container(
      width: double.infinity,
      padding:
          const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(25),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          SizedBox(
            height: 220,
            child: CustomPaint(
              painter: PieChartPainter(
                entries: entries,
                total: total,
                getColor:
                    getCategoryColor,
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment:
                      MainAxisAlignment
                          .center,
                  children: [
                    const Text(
                      "Total",
                      style: TextStyle(
                        color: Colors.grey,
                      ),
                    ),
                    Text(
                      formatMoney(
                        totalExpense,
                      ),
                      style:
                          const TextStyle(
                        fontSize: 20,
                        fontWeight:
                            FontWeight.bold,
                        color:
                            Color(0xFF146C43),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(
            height: 15,
          ),

          ...entries.take(5).map(
            (entry) {
              final double percentage =
                  total == 0
                      ? 0.0
                      : (entry.value /
                              total) *
                          100.0;

              return Padding(
                padding:
                    const EdgeInsets.only(
                  bottom: 10,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration:
                          BoxDecoration(
                        color:
                            getCategoryColor(
                          entry.key,
                        ),
                        shape:
                            BoxShape.circle,
                      ),
                    ),
                    const SizedBox(
                      width: 10,
                    ),
                    Expanded(
                      child: Text(
                        entry.key,
                        style:
                            const TextStyle(
                          fontWeight:
                              FontWeight.w500,
                        ),
                      ),
                    ),
                    Text(
                      "${percentage.toStringAsFixed(0)}%",
                      style:
                          const TextStyle(
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(
                      width: 10,
                    ),
                    Text(
                      formatMoney(
                        entry.value,
                      ),
                      style:
                          const TextStyle(
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // ============================================================
  // TREND CHART
  // ============================================================

  Widget buildTrendChart() {
    if (trendIncome.isEmpty) {
      return buildEmptyChart(
        "No trend data available.",
      );
    }

    return Container(
      width: double.infinity,
      padding:
          const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(25),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment:
                MainAxisAlignment.center,
            children: [
              buildLegend(
                "Income",
                Colors.green,
              ),
              const SizedBox(
                width: 25,
              ),
              buildLegend(
                "Expense",
                Colors.red,
              ),
            ],
          ),

          const SizedBox(
            height: 20,
          ),

          SizedBox(
            height: 240,
            child: CustomPaint(
              painter: LineChartPainter(
                income: trendIncome,
                expense: trendExpense,
                labels: trendLabels,
              ),
              child:
                  const SizedBox.expand(),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // WEEKLY CHART
  // ============================================================

  Widget buildWeeklyChart() {
    if (weeklySpending.isEmpty) {
      return buildEmptyChart(
        "No weekly spending data.",
      );
    }

    return Container(
      width: double.infinity,
      padding:
          const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(25),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: SizedBox(
        height: 250,
        child: CustomPaint(
          painter: BarChartPainter(
            values: weeklySpending,
            labels: weeklyLabels,
          ),
          child:
              const SizedBox.expand(),
        ),
      ),
    );
  }

  // ============================================================
  // LEGEND
  // ============================================================

  Widget buildLegend(
    String text,
    Color color,
  ) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(
          width: 7,
        ),
        Text(
          text,
          style: const TextStyle(
            fontWeight:
                FontWeight.w500,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // TOP CATEGORIES
  // ============================================================

  Widget buildTopCategories() {
    if (categoryTotals.isEmpty) {
      return buildEmptyChart(
        "No spending categories found.",
      );
    }

    final entries =
        categoryTotals.entries.toList()
          ..sort(
            (a, b) =>
                b.value.compareTo(
              a.value,
            ),
          );

    return Column(
      children: entries
          .take(5)
          .map(
            (entry) {
              return Container(
                margin:
                    const EdgeInsets.only(
                  bottom: 12,
                ),
                padding:
                    const EdgeInsets.all(
                  15,
                ),
                decoration:
                    BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                      BorderRadius.circular(
                    20,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 7,
                      offset:
                          Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration:
                          BoxDecoration(
                        color:
                            getCategoryColor(
                          entry.key,
                        ).withOpacity(0.1),
                        shape:
                            BoxShape.circle,
                      ),
                      child: Icon(
                        getCategoryIcon(
                          entry.key,
                        ),
                        color:
                            getCategoryColor(
                          entry.key,
                        ),
                      ),
                    ),

                    const SizedBox(
                      width: 15,
                    ),

                    Expanded(
                      child: Text(
                        entry.key,
                        style:
                            const TextStyle(
                          fontSize: 16,
                          fontWeight:
                              FontWeight.w600,
                        ),
                      ),
                    ),

                    Text(
                      formatMoney(
                        entry.value,
                      ),
                      style:
                          const TextStyle(
                        fontSize: 16,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              );
            },
          )
          .toList(),
    );
  }

  // ============================================================
  // EMPTY CHART
  // ============================================================

  Widget buildEmptyChart(
    String message,
  ) {
    return Container(
      width: double.infinity,
      height: 220,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(25),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Center(
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.bar_chart,
              size: 45,
              color: Color(
                0xFF146C43,
              ),
            ),
            const SizedBox(
              height: 12,
            ),
            Text(
              message,
              textAlign:
                  TextAlign.center,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // ERROR
  // ============================================================

  Widget buildErrorState() {
    return Center(
      child: Padding(
        padding:
            const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration:
                  BoxDecoration(
                color: Colors.red
                    .withOpacity(0.1),
                shape:
                    BoxShape.circle,
              ),
              child: const Icon(
                Icons.cloud_off,
                color: Colors.red,
                size: 40,
              ),
            ),

            const SizedBox(
              height: 20,
            ),

            const Text(
              "Unable to load reports",
              textAlign:
                  TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                fontWeight:
                    FontWeight.bold,
                color:
                    Color(0xFF146C43),
              ),
            ),

            const SizedBox(
              height: 10,
            ),

            Text(
              errorMessage ??
                  "Something went wrong.",
              textAlign:
                  TextAlign.center,
              style:
                  const TextStyle(
                color: Colors.grey,
                fontSize: 15,
              ),
            ),

            const SizedBox(
              height: 25,
            ),

            ElevatedButton.icon(
              onPressed:
                  loadReports,
              icon: const Icon(
                Icons.refresh,
              ),
              label: const Text(
                "Try Again",
              ),
              style:
                  ElevatedButton.styleFrom(
                backgroundColor:
                    const Color(
                  0xFF146C43,
                ),
                foregroundColor:
                    Colors.white,
                padding:
                    const EdgeInsets
                        .symmetric(
                  horizontal: 25,
                  vertical: 14,
                ),
                shape:
                    RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(
                    15,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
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
          "Financial Reports",
          style: TextStyle(
            color: Color(0xFF146C43),
            fontWeight:
                FontWeight.bold,
            fontSize: 24,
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
                    : refreshReports,
            icon: const Icon(
              Icons.refresh,
              size: 30,
            ),
          ),
        ],
      ),

      body: SafeArea(
        child: isLoading
            ? const Center(
                child:
                    CircularProgressIndicator(
                  color:
                      Color(0xFF146C43),
                ),
              )
            : errorMessage != null
                ? buildErrorState()
                : RefreshIndicator(
                    color:
                        const Color(
                      0xFF146C43,
                    ),
                    onRefresh:
                        refreshReports,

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
                          // BEE
                          // =================================================

                          Center(
                            child:
                                Image.asset(
                              "assets/images/reports_bee.png",
                              height: 180,
                            ),
                          ),

                          const SizedBox(
                            height: 20,
                          ),

                          // =================================================
                          // HEADING
                          // =================================================

                          const Center(
                            child: Text(
                              "Understand Your Spending",
                              textAlign:
                                  TextAlign
                                      .center,
                              style:
                                  TextStyle(
                                fontSize: 30,
                                fontWeight:
                                    FontWeight
                                        .bold,
                                color:
                                    Color(
                                  0xFF146C43,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(
                            height: 8,
                          ),

                          const Center(
                            child: Text(
                              "Analyze your income, expenses and savings with beautiful insights.",
                              textAlign:
                                  TextAlign
                                      .center,
                              style:
                                  TextStyle(
                                color:
                                    Colors.grey,
                                fontSize: 16,
                                height: 1.5,
                              ),
                            ),
                          ),

                          const SizedBox(
                            height: 30,
                          ),

                          // =================================================
                          // FILTER
                          // =================================================

                          buildFilter(),

                          const SizedBox(
                            height: 25,
                          ),

                          // =================================================
                          // SUMMARY
                          // =================================================

                          Row(
                            children: [
                              buildSummaryCard(
                                icon: Icons
                                    .arrow_downward,
                                iconColor:
                                    Colors
                                        .green,
                                title:
                                    "Income",
                                amount:
                                    formatMoney(
                                  totalIncome,
                                ),
                              ),

                              const SizedBox(
                                width: 10,
                              ),

                              buildSummaryCard(
                                icon: Icons
                                    .arrow_upward,
                                iconColor:
                                    Colors
                                        .red,
                                title:
                                    "Expense",
                                amount:
                                    formatMoney(
                                  totalExpense,
                                ),
                              ),

                              const SizedBox(
                                width: 10,
                              ),

                              buildSummaryCard(
                                icon: Icons
                                    .savings,
                                iconColor:
                                    const Color(
                                  0xFFD4AF37,
                                ),
                                title:
                                    "Savings",
                                amount:
                                    formatMoney(
                                  totalSavings,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(
                            height: 35,
                          ),

                          // =================================================
                          // PIE
                          // =================================================

                          const Text(
                            "Expense By Category",
                            style:
                                TextStyle(
                              fontSize: 22,
                              fontWeight:
                                  FontWeight
                                      .bold,
                            ),
                          ),

                          const SizedBox(
                            height: 15,
                          ),

                          buildPieChart(),

                          const SizedBox(
                            height: 35,
                          ),

                          // =================================================
                          // TREND
                          // =================================================

                          Text(
                            selectedFilter ==
                                        "This Week"
                                ? "Weekly Income & Expense"
                                : "Income & Expense Trend",
                            style:
                                const TextStyle(
                              fontSize: 22,
                              fontWeight:
                                  FontWeight
                                      .bold,
                            ),
                          ),

                          const SizedBox(
                            height: 15,
                          ),

                          buildTrendChart(),

                          const SizedBox(
                            height: 35,
                          ),

                          // =================================================
                          // WEEKLY SPENDING
                          // =================================================

                          const Text(
                            "Weekly Spending",
                            style:
                                TextStyle(
                              fontSize: 22,
                              fontWeight:
                                  FontWeight
                                      .bold,
                            ),
                          ),

                          const SizedBox(
                            height: 15,
                          ),

                          buildWeeklyChart(),

                          const SizedBox(
                            height: 35,
                          ),

                          // =================================================
                          // TOP CATEGORIES
                          // =================================================

                          const Text(
                            "Top Spending Categories",
                            style:
                                TextStyle(
                              fontSize: 22,
                              fontWeight:
                                  FontWeight
                                      .bold,
                            ),
                          ),

                          const SizedBox(
                            height: 18,
                          ),

                          buildTopCategories(),

                          const SizedBox(
                            height: 30,
                          ),

                          // =================================================
                          // INSIGHT
                          // =================================================

                          Container(
                            width:
                                double.infinity,
                            padding:
                                const EdgeInsets
                                    .all(
                              22,
                            ),
                            decoration:
                                BoxDecoration(
                              color:
                                  const Color(
                                0xFFFFF8E7,
                              ),
                              borderRadius:
                                  BorderRadius
                                      .circular(
                                25,
                              ),
                              border:
                                  Border.all(
                                color:
                                    const Color(
                                  0xFFD4AF37,
                                ),
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment:
                                  CrossAxisAlignment
                                      .start,
                              children: [
                                const Text(
                                  "🐝",
                                  style:
                                      TextStyle(
                                    fontSize:
                                        32,
                                  ),
                                ),

                                const SizedBox(
                                  width: 15,
                                ),

                                Expanded(
                                  child:
                                      Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment
                                            .start,
                                    children: [
                                      const Text(
                                        "BudgetBee Insight",
                                        style:
                                            TextStyle(
                                          fontSize:
                                              20,
                                          fontWeight:
                                              FontWeight
                                                  .bold,
                                          color:
                                              Color(
                                            0xFF146C43,
                                          ),
                                        ),
                                      ),

                                      const SizedBox(
                                        height:
                                            10,
                                      ),

                                      ...getInsights().map(
                                        (insight) => Padding(
                                          padding:
                                              const EdgeInsets.only(
                                            bottom: 10,
                                          ),
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              const Padding(
                                                padding:
                                                    EdgeInsets.only(
                                                  top: 5,
                                                ),
                                                child: Icon(
                                                  Icons
                                                      .lightbulb_outline,
                                                  size: 18,
                                                  color:
                                                      Color(0xFFD4AF37),
                                                ),
                                              ),
                                              const SizedBox(
                                                width: 8,
                                              ),
                                              Expanded(
                                                child: Text(
                                                  insight,
                                                  style:
                                                      const TextStyle(
                                                    fontSize: 16,
                                                    height: 1.5,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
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

// ============================================================================
// PIE CHART PAINTER
// ============================================================================

class PieChartPainter
    extends CustomPainter {
  final List<MapEntry<String, double>>
      entries;

  final double total;

  final Color Function(String)
      getColor;

  PieChartPainter({
    required this.entries,
    required this.total,
    required this.getColor,
  });

  @override
  void paint(
    Canvas canvas,
    Size size,
  ) {
    final center =
        Offset(
      size.width / 2,
      size.height / 2,
    );

    final radius =
        size.width < size.height
            ? size.width * 0.38
            : size.height * 0.38;

    double startAngle =
        -3.1415926535 / 2;

    for (final entry in entries) {
      if (total == 0) continue;

      final sweepAngle =
          (entry.value / total) *
              2 *
              3.1415926535;

      final paint =
          Paint()
            ..style =
                PaintingStyle.stroke
            ..strokeWidth = 35
            ..strokeCap =
                StrokeCap.butt
            ..color =
                getColor(entry.key);

      canvas.drawArc(
        Rect.fromCircle(
          center: center,
          radius: radius,
        ),
        startAngle,
        sweepAngle,
        false,
        paint,
      );

      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(
    covariant PieChartPainter oldDelegate,
  ) {
    return true;
  }
}

// ============================================================================
// LINE CHART PAINTER
// ============================================================================

class LineChartPainter
    extends CustomPainter {
  final List<double> income;
  final List<double> expense;
  final List<String> labels;

  LineChartPainter({
    required this.income,
    required this.expense,
    required this.labels,
  });

  @override
  void paint(
    Canvas canvas,
    Size size,
  ) {
    const leftPadding = 35.0;
    const bottomPadding = 30.0;
    const topPadding = 15.0;
    const rightPadding = 10.0;

    final chartWidth =
        size.width -
            leftPadding -
            rightPadding;

    final chartHeight =
        size.height -
            topPadding -
            bottomPadding;

    final maxValue = [
      ...income,
      ...expense,
    ].fold<double>(
      0,
      (max, value) =>
          value > max ? value : max,
    );

    final double safeMax =
        maxValue == 0
            ? 100.0
            : maxValue;

    final gridPaint =
        Paint()
          ..color =
              Colors.grey.withOpacity(
            0.2,
          )
          ..strokeWidth = 1;

    for (int i = 0; i <= 4; i++) {
      final y =
          topPadding +
              chartHeight -
              (chartHeight *
                  i /
                  4);

      canvas.drawLine(
        Offset(
          leftPadding,
          y,
        ),
        Offset(
          size.width -
              rightPadding,
          y,
        ),
        gridPaint,
      );
    }

    drawLine(
      canvas,
      income,
      safeMax,
      chartWidth,
      chartHeight,
      leftPadding,
      topPadding,
      Colors.green,
    );

    drawLine(
      canvas,
      expense,
      safeMax,
      chartWidth,
      chartHeight,
      leftPadding,
      topPadding,
      Colors.red,
    );

    final textStyle =
        const TextStyle(
      color: Colors.grey,
      fontSize: 10,
    );

    final textPainter =
        TextPainter(
      textAlign:
          TextAlign.center,
      textDirection:
          TextDirection.ltr,
    );

    if (labels.isNotEmpty) {
      final step =
          labels.length == 1
              ? chartWidth
              : chartWidth /
                  (labels.length -
                      1);

      for (int i = 0;
          i < labels.length;
          i++) {
        final x =
            leftPadding +
                step * i;

        textPainter.text =
            TextSpan(
          text: labels[i],
          style: textStyle,
        );

        textPainter.layout();

        textPainter.paint(
          canvas,
          Offset(
            x -
                textPainter.width /
                    2,
            size.height -
                textPainter.height,
          ),
        );
      }
    }
  }

  void drawLine(
    Canvas canvas,
    List<double> values,
    double maxValue,
    double chartWidth,
    double chartHeight,
    double leftPadding,
    double topPadding,
    Color color,
  ) {
    if (values.isEmpty) {
      return;
    }

    final paint =
        Paint()
          ..color = color
          ..strokeWidth = 3
          ..style =
              PaintingStyle.stroke;

    final pointPaint =
        Paint()
          ..color = color
          ..style =
              PaintingStyle.fill;

    final path = Path();

    final step =
        values.length == 1
            ? chartWidth
            : chartWidth /
                (values.length - 1);

    for (int i = 0;
        i < values.length;
        i++) {
      final x =
          leftPadding +
              step * i;

      final y =
          topPadding +
              chartHeight -
              ((values[i] /
                      maxValue) *
                  chartHeight);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }

      canvas.drawCircle(
        Offset(x, y),
        4,
        pointPaint,
      );
    }

    canvas.drawPath(
      path,
      paint,
    );
  }

  @override
  bool shouldRepaint(
    covariant LineChartPainter oldDelegate,
  ) {
    return true;
  }
}

// ============================================================================
// BAR CHART PAINTER
// ============================================================================

class BarChartPainter
    extends CustomPainter {
  final List<double> values;
  final List<String> labels;

  BarChartPainter({
    required this.values,
    required this.labels,
  });

  @override
  void paint(
    Canvas canvas,
    Size size,
  ) {
    const leftPadding = 25.0;
    const rightPadding = 10.0;
    const topPadding = 15.0;
    const bottomPadding = 35.0;

    final chartWidth =
        size.width -
            leftPadding -
            rightPadding;

    final chartHeight =
        size.height -
            topPadding -
            bottomPadding;

    final maxValue = values.fold<double>(
      0,
      (max, value) =>
          value > max ? value : max,
    );

    final double safeMax =
        maxValue == 0
            ? 100.0
            : maxValue;

    final gridPaint =
        Paint()
          ..color =
              Colors.grey.withOpacity(
            0.2,
          )
          ..strokeWidth = 1;

    for (int i = 0; i <= 4; i++) {
      final y =
          topPadding +
              chartHeight -
              (chartHeight *
                  i /
                  4);

      canvas.drawLine(
        Offset(
          leftPadding,
          y,
        ),
        Offset(
          size.width -
              rightPadding,
          y,
        ),
        gridPaint,
      );
    }

    final barPaint =
        Paint()
          ..color =
              const Color(
            0xFF146C43,
          );

    final barWidth =
        chartWidth /
            values.length *
            0.55;

    for (int i = 0;
        i < values.length;
        i++) {
      final xCenter =
          leftPadding +
              (chartWidth /
                  values.length) *
                  i +
              (chartWidth /
                  values.length) /
                  2;

      final barHeight =
          (values[i] /
                  safeMax) *
              chartHeight;

      final rect =
          Rect.fromLTWH(
        xCenter -
            barWidth / 2,
        topPadding +
            chartHeight -
            barHeight,
        barWidth,
        barHeight,
      );

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          rect,
          const Radius.circular(
            8,
          ),
        ),
        barPaint,
      );

      if (i < labels.length) {
        final textPainter =
            TextPainter(
          text: TextSpan(
            text: labels[i],
            style:
                const TextStyle(
              color: Colors.grey,
              fontSize: 11,
            ),
          ),
          textDirection:
              TextDirection.ltr,
          textAlign:
              TextAlign.center,
        );

        textPainter.layout();

        textPainter.paint(
          canvas,
          Offset(
            xCenter -
                textPainter.width /
                    2,
            size.height -
                bottomPadding +
                8,
          ),
        );
      }
    }
  }

  @override
  bool shouldRepaint(
    covariant BarChartPainter oldDelegate,
  ) {
    return true;
  }
}