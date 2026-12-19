import 'dart:math';

import 'package:hoshikotoba/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

class AppScreen extends StatelessWidget {
  const AppScreen({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.backgroundTop, AppColors.backgroundBottom],
            ),
          ),
        ),
        const Positioned.fill(child: CustomPaint(painter: _StarPainter())),
        SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16, 24, 16, 24),
            child: child,
          ),
        ),
      ],
    );
  }
}

class _Star {
  const _Star(this.x, this.y, this.radius, this.opacity, this.color, this.tier);

  final double x;
  final double y;
  final double radius;
  final double opacity;
  final Color color;
  final int tier;
}

class _StarPainter extends CustomPainter {
  const _StarPainter();

  static final List<_Star> _stars = _generateStars();

  static List<_Star> _generateStars() {
    final random = Random(42);
    final stars = <_Star>[];

    for (var i = 0; i < 90; i++) {
      final x = random.nextDouble();
      final y = pow(random.nextDouble(), 1.6).toDouble();
      final roll = random.nextDouble();
      final tier = roll < 0.7 ? 0 : 1;
      final radius = tier == 0
          ? 0.6 + random.nextDouble() * 0.7
          : 1.3 + random.nextDouble() * 0.8;
      final opacity = tier == 0
          ? 0.18 + random.nextDouble() * 0.35
          : 0.42 + random.nextDouble() * 0.32;
      final colorRoll = random.nextDouble();
      final color = colorRoll < 0.7
          ? AppColors.textPrimary
          : colorRoll < 0.92
          ? AppColors.starLavender
          : AppColors.targetPink;
      stars.add(_Star(x, y, radius, opacity, color, tier));
    }

    return stars;
  }

  static const List<Offset> _heroes = [
    Offset(0.16, 0.10),
    Offset(0.82, 0.07),
    Offset(0.62, 0.24),
    Offset(0.28, 0.34),
  ];

  static const List<Offset> _constellation = [
    Offset(0.68, 0.06),
    Offset(0.76, 0.11),
    Offset(0.84, 0.09),
    Offset(0.90, 0.16),
    Offset(0.95, 0.13),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    _paintAurora(canvas, size);
    _paintConstellation(canvas, size);

    for (final star in _stars) {
      final center = Offset(star.x * size.width, star.y * size.height);
      if (star.tier == 1) {
        final haloPaint = Paint()
          ..color = star.color.withValues(alpha: star.opacity * 0.12)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
        canvas.drawCircle(center, star.radius * 4, haloPaint);
      }
      final paint = Paint()..color = star.color.withValues(alpha: star.opacity);
      canvas.drawCircle(center, star.radius, paint);
    }

    for (final hero in _heroes) {
      _paintSparkle(
        canvas,
        Offset(hero.dx * size.width, hero.dy * size.height),
      );
    }
  }

  void _paintAurora(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(
      0,
      size.height * 0.72,
      size.width,
      size.height * 0.28,
    );
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: [
          AppColors.accent.withValues(alpha: 0.16),
          AppColors.accent.withValues(alpha: 0),
        ],
      ).createShader(rect)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 24);
    canvas.drawRect(rect, paint);
  }

  void _paintConstellation(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = AppColors.starLavender.withValues(alpha: 0.15)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    final path = Path();
    for (var i = 0; i < _constellation.length; i++) {
      final point = Offset(
        _constellation[i].dx * size.width,
        _constellation[i].dy * size.height,
      );
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    canvas.drawPath(path, linePaint);

    final dotPaint = Paint()
      ..color = AppColors.textPrimary.withValues(alpha: 0.68);
    for (final point in _constellation) {
      canvas.drawCircle(
        Offset(point.dx * size.width, point.dy * size.height),
        1.6,
        dotPaint,
      );
    }
  }

  void _paintSparkle(Canvas canvas, Offset center) {
    final haloPaint = Paint()
      ..color = AppColors.starLavender.withValues(alpha: 0.13)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawCircle(center, 10, haloPaint);

    final linePaint = Paint()
      ..color = AppColors.textPrimary.withValues(alpha: 0.58)
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(center.dx, center.dy - 9),
      Offset(center.dx, center.dy + 9),
      linePaint,
    );
    canvas.drawLine(
      Offset(center.dx - 9, center.dy),
      Offset(center.dx + 9, center.dy),
      linePaint,
    );

    final corePaint = Paint()
      ..color = AppColors.textPrimary.withValues(alpha: 0.82);
    canvas.drawCircle(center, 1.8, corePaint);
  }

  @override
  bool shouldRepaint(covariant _StarPainter oldDelegate) => false;
}
