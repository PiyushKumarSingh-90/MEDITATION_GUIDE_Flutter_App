import 'package:flutter/material.dart';
import '../services/storage_service.dart';

// Progress screen - shows user's meditation stats
// (total minutes, total sessions, streak).

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  // User's stats
  int _totalMinutes = 0;
  int _totalSessions = 0;
  int _streak = 0;

  @override
  void initState() {
    super.initState();
    // Load progress data from local storage
    _loadProgress();
  }

  // Get saved progress from storage
  Future<void> _loadProgress() async {
    final progress = await StorageService.getProgress();
    if (mounted) {
      setState(() {
        _totalMinutes = progress['totalMinutes']!;
        _totalSessions = progress['totalSessions']!;
        _streak = progress['streak']!;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 32),

            // --- Title ---
            const Text(
              'Your Progress',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2E7D32),
              ),
            ),

            const SizedBox(height: 8),

            // --- Subtitle ---
            Text(
              'Track your mindfulness journey',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),

            const SizedBox(height: 32),

            // --- Streak card (big green card) ---
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF4CAF50), Color(0xFF81C784)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF4CAF50).withValues(alpha: 0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Fire icon
                  const Icon(
                    Icons.local_fire_department_rounded,
                    color: Colors.white,
                    size: 48,
                  ),
                  const SizedBox(height: 12),

                  // Streak count
                  Text(
                    '$_streak Day${_streak != 1 ? 's' : ''} Streak',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),

                  // Streak message
                  Text(
                    _streak > 0
                        ? 'Keep it going!'
                        : 'Start your streak today!',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // --- Stats cards (Total Minutes and Sessions side by side) ---
            Row(
              children: [
                // Total Minutes card
                Expanded(
                  child: _buildStatCard(
                    icon: Icons.timer_outlined,
                    value: '$_totalMinutes',
                    label: 'Total Minutes',
                  ),
                ),
                const SizedBox(width: 16),
                // Total Sessions card
                Expanded(
                  child: _buildStatCard(
                    icon: Icons.self_improvement,
                    value: '$_totalSessions',
                    label: 'Sessions',
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // --- Encouragement card ---
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Trophy icon
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5E9),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.emoji_events_outlined,
                      color: Color(0xFF4CAF50),
                      size: 28,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Encouragement title
                  Text(
                    _getEncouragementText(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF2E7D32),
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Encouragement subtitle
                  Text(
                    _getEncouragementSubtext(),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  // Build a stat card (used for "Total Minutes" and "Sessions")
  Widget _buildStatCard({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          // Icon in a box
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              icon,
              color: const Color(0xFF4CAF50),
              size: 24,
            ),
          ),
          const SizedBox(height: 16),

          // Big number
          Text(
            value,
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2E7D32),
            ),
          ),
          const SizedBox(height: 4),

          // Label below the number
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  // Get encouragement title based on number of sessions
  String _getEncouragementText() {
    if (_totalSessions == 0) return 'Begin Your Journey';
    if (_totalSessions < 5) return 'Great Start!';
    if (_totalSessions < 15) return 'Building a Habit!';
    return 'Mindfulness Master!';
  }

  // Get encouragement subtitle based on number of sessions
  String _getEncouragementSubtext() {
    if (_totalSessions == 0) {
      return 'Complete your first meditation session to start tracking your progress.';
    }
    if (_totalSessions < 5) {
      return 'You have completed $_totalSessions session${_totalSessions != 1 ? 's' : ''}. Keep going!';
    }
    if (_totalSessions < 15) {
      return 'You are building a great meditation habit. Stay consistent!';
    }
    return 'You have meditated for $_totalMinutes minutes across $_totalSessions sessions. Amazing!';
  }
}
