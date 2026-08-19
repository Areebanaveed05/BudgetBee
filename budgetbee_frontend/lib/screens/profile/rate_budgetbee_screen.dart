import 'package:flutter/material.dart';

class RateBudgetBeeScreen extends StatefulWidget {
  const RateBudgetBeeScreen({super.key});

  @override
  State<RateBudgetBeeScreen> createState() =>
      _RateBudgetBeeScreenState();
}

class _RateBudgetBeeScreenState
    extends State<RateBudgetBeeScreen> {
  int selectedRating = 0;

  final TextEditingController feedbackController =
      TextEditingController();

  bool submitted = false;

  @override
  void dispose() {
    feedbackController.dispose();
    super.dispose();
  }

  String get ratingMessage {
    switch (selectedRating) {
      case 1:
        return "We're sorry BudgetBee didn't meet your expectations.";
      case 2:
        return "We'd love to know how we can improve.";
      case 3:
        return "Thanks! Your feedback helps us improve BudgetBee.";
      case 4:
        return "That's great! We're happy you're enjoying BudgetBee.";
      case 5:
        return "Wow! We're so glad you love BudgetBee! 🐝";
      default:
        return "Tap the stars to rate your BudgetBee experience.";
    }
  }

  void submitRating() {
    if (selectedRating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Please select a rating first.",
          ),
        ),
      );
      return;
    }

    setState(() {
      submitted = true;
    });
  }

  void resetRating() {
    setState(() {
      selectedRating = 0;
      submitted = false;
      feedbackController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBECCF),

      appBar: AppBar(
        backgroundColor: const Color(0xFFFBECCF),
        elevation: 0,

        iconTheme: const IconThemeData(
          color: Color(0xFF146C43),
        ),

        title: const Text(
          "Rate BudgetBee",
          style: TextStyle(
            color: Color(0xFF146C43),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),

          child: submitted
              ? _buildThankYou()
              : _buildRatingContent(),
        ),
      ),
    );
  }

  // ============================================================
  // RATING CONTENT
  // ============================================================

  Widget _buildRatingContent() {
    return Column(
      children: [
        const SizedBox(height: 20),

        // --------------------------------------------------------
        // Bee
        // --------------------------------------------------------

        Container(
          width: 120,
          height: 120,

          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,

            boxShadow: const [
              BoxShadow(
                blurRadius: 12,
                color: Colors.black12,
              ),
            ],
          ),

          child: const Center(
            child: Text(
              "🐝",
              style: TextStyle(
                fontSize: 65,
              ),
            ),
          ),
        ),

        const SizedBox(height: 28),

        // --------------------------------------------------------
        // Heading
        // --------------------------------------------------------

        const Text(
          "Enjoying BudgetBee?",
          textAlign: TextAlign.center,

          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.bold,
            color: Color(0xFF146C43),
          ),
        ),

        const SizedBox(height: 10),

        const Text(
          "Your feedback helps us make BudgetBee better for everyone.",
          textAlign: TextAlign.center,

          style: TextStyle(
            color: Colors.grey,
            fontSize: 16,
            height: 1.5,
          ),
        ),

        const SizedBox(height: 32),

        // --------------------------------------------------------
        // Rating Card
        // --------------------------------------------------------

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),

          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),

            boxShadow: const [
              BoxShadow(
                blurRadius: 10,
                color: Colors.black12,
              ),
            ],
          ),

          child: Column(
            children: [
              const Text(
                "How would you rate your experience?",
                textAlign: TextAlign.center,

                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 22),

              // --------------------------------------------------
              // Stars
              // --------------------------------------------------

              Row(
                mainAxisAlignment:
                    MainAxisAlignment.center,

                children: List.generate(
                  5,
                  (index) {
                    final rating = index + 1;

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedRating = rating;
                        });
                      },

                      child: Padding(
                        padding:
                            const EdgeInsets.symmetric(
                          horizontal: 5,
                        ),

                        child: Icon(
                          rating <= selectedRating
                              ? Icons.star_rounded
                              : Icons
                                  .star_border_rounded,

                          size: 48,

                          color:
                              const Color(0xFFD4AF37),
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 18),

              AnimatedSwitcher(
                duration:
                    const Duration(milliseconds: 250),

                child: Text(
                  ratingMessage,
                  key: ValueKey(
                    ratingMessage,
                  ),

                  textAlign: TextAlign.center,

                  style: const TextStyle(
                    color: Colors.grey,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // --------------------------------------------------------
        // Feedback
        // --------------------------------------------------------

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),

          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),

            boxShadow: const [
              BoxShadow(
                blurRadius: 8,
                color: Colors.black12,
              ),
            ],
          ),

          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [
              const Text(
                "Tell us more",
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 6),

              const Text(
                "Optional feedback",
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 13,
                ),
              ),

              const SizedBox(height: 14),

              TextField(
                controller: feedbackController,

                maxLines: 5,

                textInputAction:
                    TextInputAction.newline,

                decoration: InputDecoration(
                  hintText:
                      "What do you like or what can we improve?",

                  filled: true,
                  fillColor:
                      const Color(0xFFF9F9F9),

                  prefixIcon: const Padding(
                    padding:
                        EdgeInsets.only(bottom: 70),

                    child: Icon(
                      Icons
                          .chat_bubble_outline,
                      color:
                          Color(0xFF146C43),
                    ),
                  ),

                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(18),

                    borderSide:
                        BorderSide.none,
                  ),

                  focusedBorder:
                      OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(18),

                    borderSide:
                        const BorderSide(
                      color:
                          Color(0xFF146C43),
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 28),

        // --------------------------------------------------------
        // Submit
        // --------------------------------------------------------

        SizedBox(
          width: double.infinity,
          height: 58,

          child: ElevatedButton.icon(
            onPressed: submitRating,

            style:
                ElevatedButton.styleFrom(
              backgroundColor:
                  const Color(0xFF146C43),

              foregroundColor:
                  Colors.white,

              elevation: 3,

              shape:
                  RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.circular(18),
              ),
            ),

            icon: const Icon(
              Icons.star_rounded,
            ),

            label: const Text(
              "Submit Rating",
              style: TextStyle(
                fontSize: 17,
                fontWeight:
                    FontWeight.bold,
              ),
            ),
          ),
        ),

        const SizedBox(height: 14),

        // --------------------------------------------------------
        // Maybe Later
        // --------------------------------------------------------

        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },

          child: const Text(
            "Maybe Later",
            style: TextStyle(
              color: Colors.grey,
              fontSize: 15,
            ),
          ),
        ),

        const SizedBox(height: 20),
      ],
    );
  }

  // ============================================================
  // THANK YOU
  // ============================================================

  Widget _buildThankYou() {
    return Column(
      children: [
        const SizedBox(height: 70),

        Container(
          width: 130,
          height: 130,

          decoration: BoxDecoration(
            color: const Color(0xFFE8F5EC),
            shape: BoxShape.circle,

            boxShadow: const [
              BoxShadow(
                blurRadius: 12,
                color: Colors.black12,
              ),
            ],
          ),

          child: const Center(
            child: Icon(
              Icons.check_circle_rounded,
              size: 80,
              color: Color(0xFF146C43),
            ),
          ),
        ),

        const SizedBox(height: 30),

        const Text(
          "Thank You! 🐝",
          textAlign: TextAlign.center,

          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.bold,
            color: Color(0xFF146C43),
          ),
        ),

        const SizedBox(height: 14),

        Text(
          selectedRating >= 4
              ? "We're so happy you had a great experience with BudgetBee!"
              : "Thank you for your honest feedback. "
                  "We'll use it to make BudgetBee better.",

          textAlign: TextAlign.center,

          style: const TextStyle(
            color: Colors.grey,
            fontSize: 16,
            height: 1.6,
          ),
        ),

        const SizedBox(height: 30),

        // Rating summary

        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 28,
            vertical: 18,
          ),

          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius:
                BorderRadius.circular(20),

            boxShadow: const [
              BoxShadow(
                blurRadius: 8,
                color: Colors.black12,
              ),
            ],
          ),

          child: Row(
            mainAxisSize: MainAxisSize.min,

            children: [
              Text(
                "$selectedRating",
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color:
                      Color(0xFF146C43),
                ),
              ),

              const SizedBox(width: 8),

              const Icon(
                Icons.star_rounded,
                color: Color(0xFFD4AF37),
                size: 32,
              ),

              const SizedBox(width: 8),

              const Text(
                "Your Rating",
                style: TextStyle(
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 35),

        SizedBox(
          width: double.infinity,
          height: 55,

          child: ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
            },

            style:
                ElevatedButton.styleFrom(
              backgroundColor:
                  const Color(0xFF146C43),

              foregroundColor:
                  Colors.white,

              shape:
                  RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.circular(18),
              ),
            ),

            child: const Text(
              "Done",
              style: TextStyle(
                fontSize: 17,
                fontWeight:
                    FontWeight.bold,
              ),
            ),
          ),
        ),

        const SizedBox(height: 15),

        TextButton(
          onPressed: resetRating,
          child: const Text(
            "Rate Again",
            style: TextStyle(
              color: Color(0xFF146C43),
            ),
          ),
        ),
      ],
    );
  }
}