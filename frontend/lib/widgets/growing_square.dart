import 'package:flutter/material.dart';

class GrowingSquare extends StatefulWidget {
  const GrowingSquare({super.key});

  @override
  State<GrowingSquare> createState() => _GrowingSquareState();
}

class _GrowingSquareState extends State<GrowingSquare>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _sizeAnimation;
  late Animation<Color?> _colorAnimation;
  bool _isPlayingForward = false;

  @override
  void initState() {

    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: 1),
    );

    _sizeAnimation = Tween<double>(
      begin: 50,
      end: 150,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    _colorAnimation = ColorTween(
      begin: Colors.blue,
      end: Colors.red,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.forward) _isPlayingForward = true;
      if (status == AnimationStatus.reverse) _isPlayingForward = false;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _animate() {
    if (_controller.status == AnimationStatus.completed) {
      _controller.reverse();
      _isPlayingForward = false;
    } else {
      _controller.forward();
      _isPlayingForward = true;
    }
  }

  void _pause() {
    if (_controller.isAnimating) {
      _controller.stop();
    }
  }

  void _play() {
    if (_controller.isAnimating) {
      // Already running, do nothing or pause if you want toggle behavior
      return;
    }

    if (_controller.status == AnimationStatus.completed) {
      // Animation finished, go backward
      _controller.reverse();
      _isPlayingForward = false;
    } else if (_controller.status == AnimationStatus.dismissed) {
      // Animation at start, go forward
      _controller.forward();
      _isPlayingForward = true;
    } else {
      // Animation was paused mid-way, resume in last known direction
      if (_isPlayingForward) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: _animate,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              return Container(
                width: _sizeAnimation.value,
                height: _sizeAnimation.value,
                color: _colorAnimation.value ?? Colors.blue,
              );
            },
          ),
        ),
        SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(onPressed: _pause, icon: Icon(Icons.pause)),
            IconButton(onPressed: _play, icon: Icon(Icons.play_arrow)),
          ],
        ),
      ],
    );
  }
}
