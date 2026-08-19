import 'package:flutter/material.dart';

class GoalEmptyState extends StatelessWidget {
  final VoidCallback onCreateGoal;
  final bool isLoading;

  const GoalEmptyState({
    super.key,
    required this.onCreateGoal,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            // ==================================================
            // ICON
            // ==================================================

            const Icon(
              Icons.flag_circle_outlined,
              size: 90,
              color: Color(0xFFD4AF37),
            ),

            const SizedBox(height: 20),

            // ==================================================
            // TITLE
            // ==================================================

            const Text(
              "No Goals Yet",
              textAlign: TextAlign.center,

              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Color(0xFF146C43),
              ),
            ),

            const SizedBox(height: 12),

            // ==================================================
            // DESCRIPTION
            // ==================================================

            const Text(
              "Create your first savings goal and start turning your dreams into reality.",

              textAlign: TextAlign.center,

              style: TextStyle(
                color: Colors.grey,
                fontSize: 16,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 30),

            // ==================================================
            // CREATE BUTTON
            // ==================================================

            SizedBox(
              width: 220,
              height: 52,

              child: ElevatedButton(
                onPressed:
                    isLoading ? null : onCreateGoal,

                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      const Color(0xFF146C43),

                  foregroundColor:
                      Colors.white,

                  disabledBackgroundColor:
                      const Color(0xFF146C43)
                          .withOpacity(0.6),

                  shape:
                      RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(18),
                  ),
                ),

                child: isLoading
                    ? const SizedBox(
                        width: 22,
                        height: 22,

                        child:
                            CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : const Text(
                        "Create Goal",

                        style: TextStyle(
                          fontSize: 16,
                          fontWeight:
                              FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}