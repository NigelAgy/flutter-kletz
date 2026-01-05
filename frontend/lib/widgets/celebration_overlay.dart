import 'dart:math';
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class CelebrationOverlay extends StatefulWidget {
  final VoidCallback onFinished;
  final int? points;

  const CelebrationOverlay({
    super.key,
    required this.onFinished,
    this.points,
  });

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

  // Points animations
  late AnimationController _pointsController;
  late Animation<double> _pointsScaleAnimation;
  late Animation<double> _pointsFadeAnimation;
  late Animation<int> _pointsCountAnimation;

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

    // Initialize points animation
    _pointsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _pointsScaleAnimation = CurvedAnimation(
      parent: _pointsController,
      curve: const Interval(0.0, 0.5, curve: Curves.elasticOut),
    );

    _pointsFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _pointsController,
        curve: const Interval(0.0, 0.3, curve: Curves.easeIn),
      ),
    );

    int targetPoints = widget.points ?? 0;
    _pointsCountAnimation = IntTween(begin: 0, end: targetPoints).animate(
      CurvedAnimation(
        parent: _pointsController,
        curve: const Interval(0.2, 1.0, curve: Curves.easeOutExpo),
      ),
    );

    // Start everything
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startCelebration();
    });
  }

  @override
  void didUpdateWidget(CelebrationOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    // If points were null/0 and now we have points, start the points animation
    // Or if points merely changed to a higher value
    int oldPoints = oldWidget.points ?? 0;
    int newPoints = widget.points ?? 0;

    if (newPoints > oldPoints) {
       // Update the tween end value effectively by recreating the animation
       // We can't easily change Tween end, but we can animate from current value?
       // For simplicity, just reset to 0 -> newPoints
       
       _pointsCountAnimation = IntTween(begin: 0, end: newPoints).animate(
        CurvedAnimation(
          parent: _pointsController,
          curve: const Interval(0.2, 1.0, curve: Curves.easeOutExpo),
        ),
      );
      
      // Reset controller to allow forward() again if it was completed
      if (_pointsController.isCompleted) {
        _pointsController.reset();
      }
      
      _startPointsAnimation();
    }
  }

  void _startCelebration() async {
    // 1. Start Confetti
    _confettiControllerLeft.play();
    _confettiControllerRight.play();

    // 2. Animate Text in after a slight delay
    await Future.delayed(const Duration(milliseconds: 300));
    if (mounted) _textController.forward();

    // 3. Animate Points after text lands
    _startPointsAnimation();

    // 4. Wait for the whole sequence to finish
    await Future.delayed(const Duration(seconds: 5));
    
    // 5. Callback to finish
    if (mounted) widget.onFinished();
  }

  void _startPointsAnimation() async {
    if (widget.points != null && widget.points! > 0) {
      // Small delay if coming from main sequence, or immediate if update
      // We check if text is completed to decide if we need a delay 
      // (to sync with "CHALLENGE COMPLETE" appearance)
      if (!_textController.isCompleted) {
         await Future.delayed(const Duration(milliseconds: 500));
      }
      if (mounted) {
        _pointsController.forward();
      }
    }
  }

  @override
  void dispose() {
    _confettiControllerLeft.dispose();
    _confettiControllerRight.dispose();
    _textController.dispose();
    _pointsController.dispose();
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
              blastDirection: pi / 4,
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
              blastDirection: 3 * pi / 4,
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

          // Content Overlay
          Positioned(
            bottom: MediaQuery.of(context).size.height * 0.2,
            left: 0,
            right: 0,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Text Group
                FadeTransition(
                  opacity: _textFadeAnimation,
                  child: ScaleTransition(
                    scale: _textScaleAnimation,
                    child: Column(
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
                      ],
                    ),
                  ),
                ),
                
                // Points Group (Separate Animation)
                // Always render if points > 0, to handle updates
                if (widget.points != null && widget.points! > 0) ...[
                  const SizedBox(height: 24),
                  AnimatedBuilder(
                    animation: _pointsController,
                    builder: (context, child) {
                      return Opacity(
                        opacity: _pointsFadeAnimation.value,
                        child: Transform.scale(
                          scale: _pointsScaleAnimation.value,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 32, vertical: 12),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(
                                color: Colors.amber.withValues(alpha: 0.6),
                                width: 2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.amber.withValues(alpha: 0.3),
                                  blurRadius: 20,
                                  spreadRadius: 2,
                                )
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.star, color: Colors.amber, size: 36),
                                const SizedBox(width: 8),
                                Text(
                                  "+${_pointsCountAnimation.value} PTS",
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 36,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
