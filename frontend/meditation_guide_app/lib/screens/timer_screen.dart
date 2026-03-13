import 'dart:async';
import 'package:flutter/material.dart';
import '../services/storage_service.dart';

// Timer screen - user picks a time (5, 10, 15, or 20 minutes)
// and starts a countdown meditation timer.

class TimerScreen extends StatefulWidget {
  const TimerScreen({super.key});

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  // Which duration is selected (in minutes)
  int _selectedMinutes = 5;

  // How many seconds are left in the countdown
  int _remainingSeconds = 5 * 60; // 5 minutes = 300 seconds

  // Is the timer currently running?
  bool _isRunning = false;

  // The timer that counts down every second
  Timer? _timer;

  @override
  void dispose() {
    // Cancel the timer when leaving the screen
    _timer?.cancel();
    super.dispose();
  }

  // When user taps a duration chip (5, 10, 15, or 20 min)
  void _selectDuration(int minutes) {
    // Don't change duration while timer is running
    if (_isRunning) return;

    setState(() {
      _selectedMinutes = minutes;
      _remainingSeconds = minutes * 60;
    });
  }

  // Start the countdown timer
  void _startTimer() {
    setState(() {
      _isRunning = true;
    });

    // Run this function every 1 second
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        // Decrease by 1 second
        setState(() {
          _remainingSeconds = _remainingSeconds - 1;
        });
      } else {
        // Timer finished!
        _stopTimer();
        _onTimerComplete();
      }
    });
  }

  // Stop the timer and reset
  void _stopTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _remainingSeconds = _selectedMinutes * 60;
    });
  }

  // When timer reaches zero, save the session and show a dialog
  void _onTimerComplete() async {
    // Save this meditation session to storage
    await StorageService.addMeditationSession(_selectedMinutes);

    if (!mounted) return;

    // Show completion dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Checkmark icon
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.check_circle_outline,
                color: Color(0xFF4CAF50),
                size: 48,
              ),
            ),

            const SizedBox(height: 20),

            // "Great job!" text
            const Text(
              'Great job!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2E7D32),
              ),
            ),

            const SizedBox(height: 8),

            // Completion message
            Text(
              'You completed your $_selectedMinutes minute meditation.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
        actions: [
          // "Done" button to close the dialog
          Center(
            child: TextButton(
              onPressed: () => Navigator.pop(context),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF4CAF50),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Done',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Format seconds into "MM:SS" (e.g., 300 seconds -> "05:00")
  String _formatTime(int totalSeconds) {
    int minutes = totalSeconds ~/ 60; // integer division
    int seconds = totalSeconds % 60;  // remainder
    String minutesStr = minutes.toString().padLeft(2, '0');
    String secondsStr = seconds.toString().padLeft(2, '0');
    return '$minutesStr:$secondsStr';
  }

  @override
  Widget build(BuildContext context) {
    // Calculate progress (0.0 to 1.0) based on how much time has passed
    double progress = 0.0;
    if (_isRunning) {
      progress = 1 - (_remainingSeconds / (_selectedMinutes * 60));
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          children: [
            const SizedBox(height: 32),

            // --- Title ---
            const Text(
              'Meditation Timer',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2E7D32),
              ),
            ),

            const SizedBox(height: 8),

            // --- Subtitle ---
            Text(
              'Choose your duration and begin',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),

            const SizedBox(height: 32),

            // --- Duration selector chips (5, 10, 15, 20 min) ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildDurationChip(5),
                _buildDurationChip(10),
                _buildDurationChip(15),
                _buildDurationChip(20),
              ],
            ),

            const SizedBox(height: 48),

            // --- Timer circle ---
            SizedBox(
              width: 250,
              height: 250,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Circular progress ring
                  SizedBox(
                    width: 250,
                    height: 250,
                    child: CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 8,
                      backgroundColor: const Color(0xFFE8F5E9),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Color(0xFF4CAF50),
                      ),
                      strokeCap: StrokeCap.round,
                    ),
                  ),

                  // Time text in the center
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _formatTime(_remainingSeconds),
                        style: const TextStyle(
                          fontSize: 52,
                          fontWeight: FontWeight.w300,
                          color: Color(0xFF2E7D32),
                          letterSpacing: 4,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _isRunning ? 'Meditating...' : 'Ready',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 48),

            // --- Play/Stop button ---
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (_isRunning)
                  // Show STOP button when timer is running
                  GestureDetector(
                    onTap: _stopTimer,
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: Colors.red[50],
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Icon(
                        Icons.stop_rounded,
                        color: Colors.red[400],
                        size: 36,
                      ),
                    ),
                  )
                else
                  // Show PLAY button when timer is not running
                  GestureDetector(
                    onTap: _startTimer,
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: const Color(0xFF4CAF50),
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF4CAF50).withValues(alpha: 0.4),
                            blurRadius: 20,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 36,
                      ),
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  // Build a single duration chip button (e.g., "5 min")
  Widget _buildDurationChip(int minutes) {
    // Check if this chip is the selected one
    bool isSelected = (_selectedMinutes == minutes);

    return GestureDetector(
      onTap: () => _selectDuration(minutes),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF4CAF50) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? const Color(0xFF4CAF50).withValues(alpha: 0.3)
                  : Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Text(
          '$minutes min',
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF2E7D32),
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}
