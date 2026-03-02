import 'package:flutter/material.dart';

import '../../utils/app_colors.dart';

 

class WaveAnimation extends StatefulWidget {
  /// Tamaño del círculo central
  final double size;
  
  /// Si la animación está activa
  final bool isAnimating;
  
  /// Color principal de las ondas
  final Color color;

  const WaveAnimation({
    super.key,
    this.size = 200,
    this.isAnimating = true,
    this.color = AppColors.primary,
  });

  @override
  State<WaveAnimation> createState() => _WaveAnimationState();
}

class _WaveAnimationState extends State<WaveAnimation>
    with TickerProviderStateMixin {
  
  late List<AnimationController> _controllers;
  late List<Animation<double>> _animations;
  
  final int _waveCount = 3;

  @override
  void initState() {
    super.initState();
    _initAnimations();
  }

  void _initAnimations() {
    _controllers = List.generate(_waveCount, (index) {
      return AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 2000),
      );
    });

    _animations = _controllers.map((controller) {
      return Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: controller, curve: Curves.easeOut),
      );
    }).toList();

    // Iniciar animaciones con delay escalonado
    for (int i = 0; i < _waveCount; i++) {
      Future.delayed(Duration(milliseconds: i * 600), () {
        if (mounted && widget.isAnimating) {
          _controllers[i].repeat();
        }
      });
    }
  }

  @override
  void didUpdateWidget(WaveAnimation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isAnimating != oldWidget.isAnimating) {
      if (widget.isAnimating) {
        for (var controller in _controllers) {
          controller.repeat();
        }
      } else {
        for (var controller in _controllers) {
          controller.stop();
        }
      }
    }
  }

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size * 2,
      height: widget.size * 2,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Ondas expansivas
          ...List.generate(_waveCount, (index) {
            return AnimatedBuilder(
              animation: _animations[index],
              builder: (context, child) {
                final value = _animations[index].value;
                return Container(
                  width: widget.size + (widget.size * value),
                  height: widget.size + (widget.size * value),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: widget.color.withOpacity(0.3 * (1 - value)),
                      width: 2,
                    ),
                  ),
                );
              },
            );
          }),
          
          // Círculo central con ícono
          Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  widget.color,
                  widget.color.withOpacity(0.8),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: widget.color.withOpacity(0.4),
                  blurRadius: 30,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Icon(
              Icons.mic,
              size: widget.size * 0.4,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

/// Helper para AnimatedBuilder
class AnimatedBuilder extends AnimatedWidget {
  final Widget Function(BuildContext context, Widget? child) builder;
  final Widget? child;

  const AnimatedBuilder({
    super.key,
    required Animation<double> animation,
    required this.builder,
    this.child,
  }) : super(listenable: animation);

  @override
  Widget build(BuildContext context) {
    return builder(context, child);
  }
}
