import 'dart:ui';

import 'package:flutter/material.dart';

class LiquidGlassBackground extends StatelessWidget {
  final Widget child;
  final bool dark;

  const LiquidGlassBackground({super.key, required this.child, this.dark = false});

  @override
  Widget build(BuildContext context) {
    final baseColors = dark
        ? const [Color(0xFF0B0E14), Color(0xFF101827), Color(0xFF21172F)]
        : const [Color(0xFFF4F8FF), Color(0xFFF8F5FF), Color(0xFFFFFFFF)];

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: baseColors,
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Directional sweep light — top-right to center, like a window light shaft
          IgnorePointer(
            child: CustomPaint(
              painter: _SweepLightPainter(dark: dark),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _SweepLightPainter extends CustomPainter {
  final bool dark;
  const _SweepLightPainter({required this.dark});

  @override
  void paint(Canvas canvas, Size size) {
    if (dark) {
      _paintDarkBlobs(canvas, size);
    } else {
      _paintLightSweep(canvas, size);
    }
  }

  void _paintLightSweep(Canvas canvas, Size size) {
    // Primary sweep: cool blue-white shaft from top-right
    final sweepPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.7, -0.6),
        radius: 1.1,
        colors: [
          const Color(0xFFD6E8FF).withValues(alpha: 0.72),
          const Color(0xFFE8DEFF).withValues(alpha: 0.38),
          const Color(0xFFFFFFFF).withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), sweepPaint);

    // Secondary accent: soft lavender from bottom-left
    final accentPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.85, 0.9),
        radius: 0.75,
        colors: [
          const Color(0xFFD8C8FF).withValues(alpha: 0.45),
          const Color(0xFFFFFFFF).withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), accentPaint);
  }

  void _paintDarkBlobs(Canvas canvas, Size size) {
    final p1 = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.7, -0.7),
        radius: 0.8,
        colors: [const Color(0xFF5B5CFF).withValues(alpha: 0.34), const Color(0xFF5B5CFF).withValues(alpha: 0.0)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), p1);

    final p2 = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.8, 0.6),
        radius: 0.7,
        colors: [const Color(0xFF00E5FF).withValues(alpha: 0.25), const Color(0xFF00E5FF).withValues(alpha: 0.0)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), p2);
  }

  @override
  bool shouldRepaint(_SweepLightPainter old) => old.dark != dark;
}

class GlassSurface extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final BorderRadius borderRadius;
  final Color? backgroundColor;
  final double blur;
  final Border? border;
  final List<BoxShadow>? boxShadow;

  const GlassSurface({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.backgroundColor,
    this.blur = 16,
    this.borderRadius = const BorderRadius.all(Radius.circular(24)),
    this.border,
    this.boxShadow,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          margin: margin,
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: borderRadius,
            color: backgroundColor ?? Colors.white.withValues(alpha: 0.06),
            border: border ?? Border.all(color: Colors.white.withValues(alpha: 0.65), width: 1.2),
            boxShadow: boxShadow ?? [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 32,
                offset: const Offset(0, 16),
              ),
              BoxShadow(
                color: Colors.white.withValues(alpha: 0.48),
                blurRadius: 2,
                offset: const Offset(-0.5, -0.5),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final BorderRadius borderRadius;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final double blur;
  final Border? border;
  final List<BoxShadow>? boxShadow;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.onTap,
    this.backgroundColor,
    this.blur = 16,
    this.borderRadius = const BorderRadius.all(Radius.circular(24)),
    this.border,
    this.boxShadow,
  });

  @override
  Widget build(BuildContext context) {
    final content = GlassSurface(
      padding: padding,
      margin: margin,
      backgroundColor: backgroundColor,
      blur: blur,
      borderRadius: borderRadius,
      border: border,
      boxShadow: boxShadow,
      child: child,
    );

    if (onTap == null) return content;

    return Material(
      color: Colors.transparent,
      child: InkWell(onTap: onTap, borderRadius: borderRadius, child: content),
    );
  }
}

class GlassChip extends StatelessWidget {
  final Widget label;
  final Widget? leading;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;

  const GlassChip({
    super.key,
    required this.label,
    this.leading,
    this.onTap,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      onTap: onTap,
      padding: padding,
      borderRadius: BorderRadius.circular(18),
      backgroundColor: backgroundColor ?? Colors.white.withValues(alpha: 0.08),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [if (leading != null) ...[leading!, const SizedBox(width: 8)], label],
      ),
    );
  }
}

class NeonGradientBadge extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final BorderRadius borderRadius;

  const NeonGradientBadge({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    this.borderRadius = const BorderRadius.all(Radius.circular(999)),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        gradient: const LinearGradient(colors: [Color(0xFF00E5FF), Color(0xFF6D5BFF)]),
        boxShadow: [BoxShadow(color: const Color(0xFF00E5FF).withValues(alpha: 0.30), blurRadius: 18, offset: const Offset(0, 6))],
      ),
      child: child,
    );
  }
}

class GlassButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool filled;
  final double height;

  const GlassButton({super.key, required this.label, this.onPressed, this.icon, this.filled = true, this.height = 52});

  @override
  Widget build(BuildContext context) {
    final fg = filled ? Colors.white : Colors.blueGrey.shade900;
    return GlassCard(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(18),
      backgroundColor: filled ? Colors.white.withValues(alpha: 0.06) : Colors.white.withValues(alpha: 0.05),
      border: Border.all(color: Colors.white.withValues(alpha: 0.12), width: 1),
      child: SizedBox(
        height: height,
        child: Center(
          child: filled
              ? NeonGradientBadge(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                  child: _ButtonContent(label: label, icon: icon, color: fg),
                )
              : _ButtonContent(label: label, icon: icon, color: fg),
        ),
      ),
    );
  }
}

class _ButtonContent extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Color color;

  const _ButtonContent({required this.label, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[Icon(icon, size: 18, color: color), const SizedBox(width: 8)],
        Text(label, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: color)),
      ],
    );
  }
}
