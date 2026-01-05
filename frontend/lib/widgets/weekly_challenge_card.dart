import 'dart:math';
import 'package:flutter/material.dart';
import 'package:frontend/styles/colors.dart';
import 'package:frontend/models/challenge_item.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../generated/l10n.dart';

class WeeklyChallengeCard extends StatefulWidget {
  final List<ChallengeItem> data;
  final int initialIndex;
  final ValueChanged<int> onClickDone;
  final ValueChanged<int> onIndexChanged;

  const WeeklyChallengeCard(
    this.data,
    this.initialIndex,
    this.onClickDone,
    this.onIndexChanged, {
    super.key,
  });

  @override
  State<WeeklyChallengeCard> createState() => _WeeklyChallengeCardState();
}

class _WeeklyChallengeCardState extends State<WeeklyChallengeCard>
    with TickerProviderStateMixin {
  late int currentIndex;
  late final PageController _pageController;

  // Animation controllers
  late AnimationController _celebrationController;
  late AnimationController _scaleController;
  late AnimationController _glowController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _glowAnimation;

  // Track previous completion states
  late List<bool> _previousCompletedStates;
  bool _showCelebration = false;

  @override
  void initState() {
    super.initState();
    currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);

    // Store initial completion states
    _previousCompletedStates =
        widget.data.map((item) => item.isCompleted).toList();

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
  void didUpdateWidget(covariant WeeklyChallengeCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Check if any challenge became newly completed
    bool shouldCelebrate = false;
    for (int i = 0; i < widget.data.length; i++) {
      if (i < _previousCompletedStates.length) {
        if (widget.data[i].isCompleted && !_previousCompletedStates[i]) {
          shouldCelebrate = true;
          break;
        }
      }
    }

    if (shouldCelebrate) {
      _triggerCelebration();
    }

    // Update previous states
    _previousCompletedStates =
        widget.data.map((item) => item.isCompleted).toList();
  }

  void _triggerCelebration() {
    setState(() {
      _showCelebration = true;
    });
    _celebrationController.forward(from: 0.0);
    _scaleController.forward(from: 0.0);
    _glowController.forward(from: 0.0);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _celebrationController.dispose();
    _scaleController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    int completedCount = widget.data.where((c) => c.isCompleted).length;
    int remainingCount = widget.data.length - completedCount;
    double progress = widget.data.isEmpty
        ? 0
        : completedCount / widget.data.length;
    bool allCompleted = remainingCount == 0;

    return AnimatedBuilder(
      animation: Listenable.merge(
          [_scaleAnimation, _glowAnimation, _celebrationController]),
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
                    colors: [Color(0xFFFFFBF5), Color(0xFFFFF8F0)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: _glowController.isAnimating
                        ? Color.lerp(
                            const Color(0xFFFF9800).withValues(alpha: 0.2),
                            appColors.green,
                            _glowAnimation.value,
                          )!
                        : allCompleted
                            ? appColors.green.withValues(alpha: 0.3)
                            : const Color(0xFFFF9800).withValues(alpha: 0.2),
                    width: _glowController.isAnimating ? 2.5 : 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: _glowController.isAnimating
                          ? appColors.green
                              .withValues(alpha: 0.3 * _glowAnimation.value)
                          : allCompleted
                              ? appColors.green.withValues(alpha: 0.15)
                              : const Color(0xFFFF9800).withValues(alpha: 0.1),
                      blurRadius: _glowController.isAnimating ? 30 : 20,
                      spreadRadius:
                          _glowController.isAnimating ? 5 * _glowAnimation.value : 0,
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
                  children: [
                    // Header with Progress
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: allCompleted
                                  ? appColors.green.withValues(alpha: 0.1)
                                  : const Color(0xFFFFF4E5),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              allCompleted
                                  ? Icons.celebration_rounded
                                  : Icons.emoji_events_rounded,
                              color: allCompleted
                                  ? appColors.green
                                  : const Color(0xFFFF9800),
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  S.of(context).weeklyGoals,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1A1A2E),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  remainingCount == 0
                                      ? S.of(context).allGoalsCompleted
                                      : S.of(context).weeklyGoalProgress(remainingCount),
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: remainingCount == 0
                                        ? appColors.green
                                        : const Color(0xFFFF9800),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 500),
                                    child: LinearProgressIndicator(
                                      value: progress,
                                      backgroundColor: Colors.grey[100],
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        allCompleted
                                            ? appColors.green
                                            : const Color(0xFFFF9800),
                                      ),
                                      minHeight: 6,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Text(
                            '$completedCount/${widget.data.length}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: allCompleted
                                  ? appColors.green
                                  : const Color(0xFF6B7280),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Challenge Carousel
                    SizedBox(
                      height: 160,
                      child: PageView.builder(
                        controller: _pageController,
                        itemCount: widget.data.length,
                        onPageChanged: (index) {
                          setState(() => currentIndex = index);
                          widget.onIndexChanged(index);
                        },
                        itemBuilder: (context, index) {
                          final item = widget.data[index];
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  item.title,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1A1A2E),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                // Description/subtitle for weekly challenge
                                if (item.description.isNotEmpty)
                                  Padding(
                                    padding:
                                        const EdgeInsets.symmetric(horizontal: 8),
                                    child: Text(
                                      item.description,
                                      textAlign: TextAlign.center,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey[600],
                                        height: 1.4,
                                      ),
                                    ),
                                  ),
                                if (item.isCompleted)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.check_circle,
                                          size: 16,
                                          color: appColors.green,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          S.of(context).completed,
                                          style: TextStyle(
                                            color: appColors.green,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),

                    // Footer
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          SmoothPageIndicator(
                            controller: _pageController,
                            count: widget.data.length,
                            effect: ExpandingDotsEffect(
                              activeDotColor: allCompleted
                                  ? appColors.green
                                  : const Color(0xFFFF9800),
                              dotColor: Colors.grey[300]!,
                              dotHeight: 8,
                              dotWidth: 8,
                              spacing: 4,
                            ),
                          ),
                          const SizedBox(height: 20),
                          if (!widget.data[currentIndex].isCompleted)
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () => widget.onClickDone(currentIndex),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF1A1A2E),
                                  foregroundColor: Colors.white,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 16),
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
                            )
                          else
                            const SizedBox(height: 48),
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
