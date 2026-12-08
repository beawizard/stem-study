import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class StemStyle {
  const StemStyle({
    required this.name,
    required this.wash,
    required this.ink,
    required this.button,
    required this.icon,
  });

  final String name;
  final Color wash;
  final Color ink;
  final Color button;
  final IconData icon;

  static StemStyle of(String? category) {
    switch ((category ?? '').toLowerCase()) {
      case 'science':
        return const StemStyle(
          name: 'Science',
          wash: Color(0xFFE7F8EE),
          ink: Color(0xFF15803D),
          button: Color(0xFF16A34A),
          icon: Icons.science_rounded,
        );
      case 'technology':
        return const StemStyle(
          name: 'Technology',
          wash: Color(0xFFE7F3FF),
          ink: Color(0xFF0369A1),
          button: Color(0xFF0284C7),
          icon: Icons.smart_toy_rounded,
        );
      case 'engineering':
        return const StemStyle(
          name: 'Engineering',
          wash: Color(0xFFFFF3E4),
          ink: Color(0xFFC2410C),
          button: Color(0xFFF97316),
          icon: Icons.account_tree_rounded,
        );
      default:
        return const StemStyle(
          name: 'Mathematics',
          wash: Color(0xFFE6F7F5),
          ink: Color(0xFF0F766E),
          button: Color(0xFF0F766E),
          icon: Icons.calculate_rounded,
        );
    }
  }
}

/// Soft elevated surface used across mockup cards.
class MelonSurface extends StatelessWidget {
  const MelonSurface({
    super.key,
    required this.child,
    this.color = Colors.white,
    this.padding = const EdgeInsets.all(16),
    this.radius = 24,
  });

  final Widget child;
  final Color color;
  final EdgeInsets padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: const [
          BoxShadow(
            color: Color(0x140F766E),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

class RocketMark extends StatelessWidget {
  const RocketMark({super.key, this.size = 120});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _RocketPainter()),
    );
  }
}

class _RocketPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final c = Offset(size.width / 2, size.height * 0.48);

    final spark = Paint()..color = const Color(0xFFF59E0B);
    canvas.drawCircle(Offset(s * 0.18, s * 0.22), s * 0.035, spark);
    canvas.drawCircle(Offset(s * 0.82, s * 0.28), s * 0.025, spark);
    canvas.drawCircle(Offset(s * 0.78, s * 0.12), s * 0.018, spark..color = const Color(0xFF5EEAD4));

    final trail = Paint()
      ..color = const Color(0xFF99F6E4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.018
      ..strokeCap = StrokeCap.round;
    final path = Path()
      ..moveTo(s * 0.12, s * 0.78)
      ..quadraticBezierTo(s * 0.22, s * 0.55, s * 0.38, s * 0.62);
    canvas.drawPath(path, trail);

    final flame = Paint()..color = const Color(0xFFF97316);
    final flamePath = Path()
      ..moveTo(c.dx - s * 0.08, c.dy + s * 0.28)
      ..quadraticBezierTo(c.dx, c.dy + s * 0.52, c.dx + s * 0.08, c.dy + s * 0.28)
      ..close();
    canvas.drawPath(flamePath, flame);
    canvas.drawPath(
      flamePath,
      Paint()
        ..color = const Color(0xFFFDE68A)
        ..style = PaintingStyle.fill,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(c.dx, c.dy + s * 0.34), width: s * 0.08, height: s * 0.16),
      Paint()..color = const Color(0xFFFDE68A),
    );

    final fin = Paint()..color = const Color(0xFF0F766E);
    final leftFin = Path()
      ..moveTo(c.dx - s * 0.08, c.dy + s * 0.08)
      ..lineTo(c.dx - s * 0.28, c.dy + s * 0.28)
      ..lineTo(c.dx - s * 0.02, c.dy + s * 0.22)
      ..close();
    final rightFin = Path()
      ..moveTo(c.dx + s * 0.08, c.dy + s * 0.08)
      ..lineTo(c.dx + s * 0.28, c.dy + s * 0.28)
      ..lineTo(c.dx + s * 0.02, c.dy + s * 0.22)
      ..close();
    canvas.drawPath(leftFin, fin);
    canvas.drawPath(rightFin, fin);

    final body = Paint()..color = Colors.white;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: c, width: s * 0.28, height: s * 0.52),
        Radius.circular(s * 0.16),
      ),
      body,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: c, width: s * 0.28, height: s * 0.52),
        Radius.circular(s * 0.16),
      ),
      Paint()
        ..color = const Color(0xFF0F766E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.02,
    );

    canvas.drawCircle(
      Offset(c.dx, c.dy - s * 0.02),
      s * 0.07,
      Paint()..color = const Color(0xFFF59E0B),
    );
    canvas.drawCircle(
      Offset(c.dx, c.dy - s * 0.02),
      s * 0.035,
      Paint()..color = const Color(0xFFFFF7ED),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class SubjectGlyph extends StatelessWidget {
  const SubjectGlyph({
    super.key,
    required this.category,
    this.size = 72,
  });

  final String category;
  final double size;

  @override
  Widget build(BuildContext context) {
    final style = StemStyle.of(category);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      child: Icon(style.icon, size: size * 0.58, color: style.ink),
    );
  }
}

class ProgressRing extends StatelessWidget {
  const ProgressRing({super.key, required this.value, this.size = 64});

  final double value;
  final double size;

  @override
  Widget build(BuildContext context) {
    final pct = (value.clamp(0, 1) * 100).round();
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: value.clamp(0, 1),
            strokeWidth: 7,
            backgroundColor: const Color(0xFFCCFBF1),
            color: MelonColors.brand,
          ),
          Text(
            '$pct%',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: size * 0.22,
              color: MelonColors.brandDark,
            ),
          ),
        ],
      ),
    );
  }
}
