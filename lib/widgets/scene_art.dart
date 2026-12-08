import 'package:flutter/material.dart';

import '../data/curated.dart';
import '../theme.dart';

/// Scenic card art — koi internet image nahi, sab canvas se banta hai.
class SceneArt extends StatelessWidget {
  final SceneKind kind;
  final String title;
  final String tag;
  final String emoji;
  final double height;
  final BorderRadius borderRadius;
  final bool showTitle;
  final String? photoAsset;

  const SceneArt({
    super.key,
    required this.kind,
    required this.title,
    required this.tag,
    required this.emoji,
    this.height = 150,
    this.borderRadius = const BorderRadius.all(Radius.circular(18)),
    this.showTitle = true,
    this.photoAsset,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (photoAsset != null)
              Positioned.fill(
                child: Image.asset(
                  photoAsset!,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      CustomPaint(painter: _ScenePainter(kind)),
                ),
              )
            else
              CustomPaint(painter: _ScenePainter(kind)),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.42, 1],
                  colors: [Colors.transparent, Color(0x99081711)],
                ),
              ),
            ),
            Positioned(
              top: 10,
              left: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xDD0A3A30),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  tag.toUpperCase(),
                  style: const TextStyle(
                    fontFamily: kBodyFont,
                    fontSize: 8.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.1,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            if (showTitle)
              Positioned(
                left: 12,
                right: 52,
                bottom: 10,
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style:
                      displayStyle(
                        size: height > 140 ? 21 : 17,
                        color: Colors.white,
                        height: 1,
                      ).copyWith(
                        shadows: const [
                          Shadow(color: Color(0x66000000), blurRadius: 10),
                        ],
                      ),
                ),
              ),
            Positioned(
              right: 10,
              bottom: 10,
              child: Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xE6FFFFFF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(emoji, style: const TextStyle(fontSize: 15)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScenePainter extends CustomPainter {
  final SceneKind kind;

  _ScenePainter(this.kind);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;

    Paint skyPaint(List<Color> colors, {bool vertical = true}) {
      return Paint()
        ..shader = LinearGradient(
          begin: vertical ? Alignment.topCenter : Alignment.centerLeft,
          end: vertical ? Alignment.bottomCenter : Alignment.centerRight,
          colors: colors,
        ).createShader(rect);
    }

    void sun(double cx, double cy, double radius, Color color) {
      canvas.drawCircle(
        Offset(cx, cy),
        radius,
        Paint()..color = color.withOpacity(0.85),
      );
    }

    Path hill(List<Offset> points) {
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (final p in points.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
      path
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close();
      return path;
    }

    switch (kind) {
      case SceneKind.mountain:
        canvas.drawRect(
          rect,
          skyPaint(const [Color(0xFFF6C99A), Color(0xFFFCEBD6)]),
        );
        sun(w * 0.8, h * 0.22, w * 0.1, const Color(0xFFF2A65A));

        final far = Path()
          ..moveTo(0, h * 0.7)
          ..lineTo(w * 0.2, h * 0.3)
          ..lineTo(w * 0.34, h * 0.62)
          ..lineTo(w * 0.52, h * 0.28)
          ..lineTo(w * 0.7, h * 0.64)
          ..lineTo(w * 0.84, h * 0.4)
          ..lineTo(w, h * 0.68)
          ..lineTo(w, h)
          ..lineTo(0, h)
          ..close();
        canvas.drawPath(far, Paint()..color = const Color(0xFF37705F));

        final snow = Paint()..color = const Color(0xFFF8F4EA);
        canvas.drawPath(
          Path()
            ..moveTo(w * 0.2, h * 0.3)
            ..lineTo(w * 0.26, h * 0.42)
            ..lineTo(w * 0.23, h * 0.4)
            ..lineTo(w * 0.2, h * 0.45)
            ..lineTo(w * 0.17, h * 0.4)
            ..lineTo(w * 0.14, h * 0.42)
            ..close(),
          snow,
        );
        canvas.drawPath(
          Path()
            ..moveTo(w * 0.52, h * 0.28)
            ..lineTo(w * 0.58, h * 0.4)
            ..lineTo(w * 0.55, h * 0.38)
            ..lineTo(w * 0.52, h * 0.43)
            ..lineTo(w * 0.49, h * 0.38)
            ..lineTo(w * 0.46, h * 0.4)
            ..close(),
          snow,
        );

        canvas.drawPath(
          hill([
            Offset(0, h * 0.72),
            Offset(w * 0.22, h * 0.52),
            Offset(w * 0.42, h * 0.78),
            Offset(w * 0.62, h * 0.55),
            Offset(w * 0.82, h * 0.76),
            Offset(w, h * 0.6),
          ]),
          Paint()..color = const Color(0xFF1B4A3F),
        );
        break;

      case SceneKind.beach:
        canvas.drawRect(
          rect,
          skyPaint(const [Color(0xFFFFD9B0), Color(0xFFFFF1DC)]),
        );
        sun(w * 0.78, h * 0.22, w * 0.11, const Color(0xFFF4A261));

        canvas.drawRect(
          Rect.fromLTWH(0, h * 0.5, w, h * 0.5),
          Paint()..color = const Color(0xFF2A8C8C),
        );
        final wave = Paint()
          ..color = const Color(0x995BB6AE)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round;
        for (var i = 0; i < 4; i++) {
          final y = h * (0.56 + i * 0.07);
          final path = Path()..moveTo(0, y);
          path.quadraticBezierTo(w * 0.25, y - 10, w * 0.5, y);
          path.quadraticBezierTo(w * 0.75, y + 10, w, y);
          canvas.drawPath(path, wave);
        }

        canvas.drawPath(
          hill([
            Offset(0, h * 0.84),
            Offset(w * 0.3, h * 0.8),
            Offset(w * 0.7, h * 0.86),
            Offset(w, h * 0.82),
          ]),
          Paint()..color = const Color(0xFFF2D6A2),
        );

        // Palm tree
        final trunk = Path()
          ..moveTo(w * 0.16, h * 0.88)
          ..quadraticBezierTo(w * 0.21, h * 0.66, w * 0.26, h * 0.52);
        canvas.drawPath(
          trunk,
          Paint()
            ..color = const Color(0xFF4B3026)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 7
            ..strokeCap = StrokeCap.round,
        );
        final leaf = Paint()..color = const Color(0xFF1E5B4A);
        for (final angle in [-0.9, -0.3, 0.3, 0.9, 1.6]) {
          final start = Offset(w * 0.26, h * 0.52);
          final end = Offset(
            start.dx + w * 0.16 * angle.cos(),
            start.dy - h * 0.14 + h * 0.06 * angle.abs(),
          );
          final path = Path()
            ..moveTo(start.dx, start.dy)
            ..quadraticBezierTo(
              (start.dx + end.dx) / 2,
              start.dy - h * 0.09,
              end.dx,
              end.dy + h * 0.02,
            )
            ..quadraticBezierTo(
              (start.dx + end.dx) / 2,
              start.dy - h * 0.02,
              start.dx,
              start.dy,
            );
          canvas.drawPath(path, leaf);
        }
        break;

      case SceneKind.heritage:
        canvas.drawRect(
          rect,
          skyPaint(const [Color(0xFFF8D3A9), Color(0xFFFFF2DF)]),
        );
        sun(w * 0.8, h * 0.2, w * 0.1, const Color(0xFFEFAE6A));
        canvas.drawRect(
          Rect.fromLTWH(0, h * 0.9, w, h * 0.1),
          Paint()..color = const Color(0xFF4F2F22),
        );

        final brick = Paint()..color = const Color(0xFF8A5136);
        final dark = Paint()..color = const Color(0xFF5C3524);

        canvas.drawRect(
          Rect.fromLTWH(w * 0.32, h * 0.55, w * 0.36, h * 0.35),
          brick,
        );
        canvas.drawPath(
          Path()
            ..moveTo(w * 0.36, h * 0.55)
            ..quadraticBezierTo(w * 0.5, h * 0.34, w * 0.64, h * 0.55)
            ..close(),
          brick,
        );
        canvas.drawRect(
          Rect.fromLTWH(w * 0.49, h * 0.37, w * 0.02, h * 0.05),
          dark,
        );
        canvas.drawCircle(Offset(w * 0.5, h * 0.36), w * 0.014, dark);

        for (final x in [0.24, 0.72]) {
          canvas.drawRect(
            Rect.fromLTWH(w * x, h * 0.42, w * 0.04, h * 0.48),
            brick,
          );
          canvas.drawPath(
            Path()
              ..moveTo(w * (x - 0.01), h * 0.42)
              ..quadraticBezierTo(
                w * (x + 0.02),
                h * 0.35,
                w * (x + 0.05),
                h * 0.42,
              )
              ..close(),
            brick,
          );
        }

        final arch = Path()
          ..moveTo(w * 0.44, h * 0.9)
          ..lineTo(w * 0.44, h * 0.74)
          ..quadraticBezierTo(w * 0.5, h * 0.66, w * 0.56, h * 0.74)
          ..lineTo(w * 0.56, h * 0.9)
          ..close();
        canvas.drawPath(arch, dark);
        for (final x in [0.4, 0.57]) {
          canvas.drawRect(
            Rect.fromLTWH(w * x, h * 0.61, w * 0.03, h * 0.08),
            dark,
          );
        }
        break;

      case SceneKind.backwater:
        canvas.drawRect(
          rect,
          skyPaint(const [Color(0xFFDDEBD5), Color(0xFFF8F0D9)]),
        );
        sun(w * 0.76, h * 0.2, w * 0.08, const Color(0xFFF2D9A0));
        canvas.drawPath(
          hill([
            Offset(0, h * 0.62),
            Offset(w * 0.18, h * 0.54),
            Offset(w * 0.4, h * 0.64),
            Offset(w * 0.68, h * 0.56),
            Offset(w, h * 0.64),
          ]),
          Paint()..color = const Color(0xFF3E8170),
        );
        canvas.drawRect(
          Rect.fromLTWH(0, h * 0.68, w, h * 0.32),
          Paint()..color = const Color(0xFF2C6A5B),
        );

        // Houseboat
        canvas.drawPath(
          Path()
            ..moveTo(w * 0.3, h * 0.71)
            ..quadraticBezierTo(w * 0.5, h * 0.79, w * 0.7, h * 0.71)
            ..lineTo(w * 0.64, h * 0.77)
            ..quadraticBezierTo(w * 0.5, h * 0.83, w * 0.36, h * 0.77)
            ..close(),
          Paint()..color = const Color(0xFFEBD9B4),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.37, h * 0.62, w * 0.26, h * 0.11),
            const Radius.circular(3),
          ),
          Paint()..color = const Color(0xFFF7EBD3),
        );
        canvas.drawPath(
          Path()
            ..moveTo(w * 0.35, h * 0.62)
            ..lineTo(w * 0.5, h * 0.55)
            ..lineTo(w * 0.65, h * 0.62)
            ..close(),
          Paint()..color = const Color(0xFFC97B4A),
        );
        for (var i = 0; i < 3; i++) {
          canvas.drawRect(
            Rect.fromLTWH(w * (0.4 + i * 0.05), h * 0.65, w * 0.03, h * 0.03),
            Paint()..color = const Color(0xFF7FA79B),
          );
        }

        // Palms
        final palm = Paint()
          ..color = const Color(0xFF1F4F40)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round;
        for (final x in [0.12, 0.86]) {
          canvas.drawPath(
            Path()
              ..moveTo(w * x, h * 0.92)
              ..quadraticBezierTo(
                w * (x + 0.02),
                h * 0.72,
                w * (x + 0.05),
                h * 0.58,
              ),
            palm,
          );
          for (final a in [-1.0, -0.3, 0.4, 1.1]) {
            canvas.drawPath(
              Path()
                ..moveTo(w * (x + 0.05), h * 0.58)
                ..quadraticBezierTo(
                  w * (x + 0.05 + 0.08 * a),
                  h * 0.5,
                  w * (x + 0.05 + 0.13 * a),
                  h * 0.53,
                ),
              palm,
            );
          }
        }
        break;

      case SceneKind.desert:
        canvas.drawRect(
          rect,
          skyPaint(const [Color(0xFFF6D3A2), Color(0xFFFCEBD1)]),
        );
        sun(w * 0.26, h * 0.22, w * 0.1, const Color(0xFFE9A15C));

        canvas.drawPath(
          Path()
            ..moveTo(0, h * 0.62)
            ..quadraticBezierTo(w * 0.2, h * 0.54, w * 0.42, h * 0.62)
            ..quadraticBezierTo(w * 0.66, h * 0.7, w, h * 0.6)
            ..lineTo(w, h)
            ..lineTo(0, h)
            ..close(),
          Paint()..color = const Color(0xFFE4B274),
        );
        canvas.drawPath(
          Path()
            ..moveTo(0, h * 0.76)
            ..quadraticBezierTo(w * 0.24, h * 0.66, w * 0.5, h * 0.76)
            ..quadraticBezierTo(w * 0.76, h * 0.86, w, h * 0.74)
            ..lineTo(w, h)
            ..lineTo(0, h)
            ..close(),
          Paint()..color = const Color(0xFFCE9254),
        );
        canvas.drawPath(
          hill([
            Offset(0, h * 0.9),
            Offset(w * 0.3, h * 0.84),
            Offset(w * 0.66, h * 0.92),
            Offset(w, h * 0.86),
          ]),
          Paint()..color = const Color(0xFFA9683A),
        );

        // Fort silhouette
        final fort = Paint()..color = const Color(0xFF7A4526);
        canvas.drawRect(
          Rect.fromLTWH(w * 0.68, h * 0.55, w * 0.17, h * 0.14),
          fort,
        );
        for (final x in [0.68, 0.72, 0.76, 0.8, 0.84]) {
          canvas.drawRect(
            Rect.fromLTWH(w * x, h * 0.52, w * 0.018, h * 0.04),
            fort,
          );
        }
        canvas.drawCircle(Offset(w * 0.765, h * 0.5), w * 0.025, fort);
        break;

      case SceneKind.city:
        canvas.drawRect(
          rect,
          skyPaint(const [Color(0xFF2B4650), Color(0xFFE79B63)]),
        );
        sun(w * 0.8, h * 0.22, w * 0.07, const Color(0xFFF6E9CE));

        final building = Paint()..color = const Color(0xFF17332F);
        final heights = [0.6, 0.5, 0.66, 0.42, 0.58, 0.48, 0.64, 0.54];
        for (var i = 0; i < heights.length; i++) {
          final left = w * (0.04 + i * 0.12);
          final top = h * heights[i];
          canvas.drawRect(Rect.fromLTWH(left, top, w * 0.1, h - top), building);
          final window = Paint()..color = const Color(0xCCF6C97C);
          for (var r = 0; r < 3; r++) {
            for (var c = 0; c < 2; c++) {
              canvas.drawRect(
                Rect.fromLTWH(
                  left + w * (0.02 + c * 0.04),
                  top + h * (0.05 + r * 0.09),
                  w * 0.014,
                  h * 0.025,
                ),
                window,
              );
            }
          }
        }
        canvas.drawRect(
          Rect.fromLTWH(0, h * 0.94, w, h * 0.06),
          Paint()..color = const Color(0xFF0E2A26),
        );
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _ScenePainter oldDelegate) =>
      oldDelegate.kind != kind;
}

extension on double {
  double cos() {
    // Chhota approximation — palm leaves ke liye kaafi hai.
    const pi = 3.1415926535897932;
    var x = this % (2 * pi);
    if (x > pi) x -= 2 * pi;
    final x2 = x * x;
    return 1 - x2 / 2 + x2 * x2 / 24 - x2 * x2 * x2 / 720;
  }

  double abs() => this < 0 ? -this : this;
}
