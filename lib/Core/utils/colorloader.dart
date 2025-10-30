import 'package:flutter/material.dart';

class ColorChangingLoader extends StatefulWidget {
  const ColorChangingLoader({Key? key}) : super(key: key);

  @override
  _ColorChangingLoaderState createState() => _ColorChangingLoaderState();
}

class _ColorChangingLoaderState extends State<ColorChangingLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Color?> _colorAnimation;

  @override
  void initState() {
    super.initState();

    // This controls the rotation + color timing
    _controller =
    AnimationController(vsync: this, duration: const Duration(seconds: 3))
      ..repeat();

    // Define the color sequence: orange -> white -> blue -> back to orange
    _colorAnimation = _controller.drive(
      TweenSequence<Color?>(
        [
          TweenSequenceItem(
            tween: ColorTween(begin: Colors.orange, end: Colors.white),
            weight: 1,
          ),
          TweenSequenceItem(
            tween: ColorTween(begin: Colors.white, end: Colors.blue),
            weight: 1,
          ),
          TweenSequenceItem(
            tween: ColorTween(begin: Colors.blue, end: Colors.orange),
            weight: 1,
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _colorAnimation,
      builder: (context, child) {
        return CircularProgressIndicator(
          color: _colorAnimation.value,
          strokeWidth: 4,
        );
      },
    );
  }
}
