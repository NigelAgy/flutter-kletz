import 'package:flutter/material.dart';
import '../widgets/custom_buttons.dart';
import '../services/socket_service.dart';

class ChallengeScreen extends StatefulWidget {
  final String myPhotoUrl;
  final String otherPhotoUrl;
  final String roomId; // We need roomId here too to finish

  const ChallengeScreen({
    super.key,
    required this.myPhotoUrl,
    required this.otherPhotoUrl,
    this.roomId = '', // Optional for now if we track it in service, but better explicit
  });

  @override
  State<ChallengeScreen> createState() => _ChallengeScreenState();
}

class _ChallengeScreenState extends State<ChallengeScreen> {
  final SocketService _socketService = SocketService();
  
  @override
  void initState() {
    super.initState();
    _socketService.onChallengeFinished = () {
      if (mounted) {
         _exitChallenge();
      }
    };
  }
  
  void _exitChallenge() {
      // Navigate back to map (pop until first)
      Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _finishChallenge() {
    // In a real app we might want both to click done? 
    // Or just one ends it for both. The prompt implies "When 'Done' is clicked, the session is marked as complete."
    // Let's assume one click finishes it for the room.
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
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Photos
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildAvatar(widget.myPhotoUrl),
                  const SizedBox(width: 20),
                  const Text("VS", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.grey)),
                  const SizedBox(width: 20),
                  _buildAvatar(widget.otherPhotoUrl),
                ],
              ),
              const SizedBox(height: 40),
              
              const Text(
                "Do a \"rock-paper-scissors\"\nbest of three.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              
              const Spacer(),
              
              Row(
                children: [
                  Expanded(
                    child: SecondaryButton(
                      text: "Cancel",
                      onPressed: _exitChallenge, // Just leave locally? Or cancel session?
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
    );
  }

  Widget _buildAvatar(String url) {
    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.green, width: 4),
        image: DecorationImage(
          image: NetworkImage(url),
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}

