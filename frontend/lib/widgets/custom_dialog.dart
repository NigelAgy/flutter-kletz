import 'package:flutter/material.dart';

class CustomDialog extends StatelessWidget {
  final Widget child;
  final double? width;
  final double? height;

  const CustomDialog({
    Key? key,
    required this.child,
    this.width,
    this.height,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24.0),
      ),
      backgroundColor: Colors.white,
      elevation: 0,
      child: Container(
        width: width,
        height: height,
        padding: const EdgeInsets.all(24.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24.0),
        ),
        child: child,
      ),
    );
  }
}

