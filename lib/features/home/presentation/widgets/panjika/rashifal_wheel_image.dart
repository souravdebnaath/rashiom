import 'package:flutter/material.dart';

/// Rotating rashifal zodiac wheel — image spins clockwise; overlay stays still.
class RashifalWheelImage extends StatefulWidget {
  final double scale;
  final Duration duration;

  const RashifalWheelImage({
    super.key,
    this.scale = 1.38,
    this.duration = const Duration(seconds: 18),
  });

  @override
  State<RashifalWheelImage> createState() => _RashifalWheelImageState();
}

class _RashifalWheelImageState extends State<RashifalWheelImage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RotationTransition(
      turns: _controller,
      child: Transform.scale(
        scale: widget.scale,
        child: Image.asset(
          'assets/rashifalhome.png',
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => Image.asset(
            'assets/today.png',
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}
