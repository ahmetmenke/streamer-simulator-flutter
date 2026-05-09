import 'package:flutter/material.dart';

class AnimatedCharacter extends StatefulWidget {
  final double heightFactor;

  const AnimatedCharacter({super.key, this.heightFactor = 0.82});

  @override
  State<AnimatedCharacter> createState() => _AnimatedCharacterState();
}

class _AnimatedCharacterState extends State<AnimatedCharacter>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2), // Nefes alma hızı
    )..repeat(reverse: true);

    _animation = Tween<double>(
      begin: 1.0,
      end: 1.03,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Transform.scale(
          scaleY: _animation.value, // Y ekseninde esneme (Nefes alma hissi)
          scaleX:
              1.0 + (1.0 - _animation.value) / 2, // X ekseninde hafif daralma
          alignment: Alignment.bottomCenter,
          child: child,
        );
      },
      child: Image.asset(
        "assets/streamer.png",
        height:
            MediaQuery.of(context).size.height *
            widget.heightFactor, // Ekran daraldığında karakter de küçülür.
      ),
    );
  }
}
