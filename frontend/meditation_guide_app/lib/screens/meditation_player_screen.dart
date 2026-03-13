import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../models/meditation_model.dart';
import '../services/storage_service.dart';

// Meditation Player screen - plays audio for a meditation session.
// Shows play/pause/stop buttons and a progress bar.

class MeditationPlayerScreen extends StatefulWidget {
  // The meditation session to play
  final MeditationModel meditation;

  const MeditationPlayerScreen({
    super.key,
    required this.meditation,
  });

  @override
  State<MeditationPlayerScreen> createState() =>
      _MeditationPlayerScreenState();
}

class _MeditationPlayerScreenState extends State<MeditationPlayerScreen> {
  // Audio player to play meditation sounds
  final AudioPlayer _audioPlayer = AudioPlayer();

  // Track if audio is currently playing
  bool _isPlaying = false;

  // Total length of the audio
  Duration _duration = Duration.zero;

  // Current position in the audio
  Duration _position = Duration.zero;

  @override
  void initState() {
    super.initState();
    // Set up audio listeners
    _setupAudio();
  }

  // Listen to audio events (duration changes, position changes, completion)
  void _setupAudio() {
    // When we know the total duration of the audio
    _audioPlayer.onDurationChanged.listen((duration) {
      if (mounted) {
        setState(() {
          _duration = duration;
        });
      }
    });

    // When the current position changes (every second)
    _audioPlayer.onPositionChanged.listen((position) {
      if (mounted) {
        setState(() {
          _position = position;
        });
      }
    });

    // When the audio finishes playing
    _audioPlayer.onPlayerComplete.listen((_) {
      if (mounted) {
        setState(() {
          _isPlaying = false;
          _position = Duration.zero;
        });
        _onMeditationComplete();
      }
    });
  }

  // Start playing the audio
  Future<void> _playAudio() async {
    try {
      await _audioPlayer.play(AssetSource(
        widget.meditation.audioFile.replaceFirst('assets/', ''),
      ));
      setState(() {
        _isPlaying = true;
      });
    } catch (e) {
      // Show error if audio file not found
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              'Audio file not found. Add audio files to assets/audio/ folder.',
            ),
            backgroundColor: Colors.orange[700],
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    }
  }

  // Pause the audio
  Future<void> _pauseAudio() async {
    await _audioPlayer.pause();
    setState(() {
      _isPlaying = false;
    });
  }

  // Stop the audio and reset position
  Future<void> _stopAudio() async {
    await _audioPlayer.stop();
    setState(() {
      _isPlaying = false;
      _position = Duration.zero;
    });
  }

  // Save progress when meditation is completed
  void _onMeditationComplete() async {
    await StorageService.addMeditationSession(
      widget.meditation.durationMinutes,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Great job! Session completed.'),
        backgroundColor: const Color(0xFF4CAF50),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  // Format duration as "MM:SS" (e.g., "05:30")
  String _formatDuration(Duration d) {
    int minutes = d.inMinutes;
    int seconds = d.inSeconds % 60;
    String minutesStr = minutes.toString().padLeft(2, '0');
    String secondsStr = seconds.toString().padLeft(2, '0');
    return '$minutesStr:$secondsStr';
  }

  @override
  void dispose() {
    // Clean up audio player when leaving screen
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Calculate progress (0.0 to 1.0) for the progress bar
    double progress = 0.0;
    if (_duration.inMilliseconds > 0) {
      progress = _position.inMilliseconds / _duration.inMilliseconds;
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF1F8F4),

      // Top bar with back button and title
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF2E7D32)),
          onPressed: () {
            _stopAudio();
            Navigator.pop(context);
          },
        ),
        title: Text(
          widget.meditation.title,
          style: const TextStyle(
            color: Color(0xFF2E7D32),
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),

      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(),

            // --- Big circular icon ---
            Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFE8F5E9),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF4CAF50).withValues(alpha: 0.2),
                    blurRadius: 30,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Icon(
                Icons.spa,
                size: _isPlaying ? 80 : 60,
                color: const Color(0xFF4CAF50),
              ),
            ),

            const SizedBox(height: 40),

            // --- Duration label ---
            Text(
              widget.meditation.duration,
              style: const TextStyle(
                fontSize: 18,
                color: Color(0xFF81C784),
                fontWeight: FontWeight.w500,
              ),
            ),

            const SizedBox(height: 24),

            // --- Timer display (current position) ---
            Text(
              _formatDuration(_position),
              style: const TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.w300,
                color: Color(0xFF2E7D32),
                letterSpacing: 4,
              ),
            ),

            const SizedBox(height: 24),

            // --- Progress bar ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  backgroundColor: const Color(0xFFE8F5E9),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    Color(0xFF4CAF50),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 8),

            // --- Time labels (current / total) ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _formatDuration(_position),
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    _formatDuration(_duration),
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

            const Spacer(),

            // --- Control buttons (Stop, Play/Pause, Complete) ---
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Stop button
                GestureDetector(
                  onTap: _stopAudio,
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5E9),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.stop_rounded,
                      color: Color(0xFF4CAF50),
                      size: 28,
                    ),
                  ),
                ),

                const SizedBox(width: 24),

                // Play / Pause button
                GestureDetector(
                  onTap: _isPlaying ? _pauseAudio : _playAudio,
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: const Color(0xFF4CAF50),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF4CAF50).withValues(alpha: 0.4),
                          blurRadius: 20,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Icon(
                      _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 40,
                    ),
                  ),
                ),

                const SizedBox(width: 24),

                // Complete (checkmark) button
                GestureDetector(
                  onTap: () {
                    _stopAudio();
                    _onMeditationComplete();
                    Navigator.pop(context);
                  },
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5E9),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: Color(0xFF4CAF50),
                      size: 28,
                    ),
                  ),
                ),
              ],
            ),

            const Spacer(),
          ],
        ),
      ),
    );
  }
}
