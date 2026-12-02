import 'package:app/core/app_color.dart';
import 'package:flutter/material.dart';

class ElensapAmbientBackground extends StatelessWidget {
  final Widget child;
  final bool showTopGrid;

  const ElensapAmbientBackground({
    super.key,
    required this.child,
    this.showTopGrid = true,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Base Gradient Layer (selalu penuh satu layar)
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFF1B2026),
                    AppColor.background,
                    const Color(0xFF18181B),
                  ],
                  stops: const [0.0, 0.52, 1.0],
                ),
              ),
            ),
          ),

          // 2. Subtle Tech Grid di bagian atas
          if (showTopGrid)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 290,
              child: IgnorePointer(
                child: ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white,
                      Colors.transparent,
                    ],
                  ).createShader(bounds),
                  blendMode: BlendMode.dstIn,
                  child: CustomPaint(
                    painter: _SubtleGridPainter(),
                  ),
                ),
              ),
            ),

          // 3. Ambient Cyan Glow Orb (Kanan Atas)
          Positioned(
            top: -90,
            right: -70,
            child: IgnorePointer(
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColor.primary.withValues(alpha: 0.13),
                      AppColor.primary.withValues(alpha: 0.03),
                      Colors.transparent,
                    ],
                    stops: const [0.0, 0.55, 1.0],
                  ),
                ),
              ),
            ),
          ),

          // 4. Ambient Secondary Glow Orb (Kiri Bawah)
          Positioned(
            bottom: -110,
            left: -80,
            child: IgnorePointer(
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFF0284C7).withValues(alpha: 0.11),
                      Colors.transparent,
                    ],
                    stops: const [0.0, 1.0],
                  ),
                ),
              ),
            ),
          ),

          // 5. Konten Layar
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}

class _SubtleGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const double spacing = 28.0;
    final linePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.03)
      ..strokeWidth = 1.0;

    final dotPaint = Paint()
      ..color = AppColor.primary.withValues(alpha: 0.09)
      ..style = PaintingStyle.fill;

    for (double x = 0; x <= size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), linePaint);
    }

    for (double y = 0; y <= size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    }

    for (double x = 0; x <= size.width; x += spacing) {
      for (double y = 0; y <= size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), 1.1, dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}