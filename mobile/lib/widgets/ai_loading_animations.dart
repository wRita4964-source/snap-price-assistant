import 'package:flutter/material.dart';

class LaserScanOverlay extends StatefulWidget {
  final Widget child;
  final bool isScanning;

  const LaserScanOverlay({
    super.key,
    required this.child,
    this.isScanning = true,
  });

  @override
  State<LaserScanOverlay> createState() => _LaserScanOverlayState();
}

class _LaserScanOverlayState extends State<LaserScanOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    _animation = Tween<double>(begin: -0.3, end: 1.3).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    if (widget.isScanning) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(LaserScanOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isScanning != oldWidget.isScanning) {
      if (widget.isScanning) {
        _controller.repeat();
      } else {
        _controller.stop();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (widget.isScanning)
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: AnimatedBuilder(
                animation: _animation,
                builder: (context, child) {
                  return CustomPaint(
                    painter: _LaserScanPainter(
                      progress: _animation.value,
                      scanColor: const Color(0xFF00E5FF),
                    ),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }
}

class _LaserScanPainter extends CustomPainter {
  final double progress;
  final Color scanColor;

  _LaserScanPainter({required this.progress, required this.scanColor});

  @override
  void paint(Canvas canvas, Size size) {
    final scanY = size.height * progress;
    final rect = Rect.fromLTWH(0, scanY - 40, size.width, 80);

    final gradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        scanColor.withValues(alpha: 0.0),
        scanColor.withValues(alpha: 0.35),
        scanColor.withValues(alpha: 0.60),
        scanColor.withValues(alpha: 0.35),
        scanColor.withValues(alpha: 0.0),
      ],
      stops: const [0.0, 0.3, 0.5, 0.7, 1.0],
    );

    final paint = Paint()..shader = gradient.createShader(rect);
    canvas.drawRect(rect, paint);

    final linePaint = Paint()
      ..color = scanColor.withValues(alpha: 0.8)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(0, scanY),
      Offset(size.width, scanY),
      linePaint,
    );
  }

  @override
  bool shouldRepaint(_LaserScanPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

// Breathing grey-white skeleton ? no color tint, pure luminance pulse
class ShimmerSkeleton extends StatefulWidget {
  final double width;
  final double height;
  final BorderRadius borderRadius;

  const ShimmerSkeleton({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = const BorderRadius.all(Radius.circular(4)),
  });

  @override
  State<ShimmerSkeleton> createState() => _ShimmerSkeletonState();
}

class _ShimmerSkeletonState extends State<ShimmerSkeleton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Color?> _colorAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1100),
      vsync: this,
    )..repeat(reverse: true);

    _colorAnimation = ColorTween(
      begin: const Color(0xFFDFDFDF),
      end: const Color(0xFFF6F6F6),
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
      animation: _colorAnimation,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: widget.borderRadius,
            color: _colorAnimation.value,
          ),
        );
      },
    );
  }
}

class LiquidBubbleLoader extends StatefulWidget {
  final double size;
  final Color primaryColor;
  final Color secondaryColor;

  const LiquidBubbleLoader({
    super.key,
    this.size = 80,
    this.primaryColor = const Color(0xFF00E5FF),
    this.secondaryColor = const Color(0xFF6D5BFF),
  });

  @override
  State<LiquidBubbleLoader> createState() => _LiquidBubbleLoaderState();
}

class _LiquidBubbleLoaderState extends State<LiquidBubbleLoader>
    with TickerProviderStateMixin {
  late List<AnimationController> _controllers;
  late List<Animation<double>> _animations;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(
      5,
      (index) => AnimationController(
        duration: Duration(milliseconds: 1200 + index * 100),
        vsync: this,
      ),
    );

    _animations = _controllers.map((controller) {
      return Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: controller, curve: Curves.easeInOut),
      );
    }).toList();

    for (var i = 0; i < _controllers.length; i++) {
      Future.delayed(Duration(milliseconds: i * 150), () {
        if (mounted) _controllers[i].repeat(reverse: true);
      });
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
      width: widget.size,
      height: widget.size,
      child: Stack(
        alignment: Alignment.center,
        children: List.generate(5, (index) {
          return AnimatedBuilder(
            animation: _animations[index],
            builder: (context, child) {
              final offset = _animations[index].value;
              final positions = [
                Offset(0, -12 * offset),
                Offset(-8 * offset, -8 * offset),
                Offset(8 * offset, -8 * offset),
                Offset(-10 * offset, 5 * offset),
                Offset(10 * offset, 5 * offset),
              ];
              final sizes = [24.0, 18.0, 18.0, 14.0, 14.0];
              final opacities = [0.9, 0.75, 0.75, 0.6, 0.6];

              return Transform.translate(
                offset: positions[index],
                child: Container(
                  width: sizes[index],
                  height: sizes[index],
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        Color.lerp(
                          widget.primaryColor,
                          widget.secondaryColor,
                          index / 5,
                        )!.withValues(alpha: opacities[index]),
                        Color.lerp(
                          widget.primaryColor,
                          widget.secondaryColor,
                          index / 5,
                        )!.withValues(alpha: opacities[index] * 0.3),
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: widget.primaryColor.withValues(alpha: 0.3),
                        blurRadius: 12,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        }),
      ),
    );
  }
}

class AIRecognitionLoadingIndicator extends StatelessWidget {
  final String text;

  const AIRecognitionLoadingIndicator({
    super.key,
    this.text = 'AI???...',
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const LiquidBubbleLoader(size: 70),
        const SizedBox(height: 16),
        Text(
          text,
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        SizedBox(
          width: 120,
          child: LinearProgressIndicator(
            backgroundColor: Colors.grey[200],
            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF00E5FF)),
            minHeight: 2,
          ),
        ),
      ],
    );
  }
}
