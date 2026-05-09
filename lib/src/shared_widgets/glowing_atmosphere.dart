import 'package:flutter/material.dart';

class GlowingAtmosphere extends StatefulWidget {
  const GlowingAtmosphere({super.key});

  @override
  State<GlowingAtmosphere> createState() => _GlowingAtmosphereState();
}

class _GlowingAtmosphereState extends State<GlowingAtmosphere>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Stack(
          children: [
            // Sol Üst Mor Işık
            Positioned(
              top: -100 + (40 * _controller.value),
              left: -50 + (30 * _controller.value),
              child: _glowCircle(250, Colors.purple.withValues(alpha: 0.15)),
            ),
            // Sağ Alt Mavi Işık
            Positioned(
              bottom: -100 + (50 * _controller.value),
              right: -50 + (40 * _controller.value),
              child: _glowCircle(300, Colors.cyan.withValues(alpha: 0.15)),
            ),
          ],
        );
      },
    );
  }

  Widget _glowCircle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: color, blurRadius: 100, spreadRadius: 30)],
      ),
    );
  }
}
