import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:frontend/styles/colors.dart';
import '../generated/l10n.dart';

class DailyChallengeCard extends StatefulWidget {
  final String title;
  final String description;
  final DateTime deadline; // end of the day
  final bool isCompleted;
  final VoidCallback onClickDone;

  const DailyChallengeCard(
    this.title,
    this.description,
    this.deadline,
    this.isCompleted,
    this.onClickDone, {
    super.key,
  });

  @override
  State<DailyChallengeCard> createState() => _DailyChallengeCardState();
}

class _DailyChallengeCardState extends State<DailyChallengeCard>
    with TickerProviderStateMixin {
  late Duration remaining;
  late DateTime deadline;
  Timer? timer;

  // Animation controllers
  late AnimationController _celebrationController;
  late AnimationController _scaleController;
  late AnimationController _glowController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _glowAnimation;

  // Track previous completion state
  bool _previousCompleted = false;
  bool _showCelebration = false;

  @override
  void initState() {
    super.initState();
    deadline = widget.deadline;
    _updateRemaining();
    _startTimer();
    _previousCompleted = widget.isCompleted;

    // Initialize celebration animation (for confetti particles)
    _celebrationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    // Initialize scale animation (bounce effect)
    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.08), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 1.08, end: 0.95), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 0.95, end: 1.02), weight: 25),
      TweenSequenceItem(tween: Tween(begin: 1.02, end: 1.0), weight: 25),
    ]).animate(CurvedAnimation(
      parent: _scaleController,
      curve: Curves.easeOut,
    ));

    // Initialize glow animation
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _glowAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );

    // Listen for animation completion
    _celebrationController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() {
          _showCelebration = false;
        });
      }
    });
  }

  @override
  void didUpdateWidget(covariant DailyChallengeCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Trigger celebration when challenge becomes completed
    if (widget.isCompleted && !_previousCompleted) {
      _triggerCelebration();
    }
    _previousCompleted = widget.isCompleted;
  }

  void _triggerCelebration() {
    setState(() {
      _showCelebration = true;
    });
    _celebrationController.forward(from: 0.0);
    _scaleController.forward(from: 0.0);
    _glowController.forward(from: 0.0);
  }

  void _updateRemaining() {
    final now = DateTime.now();
    remaining = deadline.difference(now);

    if (remaining.isNegative) {
      remaining = Duration.zero;
    }
  }

  void _startTimer() {
    timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;

      if (widget.isCompleted) {
        timer.cancel();
        return;
      }

      setState(() {
        _updateRemaining();
      });

      if (remaining.inSeconds <= 0) {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    _celebrationController.dispose();
    _scaleController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    return "${twoDigits(d.inHours)}h ${twoDigits(d.inMinutes.remainder(60))}m";
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_scaleAnimation, _glowAnimation, _celebrationController]),
      builder: (context, child) {
        return Stack(
          clipBehavior: Clip.none,
          children: [
            // Main card with scale and glow
            Transform.scale(
              scale: _scaleController.isAnimating ? _scaleAnimation.value : 1.0,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFFBF8), Color(0xFFF8F4FF)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: _glowController.isAnimating
                        ? Color.lerp(
                            const Color(0xFF1976D2).withValues(alpha: 0.15),
                            appColors.green,
                            _glowAnimation.value,
                          )!
                        : widget.isCompleted
                            ? appColors.green.withValues(alpha: 0.3)
                            : const Color(0xFF1976D2).withValues(alpha: 0.15),
                    width: _glowController.isAnimating ? 2.5 : 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: _glowController.isAnimating
                          ? appColors.green.withValues(alpha: 0.3 * _glowAnimation.value)
                          : widget.isCompleted
                              ? appColors.green.withValues(alpha: 0.15)
                              : const Color(0xFF1976D2).withValues(alpha: 0.08),
                      blurRadius: _glowController.isAnimating ? 30 : 20,
                      spreadRadius: _glowController.isAnimating ? 5 * _glowAnimation.value : 0,
                      offset: const Offset(0, 8),
                    ),
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: widget.isCompleted
                                  ? appColors.green.withValues(alpha: 0.1)
                                  : const Color(0xFFE8F0FE),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              widget.isCompleted
                                  ? Icons.celebration_rounded
                                  : Icons.wb_sunny_rounded,
                              color: widget.isCompleted
                                  ? appColors.green
                                  : const Color(0xFF1976D2),
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  S.of(context).dailyChallengeTitle,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1A1A2E),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  widget.isCompleted
                                      ? S.of(context).greatJob
                                      : S.of(context).expiresIn(_formatDuration(remaining)),
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: widget.isCompleted
                                        ? appColors.green
                                        : remaining.inHours < 3
                                            ? Colors.red[400]
                                            : Colors.grey[500],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Divider
                    const Divider(height: 1, thickness: 1, color: Color(0xFFF5F5F5)),

                    // Content
                    Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.title,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A1A2E),
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            widget.description,
                            style: TextStyle(
                              fontSize: 15,
                              color: Colors.grey[600],
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Action
                          if (widget.isCompleted)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              decoration: BoxDecoration(
                                color: appColors.green.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.check_circle_rounded,
                                    color: appColors.green,
                                    size: 20,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    S.of(context).challengeCompleted,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: appColors.green,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: widget.onClickDone,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF1A1A2E),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                child: Text(
                                  S.of(context).markAsDone,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Confetti overlay
            if (_showCelebration)
              Positioned.fill(
                child: IgnorePointer(
                  child: _buildConfetti(),
                ),
              ),
          ],
        );
      },
    );
  }

  // Build confetti particles
  Widget _buildConfetti() {
    final random = Random(_celebrationController.hashCode);
    return AnimatedBuilder(
      animation: _celebrationController,
      builder: (context, child) {
        return CustomPaint(
          painter: _ConfettiPainter(
            progress: _celebrationController.value,
            random: random,
          ),
        );
      },
    );
  }
}

