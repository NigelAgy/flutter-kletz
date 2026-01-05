import 'dart:math';
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class CelebrationOverlay extends StatefulWidget {
  final VoidCallback onFinished;
  final int? points;

  const CelebrationOverlay({super.key, required this.onFinished, this.points});

  @override
  State<CelebrationOverlay> createState() => _CelebrationOverlayState();
}

class _CelebrationOverlayState extends State<CelebrationOverlay>
    with TickerProviderStateMixin {
  late ConfettiController _confettiControllerLeft;
  late ConfettiController _confettiControllerRight;
  late AnimationController _textController;
  late Animation<double> _textScaleAnimation;
  late Animation<double> _textFadeAnimation;

  @override
  void initState() {
    super.initState();

    // Initialize confetti controllers
    _confettiControllerLeft =
        ConfettiController(duration: const Duration(seconds: 3));
    _confettiControllerRight =
        ConfettiController(duration: const Duration(seconds: 3));

    // Initialize text animation
    _textController = AnimationController(
       vsync: this,
       duration: const Duration(milliseconds: 800),
    );

    _textScaleAnimation = CurvedAnimation(
      parent: _textController,
      curve: Curves.elasticOut,
    );
     
    _textFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _textController, curve: Curves.easeIn),
    );

    // Start everything
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startCelebration();
    });
  }

  void _startCelebration() async {
    // 1. Start Confetti
    _confettiControllerLeft.play();
    _confettiControllerRight.play();

    // 2. Animate Text in after a slight delay
    await Future.delayed(const Duration(milliseconds: 300));
    _textController.forward();

    // 3. Wait for the whole sequence to finish (approx 4 seconds)
    // Lottie plays automatically/loops, but we want to exit after a few seconds
    await Future.delayed(const Duration(seconds: 4));
    
    // 4. Callback to finish
    widget.onFinished();
  }

  @override
  void dispose() {
    _confettiControllerLeft.dispose();
    _confettiControllerRight.dispose();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Stack(
        children: [
          // Semi-transparent dark background
          Positioned.fill(
            child: Container(
              color: Colors.black.withValues(alpha: 0.85),
            ),
          ),

          // Lottie Animation (Center)
          // Using a high-quality Trophy/Success animation
          Center(
            child: Lottie.network(
              'https://assets10.lottiefiles.com/packages/lf20_touohxv0.json',
              width: 300,
              height: 300,
              fit: BoxFit.contain,
              repeat: true,
            ),
          ),

          // Confetti Left
          Align(
            alignment: Alignment.topLeft,
            child: ConfettiWidget(
              confettiController: _confettiControllerLeft,
              blastDirection: pi / 4, // 45 degrees
              emissionFrequency: 0.05,
              numberOfParticles: 20,
              maxBlastForce: 50,
              minBlastForce: 20,
              gravity: 0.2,
              colors: const [
                Colors.green,
                Colors.blue,
                Colors.pink,
                Colors.orange,
                Colors.purple,
                Colors.amber,
              ],
            ),
          ),

          // Confetti Right
          Align(
            alignment: Alignment.topRight,
            child: ConfettiWidget(
              confettiController: _confettiControllerRight,
              blastDirection: 3 * pi / 4, // 135 degrees
              emissionFrequency: 0.05,
              numberOfParticles: 20,
              maxBlastForce: 50,
              minBlastForce: 20,
              gravity: 0.2,
              colors: const [
                Colors.green,
                Colors.blue,
                Colors.pink,
                Colors.orange,
                Colors.purple,
                Colors.amber,
              ],
            ),
          ),

          // Text Overlay
          Positioned(
            bottom: MediaQuery.of(context).size.height * 0.2,
            left: 0,
            right: 0,
            child: FadeTransition(
              opacity: _textFadeAnimation,
              child: ScaleTransition(
                scale: _textScaleAnimation,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "CHALLENGE",
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        colors: [Colors.yellow, Colors.orange, Colors.red],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ).createShader(bounds),
                      child: const Text(
                        "COMPLETE!",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 48,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                          shadows: [
                            BoxShadow(
                              color: Colors.black45,
                              blurRadius: 10,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (widget.points != null) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.5),
                          ),
                        ),
                        child: Text(
                          "+${widget.points} PTS",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
