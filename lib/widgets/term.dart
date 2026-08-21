import 'dart:async';

import 'package:flutter/material.dart';

import '../theme.dart';

/// A block cursor that blinks like a real terminal.
class BlinkingCursor extends StatefulWidget {
  final double width;
  final double height;
  final Color color;

  const BlinkingCursor({
    super.key,
    this.width = 9,
    this.height = 17,
    this.color = T.accent,
  });

  @override
  State<BlinkingCursor> createState() => _BlinkingCursorState();
}

class _BlinkingCursorState extends State<BlinkingCursor> {
  bool _on = true;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 530), (_) {
      if (mounted) setState(() => _on = !_on);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.width,
      height: widget.height,
      color: _on ? widget.color : Colors.transparent,
    );
  }
}

/// Subtle CRT scanline texture laid over the whole app. Non-interactive.
class Scanlines extends StatelessWidget {
  final Widget child;

  const Scanlines({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        IgnorePointer(
          child: CustomPaint(size: Size.infinite, painter: _ScanPainter()),
        ),
      ],
    );
  }
}

class _ScanPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.022)
      ..strokeWidth = 1;
    for (double y = 0; y < size.height; y += 3) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