// Custom painter for confetti particles
class _ConfettiPainter extends CustomPainter {
  final double progress;
  final Random random;
  final List<_Particle> _particles;

  _ConfettiPainter({required this.progress, required this.random})
      : _particles = List.generate(25, (index) => _Particle(random));

  @override
  void paint(Canvas canvas, Size size) {
    for (var particle in _particles) {
      final paint = Paint()
        ..color = particle.color.withValues(alpha: (1 - progress) * 0.9)
        ..style = PaintingStyle.fill;

      final x = size.width * particle.startX +
          particle.velocityX * progress * 100;
      final y = size.height * 0.3 +
          progress * size.height * particle.speed +
          sin(progress * 6 + particle.phase) * 20;

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(progress * particle.rotationSpeed * 3.14);

      if (particle.isCircle) {
        canvas.drawCircle(Offset.zero, particle.size, paint);
      } else {
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset.zero,
            width: particle.size * 1.5,
            height: particle.size,
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

// Particle data class
class _Particle {
  final double startX;
  final double speed;
  final double velocityX;
  final double size;
  final double phase;
  final double rotationSpeed;
  final Color color;
  final bool isCircle;

  _Particle(Random random)
      : startX = random.nextDouble(),
        speed = 0.5 + random.nextDouble() * 0.8,
        velocityX = (random.nextDouble() - 0.5) * 2,
        size = 4 + random.nextDouble() * 6,
        phase = random.nextDouble() * 3.14 * 2,
        rotationSpeed = (random.nextDouble() - 0.5) * 4,
        color = [
          const Color(0xFF4CAF50), // Green
          const Color(0xFF2196F3), // Blue
          const Color(0xFFFF9800), // Orange
          const Color(0xFFE91E63), // Pink
          const Color(0xFF9C27B0), // Purple
          const Color(0xFFFFEB3B), // Yellow
        ][random.nextInt(6)],
        isCircle = random.nextBool();
}
