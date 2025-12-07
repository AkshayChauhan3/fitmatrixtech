import 'package:fitmatrixtech/pages/trainer_registration_page.dart';
import 'package:fitmatrixtech/pages/user_registration_page.dart';
import 'package:flutter/material.dart';

class RegistrationPage extends StatelessWidget {
  const RegistrationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 1. Background: Using the Soft White we discussed
      backgroundColor: const Color(0xFFFAFAFA),

      appBar: AppBar(
        backgroundColor: const Color(0xFFFAFAFA),
        elevation: 0, // Removes the shadow for a cleaner look
        centerTitle: true,
        // Empty title looks cleaner on modern apps, or keep it minimal
        title: const Text(
          "FitMatrix",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // --- HEADER TEXT SECTION ---
              const Text(
                "Choose your role",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 32, // Much bigger
                  fontWeight: FontWeight.w800, // Extra Bold
                  color: Color(0xFF1C1C1E), // Deep Black
                  letterSpacing: -1.0, // Tighter letters looks more modern
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                "Select how you want to use FitMatrix to get started.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey, // Softer gray for subtitle
                  fontWeight: FontWeight.w500,
                ),
              ),

              const SizedBox(height: 50),

              // --- BUTTON 1: USER (Purple Theme) ---
              _buildBentoButton(
                title: "Register as Member",
                subtitle: "Track workouts & join classes",
                color: const Color(0xFF9F85FF), // Soft Purple
                icon: Icons.person_outline_rounded,
                textColor: Colors.white,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => UserRegistrationPage(),
                    ),
                  );
                },
              ),

              const SizedBox(height: 20),

              // --- BUTTON 2: TRAINER (Black Theme) ---
              _buildBentoButton(
                title: "Register as Trainer",
                subtitle: "Manage clients & create plans",
                color: const Color(0xFF1C1C1E), // Deep Black
                icon: Icons.fitness_center_rounded,
                textColor: Colors.white,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => TrainerRegistrationPage(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- CUSTOM WIDGET BUILDER ---
  Widget _buildBentoButton({
    required String title,
    required String subtitle,
    required Color color,
    required IconData icon,
    required Color textColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 100, // Fixed height for a substantial feel
        padding: const EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(28), // Big rounded corners
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.4), // Matches button color
              blurRadius: 20,
              offset: const Offset(0, 10), // Soft drop shadow
            ),
          ],
        ),
        child: Row(
          children: [
            // 1. The Icon Circle
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2), // Glassy look
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: textColor, size: 24),
            ),

            const SizedBox(width: 20),

            // 2. The Text Column
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: textColor.withValues(alpha: 0.8),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),

            // 3. The Arrow
            Icon(Icons.arrow_forward_ios_rounded, color: textColor, size: 18),
          ],
        ),
      ),
    );
  }
}
