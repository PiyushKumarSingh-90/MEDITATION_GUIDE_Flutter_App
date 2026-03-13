import 'package:flutter/material.dart';
import '../services/storage_service.dart';

// This is the first screen users see when opening the app.
// It shows the app name and logo for 2 seconds, then checks
// if the user is logged in and sends them to the right screen.

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  // initState runs once when this screen is first created
  @override
  void initState() {
    super.initState();
    // After 2 seconds, go to the next screen
    _goToNextScreen();
  }

  // This function waits 2 seconds, then checks login status
  Future<void> _goToNextScreen() async {
    // Wait for 2 seconds (splash screen delay)
    await Future.delayed(const Duration(seconds: 2));

    // Check if widget is still on screen
    if (!mounted) return;

    // Check if user is already logged in
    final isLoggedIn = await StorageService.isLoggedIn();
    if (!mounted) return;

    // If logged in, go to home. Otherwise, go to login.
    if (isLoggedIn) {
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        // Make it fill the entire screen
        width: double.infinity,
        height: double.infinity,

        // Green gradient background (top to bottom)
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF4CAF50),
              Color(0xFF2E7D32),
            ],
          ),
        ),

        // Center everything in the middle of the screen
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // App icon box
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(30),
              ),
              child: const Icon(
                Icons.spa,
                size: 64,
                color: Colors.white,
              ),
            ),

            const SizedBox(height: 24),

            // App title
            const Text(
              'Meditation Guide',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 1.2,
              ),
            ),

            const SizedBox(height: 8),

            // Subtitle
            Text(
              'Find your inner peace',
              style: TextStyle(
                fontSize: 16,
                color: Colors.white.withValues(alpha: 0.8),
                letterSpacing: 0.5,
              ),
            ),

          ],
        ),
      ),
    );
  }
}
