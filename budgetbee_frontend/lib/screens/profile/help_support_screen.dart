import 'package:flutter/material.dart';

class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({super.key});

  @override
  State<HelpSupportScreen> createState() =>
      _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen> {

  final TextEditingController searchController =
      TextEditingController();

  String searchQuery = "";

  final List<Map<String, String>> faqs = [
    {
      "question": "How do I add an expense?",
      "answer":
          "Go to the Add section from the bottom navigation bar, select Add Expense, enter the required details and tap Save Expense.",
    },
    {
      "question": "How do I add income?",
      "answer":
          "Open the Add section, choose Add Income, enter your income details and tap Save Income.",
    },
    {
      "question": "How do I create a savings goal?",
      "answer":
          "Open Goals from the bottom navigation bar and tap Create New Goal. Enter your target amount, saved amount and deadline.",
    },
    {
      "question": "Can I edit an expense or income?",
      "answer":
          "Yes. Open the relevant transaction from your recent transactions or transaction list and choose the edit option.",
    },
    {
      "question": "Can I delete a transaction?",
      "answer":
          "Yes. You can delete an expense or income from its details screen after confirming the deletion.",
    },
    {
      "question": "Why is my dashboard not updating?",
      "answer":
          "Make sure your device is connected to the same network as the BudgetBee backend server and that the backend server is running.",
    },
    {
      "question": "How are my financial reports calculated?",
      "answer":
          "Reports are generated from your recorded income and expenses and are filtered according to the selected time period.",
    },
    {
      "question": "How can I change my profile information?",
      "answer":
          "Go to Profile and select Personal Information. You can update your name and email from there.",
    },
  ];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // ============================================================
  // FILTER FAQS
  // ============================================================

  List<Map<String, String>> get filteredFaqs {

    if (searchQuery.trim().isEmpty) {
      return faqs;
    }

    final query =
        searchQuery.toLowerCase();

    return faqs.where((faq) {

      final question =
          faq["question"]!.toLowerCase();

      final answer =
          faq["answer"]!.toLowerCase();

      return question.contains(query) ||
          answer.contains(query);

    }).toList();
  }

  // ============================================================
  // CONTACT SUPPORT
  // ============================================================

  void showContactSupport() {

    showModalBottomSheet(

      context: context,

      backgroundColor:
          const Color(0xFFFBECCF),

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

              Container(

                width: 45,
                height: 5,

                decoration:
                    BoxDecoration(

                  color:
                      Colors.grey.shade400,

                  borderRadius:
                      BorderRadius.circular(10),
                ),
              ),

              const SizedBox(
                height: 24,
              ),

              const CircleAvatar(

                radius: 32,

                backgroundColor:
                    Color(0xFFE8F5EC),

                child: Icon(

                  Icons.support_agent,

                  size: 34,

                  color:
                      Color(0xFF146C43),
                ),
              ),

              const SizedBox(
                height: 16,
              ),

              const Text(

                "Contact Support",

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

              const Text(

                "Need help with BudgetBee? "
                "Our support team can help you with app-related issues.",

                textAlign:
                    TextAlign.center,

                style: TextStyle(

                  color:
                      Colors.grey,

                  height: 1.5,
                ),
              ),

              const SizedBox(
                height: 24,
              ),

              _contactOption(

                icon:
                    Icons.email_outlined,

                title:
                    "Email Support",

                subtitle:
                    "support@budgetbee.app",

                onTap: () {

                  Navigator.pop(context);

                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(

                    const SnackBar(

                      content: Text(
                        "Support email copied: support@budgetbee.app",
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(
                height: 12,
              ),

              _contactOption(

                icon:
                    Icons.chat_bubble_outline,

                title:
                    "Help Center",

                subtitle:
                    "Browse BudgetBee help topics",

                onTap: () {

                  Navigator.pop(context);

                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(

                    const SnackBar(

                      content: Text(
                        "Help Center feature coming soon.",
                      ),
                    ),
                  );
                },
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
  // CONTACT OPTION
  // ============================================================

  Widget _contactOption({

    required IconData icon,

    required String title,

    required String subtitle,

    required VoidCallback onTap,

  }) {

    return InkWell(

      borderRadius:
          BorderRadius.circular(18),

      onTap:
          onTap,

      child: Container(

        padding:
            const EdgeInsets.all(16),

        decoration:
            BoxDecoration(

          color:
              Colors.white,

          borderRadius:
              BorderRadius.circular(18),
        ),

        child: Row(

          children: [

            CircleAvatar(

              backgroundColor:
                  const Color(0xFFE8F5EC),

              child: Icon(

                icon,

                color:
                    const Color(0xFF146C43),
              ),
            ),

            const SizedBox(
              width: 14,
            ),

            Expanded(

              child: Column(

                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [

                  Text(

                    title,

                    style:
                        const TextStyle(

                      fontWeight:
                          FontWeight.bold,

                      fontSize: 16,
                    ),
                  ),

                  const SizedBox(
                    height: 4,
                  ),

                  Text(

                    subtitle,

                    style:
                        const TextStyle(

                      color:
                          Colors.grey,
                    ),
                  ),
                ],
              ),
            ),

            const Icon(

              Icons.chevron_right,

              color:
                  Colors.grey,
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // FAQ CARD
  // ============================================================

  Widget _buildFaqCard(
    Map<String, String> faq,
  ) {

    return Container(

      margin:
          const EdgeInsets.only(
        bottom: 12,
      ),

      decoration:
          BoxDecoration(

        color:
            Colors.white,

        borderRadius:
            BorderRadius.circular(18),

        boxShadow: const [

          BoxShadow(

            blurRadius: 8,

            color:
                Colors.black12,
          ),
        ],
      ),

      child: ExpansionTile(

        tilePadding:
            const EdgeInsets.symmetric(

          horizontal: 18,

          vertical: 4,
        ),

        childrenPadding:
            const EdgeInsets.fromLTRB(

          18,
          0,
          18,
          18,
        ),

        shape:
            RoundedRectangleBorder(

          borderRadius:
              BorderRadius.circular(18),
        ),

        collapsedShape:
            RoundedRectangleBorder(

          borderRadius:
              BorderRadius.circular(18),
        ),

        iconColor:
            const Color(0xFF146C43),

        collapsedIconColor:
            Colors.grey,

        title: Text(

          faq["question"]!,

          style:
              const TextStyle(

            fontWeight:
                FontWeight.w600,

            fontSize: 16,
          ),
        ),

        children: [

          Align(

            alignment:
                Alignment.centerLeft,

            child: Text(

              faq["answer"]!,

              style:
                  const TextStyle(

                color:
                    Colors.grey,

                height: 1.5,

                fontSize: 14,
              ),
            ),
          ),
        ],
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

    final displayedFaqs =
        filteredFaqs;

    return Scaffold(

      backgroundColor:
          const Color(0xFFFBECCF),

      appBar: AppBar(

        backgroundColor:
            const Color(0xFFFBECCF),

        elevation: 0,

        iconTheme:
            const IconThemeData(

          color:
              Color(0xFF146C43),
        ),

        title: const Text(

          "Help & Support",

          style: TextStyle(

            color:
                Color(0xFF146C43),

            fontWeight:
                FontWeight.bold,
          ),
        ),
      ),

      body: SafeArea(

        child: SingleChildScrollView(

          padding:
              const EdgeInsets.all(20),

          child: Column(

            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [

              // ==================================================
              // HEADER
              // ==================================================

              Container(

                width:
                    double.infinity,

                padding:
                    const EdgeInsets.all(24),

                decoration:
                    BoxDecoration(

                  color:
                      Colors.white,

                  borderRadius:
                      BorderRadius.circular(24),

                  boxShadow: const [

                    BoxShadow(

                      blurRadius: 10,

                      color:
                          Colors.black12,
                    ),
                  ],
                ),

                child: Column(

                  children: [

                    const Text(

                      "🐝",

                      style:
                          TextStyle(
                        fontSize: 52,
                      ),
                    ),

                    const SizedBox(
                      height: 10,
                    ),

                    const Text(

                      "How Can We Help?",

                      style:
                          TextStyle(

                        fontSize: 26,

                        fontWeight:
                            FontWeight.bold,

                        color:
                            Color(0xFF146C43),
                      ),
                    ),

                    const SizedBox(
                      height: 8,
                    ),

                    const Text(

                      "Find answers to common questions "
                      "or get help with BudgetBee.",

                      textAlign:
                          TextAlign.center,

                      style:
                          TextStyle(

                        color:
                            Colors.grey,

                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(
                height: 24,
              ),

              // ==================================================
              // CONTACT SUPPORT
              // ==================================================

              Container(

                width:
                    double.infinity,

                padding:
                    const EdgeInsets.all(20),

                decoration:
                    BoxDecoration(

                  color:
                      const Color(0xFF146C43),

                  borderRadius:
                      BorderRadius.circular(22),
                ),

                child: Row(

                  children: [

                    const CircleAvatar(

                      radius: 27,

                      backgroundColor:
                          Colors.white24,

                      child: Icon(

                        Icons.support_agent,

                        color:
                            Colors.white,

                        size: 30,
                      ),
                    ),

                    const SizedBox(
                      width: 14,
                    ),

                    const Expanded(

                      child: Column(

                        crossAxisAlignment:
                            CrossAxisAlignment.start,

                        children: [

                          Text(

                            "Need Help?",

                            style:
                                TextStyle(

                              color:
                                  Colors.white,

                              fontSize: 18,

                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),

                          SizedBox(
                            height: 5,
                          ),

                          Text(

                            "Contact BudgetBee support.",

                            style:
                                TextStyle(

                              color:
                                  Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),

                    IconButton(

                      onPressed:
                          showContactSupport,

                      icon:
                          const Icon(

                        Icons.arrow_forward_ios,

                        color:
                            Colors.white,

                        size: 20,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(
                height: 30,
              ),

              // ==================================================
              // FAQ
              // ==================================================

              const Text(

                "Frequently Asked Questions",

                style:
                    TextStyle(

                  fontSize: 22,

                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              const SizedBox(
                height: 16,
              ),

              if (displayedFaqs.isEmpty)

                Container(

                  width:
                      double.infinity,

                  padding:
                      const EdgeInsets.all(30),

                  decoration:
                      BoxDecoration(

                    color:
                        Colors.white,

                    borderRadius:
                        BorderRadius.circular(20),
                  ),

                  child: const Column(

                    children: [

                      Icon(

                        Icons.search_off,

                        size: 50,

                        color:
                            Colors.grey,
                      ),

                      SizedBox(
                        height: 12,
                      ),

                      Text(

                        "No results found",

                        style:
                            TextStyle(

                          fontSize: 18,

                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),

                      SizedBox(
                        height: 6,
                      ),

                      Text(

                        "Try searching with a different keyword.",

                        textAlign:
                            TextAlign.center,

                        style:
                            TextStyle(

                          color:
                              Colors.grey,
                        ),
                      ),
                    ],
                  ),
                )

              else

                ...displayedFaqs.map(
                  _buildFaqCard,
                ),

              const SizedBox(
                height: 30,
              ),

              // ==================================================
              // ABOUT
              // ==================================================

              Container(

                width:
                    double.infinity,

                padding:
                    const EdgeInsets.all(22),

                decoration:
                    BoxDecoration(

                  color:
                      Colors.white,

                  borderRadius:
                      BorderRadius.circular(22),

                  border:
                      Border.all(

                    color:
                        const Color(0xFFD4AF37),
                  ),
                ),

                child: const Column(

                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [

                    Row(

                      children: [

                        Text(

                          "🐝",

                          style:
                              TextStyle(
                            fontSize: 28,
                          ),
                        ),

                        SizedBox(
                          width: 10,
                        ),

                        Text(

                          "About BudgetBee",

                          style:
                              TextStyle(

                            fontSize: 20,

                            fontWeight:
                                FontWeight.bold,

                            color:
                                Color(0xFF146C43),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(
                      height: 14,
                    ),

                    Text(

                      "BudgetBee helps you track income, "
                      "manage expenses, understand your "
                      "financial habits and work towards "
                      "your savings goals.",

                      style:
                          TextStyle(

                        color:
                            Colors.grey,

                        height: 1.5,
                      ),
                    ),

                    SizedBox(
                      height: 14,
                    ),

                    Text(

                      "Version 1.0.0",

                      style:
                          TextStyle(

                        fontWeight:
                            FontWeight.w600,

                        color:
                            Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(
                height: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}