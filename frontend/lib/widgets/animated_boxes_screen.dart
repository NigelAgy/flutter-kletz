import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class AnimatedBoxes extends StatefulWidget {
  const AnimatedBoxes({super.key});

  @override
  State<AnimatedBoxes> createState() => _AnimatedBoxesState();
}

class _AnimatedBoxesState extends State<AnimatedBoxes>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  late Animation<Color?> _colorAnimation;

  final double boxWidth = 100;
  final double boxHeight = 100;

  // Final offsets (the positions you like at the "end")
  final Offset leftEnd = const Offset(-20, -15);
  final Offset rightEnd = const Offset(15, 1);

  // Starting offsets (farther apart)
  final Offset leftStart = const Offset(-80, -60);
  final Offset rightStart = const Offset(80, 60);
  
  final Color yellowStart = const Color(0xFFFFC145).withValues(alpha: 0);
  final Color  yellowEnd = const Color(0xFFFFC145).withValues(alpha: 1);

  @override
  void initState() {
    super.initState();

    _controller =
    AnimationController(vsync: this, duration: const Duration(milliseconds: 1000))
      ..repeat(reverse: true);

    _animation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );


    _colorAnimation = ColorTween(begin: yellowStart, end: yellowEnd)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          double t = _animation.value;

          // Compute positions: start + t * (end - start)
          final leftOffset = leftStart + (leftEnd - leftStart) * t;
          final rightOffset = rightStart + (rightEnd - rightStart) * t;

          // Yellow box in between
          final yellowOffset = Offset(
            (leftOffset.dx + rightOffset.dx) / 2,
            (leftOffset.dy + rightOffset.dy) / 2,
          );

          return Stack(
            alignment: Alignment.center,
            children: [
              // Left box
              Transform.translate(
                offset: leftOffset,
                child: SvgPicture.asset(
                  "assets/images/left_big_chatbox.svg",
                  width: boxWidth,
                  height: boxHeight,
                ),
              ),

              // Right box
              Transform.translate(
                offset: rightOffset,
                child: SvgPicture.asset(
                  "assets/images/right_small_chatbox.svg",
                  width: boxWidth,
                  height: boxHeight,
                ),
              ),

              // Yellow overlap box
              Transform.translate(
                offset: yellowOffset,
                child: Container(
                  width: boxWidth / 1.5,
                  height: boxHeight / 1.7,
                  decoration: BoxDecoration(
                    color: _colorAnimation.value,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(10.0),
                      bottomRight: Radius.circular(10.0),
                    )
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
