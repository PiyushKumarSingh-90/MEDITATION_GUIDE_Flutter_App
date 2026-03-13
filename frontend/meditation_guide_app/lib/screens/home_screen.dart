import 'package:flutter/material.dart';
import 'dart:math';
import '../models/meditation_model.dart';
import '../services/storage_service.dart';
import '../widgets/meditation_card.dart';
import 'meditation_player_screen.dart';
import 'timer_screen.dart';
import 'progress_screen.dart';

// Home screen - the main screen after login.
// Has 3 tabs at the bottom: Home, Timer, Progress.

class HomeScreen extends StatefulWidget 
{
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> 
{
  // Which tab is selected (0 = Home, 1 = Timer, 2 = Progress)
  int _currentIndex = 0;

  // User's name to show in greeting
  String _userName = 'Meditator';

  // List of motivational quotes
  final List<String> _quotes = [
    '"Breathe in peace, breathe out stress."',
    '"Stillness is where creativity and solutions are found."',
    '"The present moment is filled with joy and happiness."',
    '"Peace comes from within. Do not seek it without."',
    '"In the midst of movement and chaos, keep stillness inside of you."',
    '"Meditation is not about stopping thoughts, but recognizing them."',
    '"The quieter you become, the more you can hear."',
    '"Your calm mind is the ultimate weapon against your challenges."',
  ];

  @override
  void initState() {
    super.initState();
    // Load the user's name from storage
    _loadUserName();
  }

  // Get user's name from local storage
  Future<void> _loadUserName() async {
    final name = await StorageService.getUserName();
    if (mounted) {
      setState(() {
        _userName = name;
      });
    }
  }

  // Return greeting based on time of day
  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  // Pick a random quote from the list
  String _getRandomQuote() {
    return _quotes[Random().nextInt(_quotes.length)];
  }

  // Convert icon name (String) to actual Flutter icon
  IconData _getIconForSession(String iconName) {
    if (iconName == 'spa') return Icons.spa;
    if (iconName == 'self_improvement') return Icons.self_improvement;
    if (iconName == 'psychology') return Icons.psychology;
    if (iconName == 'nightlight_round') return Icons.nightlight_round;
    return Icons.spa; // default icon
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F8F4),

      // Show different screen based on selected tab
      body: _getScreen(),

      // Bottom navigation bar with 3 tabs
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          backgroundColor: Colors.transparent,
          elevation: 0,
          selectedItemColor: const Color(0xFF4CAF50),
          unselectedItemColor: Colors.grey[400],
          type: BottomNavigationBarType.fixed,
          selectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.timer_rounded),
              label: 'Timer',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart_rounded),
              label: 'Progress',
            ),
          ],
        ),
      ),
    );
  }

  // Return the correct screen based on selected tab
  Widget _getScreen() {
    if (_currentIndex == 0) {
      return _buildHomeContent();
    } else if (_currentIndex == 1) {
      return const TimerScreen();
    } else {
      return const ProgressScreen();
    }
  }

  // Build the home tab content
  Widget _buildHomeContent() {
    // Get list of meditation sessions
    final sessions = MeditationModel.getSessions();

    // Build a list of MeditationCard widgets using a simple for loop
    List<Widget> sessionCards = [];
    for (int i = 0; i < sessions.length; i++) {
      sessionCards.add(
        MeditationCard(
          icon: _getIconForSession(sessions[i].icon),
          title: sessions[i].title,
          duration: sessions[i].duration,
          onTap: () {
            // Open the meditation player screen
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => MeditationPlayerScreen(
                  meditation: sessions[i],
                ),
              ),
            );
          },
        ),
      );
    }

    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Header with greeting and logout button ---
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Greeting text
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _getGreeting(),
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2E7D32),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _userName,
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),

                  // Logout button
                  GestureDetector(
                    onTap: () async {
                      await StorageService.logout();
                      if (!mounted) return;
                      Navigator.pushReplacementNamed(context, '/login');
                    },
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5E9),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.logout_rounded,
                        color: Color(0xFF4CAF50),
                        size: 22,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // --- Motivational quote card ---
            Container(
              margin: const EdgeInsets.fromLTRB(24, 24, 24, 8),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF4CAF50), Color(0xFF81C784)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF4CAF50).withValues(alpha: 0.3),
                    blurRadius: 15,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.format_quote_rounded,
                        color: Colors.white70,
                        size: 28,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Daily Inspiration',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _getRandomQuote(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Take a moment to breathe and relax',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),

            // --- Section title ---
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 24, 24, 8),
              child: Text(
                'Guided Sessions',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2E7D32),
                ),
              ),
            ),

            // --- Meditation session cards ---
            // Using the list we built with the for loop above
            ...sessionCards,

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
