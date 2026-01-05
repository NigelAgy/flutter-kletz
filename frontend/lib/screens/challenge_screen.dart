import 'package:flutter/material.dart';
import '../widgets/custom_buttons.dart';
import '../services/socket_service.dart';
import '../widgets/celebration_overlay.dart';
import 'package:provider/provider.dart';
import '../viewModels/user_state.dart';

class ChallengeScreen extends StatefulWidget {
  final String myPhotoUrl;
  final String otherPhotoUrl;
  final String roomId; // We need roomId here too to finish
  final Map<String, dynamic>? challenge; // Dynamic challenge data

  const ChallengeScreen({
    super.key,
    required this.myPhotoUrl,
    required this.otherPhotoUrl,
    this.roomId = '',
    this.challenge, // Optional challenge data
  });

  @override
  State<ChallengeScreen> createState() => _ChallengeScreenState();
}

class _ChallengeScreenState extends State<ChallengeScreen> {
  final SocketService _socketService = SocketService();
  bool _showCelebration = false;
  int? _earnedPoints;
  bool _pointsCredited = false; // Prevent double-crediting

  @override
  void initState() {
    super.initState();
    _socketService.onChallengeFinished = (data) {
      if (mounted) {
        debugPrint("🎉 Challenge Finished Event Received: $data");
        
        // Extract points robustly
        int? points;
        if (data != null && data['points'] != null) {
          points = int.tryParse(data['points'].toString());
        }
        
        debugPrint("💰 Parsed Points: $points | Existing Earned: $_earnedPoints");
        
        setState(() {
          // Always update points if we have a valid value (or even if null, though usually we want non-null)
          if (points != null) {
             _earnedPoints = points;
          }
          _showCelebration = true;
        });

        // Optimistically update points locally - ONLY ONCE
        if (points != null && points > 0 && !_pointsCredited) {
          debugPrint("✅ Crediting $points points to user state");
          _pointsCredited = true;
          Provider.of<UserState>(context, listen: false).addPoints(points);
          // Refresh global user state (so points update in profile)
          Provider.of<UserState>(context, listen: false).refreshUser();
        }
      }
    };

    // NEW: Handle when partner leaves/cancels the challenge
    _socketService.onPartnerLeft = () {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Your partner left the challenge')),
        );
        _exitChallenge();
      }
    };
  }

  @override
  void dispose() {
    // Clear our specific listeners
    _socketService.onChallengeFinished = null;
    _socketService.onPartnerLeft = null;
    super.dispose();
  }

  void _startCelebration() {
    setState(() {
      _showCelebration = true;
    });
  }

  void _exitChallenge() {
    // Navigate back to map (pop until first)
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  // NEW: Cancel and notify partner
  void _cancelChallenge() {
    if (widget.roomId.isNotEmpty) {
      _socketService.leaveChallenge(widget.roomId);
    }
    _exitChallenge();
  }

  void _finishChallenge() {
    // When 'Done' is clicked, the session is marked as complete for both users
    if (widget.roomId.isNotEmpty) {
      _socketService.finishChallenge(widget.roomId);
    } else {
      // Fallback if no roomId passed (shouldn't happen with correct flow)
      _exitChallenge();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Photos with enhanced visibility
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildAvatar(
                        widget.myPhotoUrl,
                        const Color(0xFF6366F1),
                      ), // Indigo
                      const SizedBox(width: 24),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF8B5CF6), Color(0xFF6366F1)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF6366F1).withValues(alpha: 0.4),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Text(
                          "VS",
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: 2,
                          ),
                        ),
                      ),
                      const SizedBox(width: 24),
                      _buildAvatar(
                        widget.otherPhotoUrl,
                        const Color(0xFFEC4899),
                      ), // Pink
                    ],
                  ),
                  const SizedBox(height: 40),

                  // Dynamic challenge text
                  Text(
                    widget.challenge != null
                        ? widget.challenge!['title'] ??
                              'Complete the challenge together!'
                        : 'Do a "rock-paper-scissors"\nbest of three.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  if (widget.challenge != null &&
                      widget.challenge!['description'] != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12.0),
                      child: Text(
                        widget.challenge!['description'],
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ),

                  const Spacer(),

                  Row(
                    children: [
                      Expanded(
                        child: SecondaryButton(
                          text: "Cancel",
                          onPressed:
                              _cancelChallenge, // Notify partner and leave
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: PrimaryButton(
                          text: "Done",
                          onPressed: _finishChallenge,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (_showCelebration) 
            CelebrationOverlay(
              onFinished: _exitChallenge,
              points: _earnedPoints,
            ),
        ],
      ),
    );
  }

  Widget _buildAvatar(String url, Color borderColor) {
    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: borderColor, width: 4),
        boxShadow: [
          BoxShadow(
            color: borderColor.withValues(alpha: 0.4),
            blurRadius: 16,
            spreadRadius: 2,
          ),
        ],
        image: DecorationImage(image: NetworkImage(url), fit: BoxFit.cover),
      ),
    );
  }
}
