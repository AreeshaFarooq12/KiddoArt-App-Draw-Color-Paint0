import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'app_state.dart';

class StrokesPainter extends CustomPainter {
  final List<Stroke> strokes;
  StrokesPainter(this.strokes);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);
    for (final s in strokes) {
      if (s.points.length == 1) {
        canvas.drawCircle(s.points.first, s.size / 2, Paint()..color = s.color);
        continue;
      }
      final paint = Paint()
        ..color = s.color
        ..strokeWidth = s.size
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;
      final path = Path()..moveTo(s.points.first.dx, s.points.first.dy);
      for (final p in s.points.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

/// Shows a saved drawing scaled to fit its parent.
class DrawingThumb extends StatelessWidget {
  final SavedDrawing drawing;
  const DrawingThumb(this.drawing, {super.key});

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.contain,
      child: SizedBox(
        width: drawing.canvasSize.width,
        height: drawing.canvasSize.height,
        child: CustomPaint(painter: StrokesPainter(drawing.strokes)),
      ),
    );
  }
}

const List<Color> kPalette = [
  Colors.red,
  Colors.orange,
  Colors.yellow,
  Colors.green,
  Colors.blue,
  Colors.purple,
  Colors.pink,
  Colors.brown,
  Colors.black,
];

class ColorDots extends StatelessWidget {
  final Color selected;
  final ValueChanged<Color> onPick;
  const ColorDots({super.key, required this.selected, required this.onPick});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: kPalette.map((c) {
          final on = c == selected;
          return GestureDetector(
            onTap: () => onPick(c),
            child: Container(
              width: 36,
              height: 36,
              margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
              decoration: BoxDecoration(
                color: c,
                shape: BoxShape.circle,
                border: Border.all(
                  color: on ? Colors.grey.shade800 : Colors.white,
                  width: on ? 4 : 2,
                ),
                boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 2)],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}


// ---------------------------------------------------------------- ANIMATIONS

/// Emoji jo upar-neeche uchhalta rehta hai (mascot).
class BouncingEmoji extends StatefulWidget {
  final String emoji;
  final double size;
  const BouncingEmoji(this.emoji, {super.key, this.size = 40});
  @override
  State<BouncingEmoji> createState() => _BouncingEmojiState();
}

class _BouncingEmojiState extends State<BouncingEmoji>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, child) => Transform.translate(
        offset: Offset(0, -8 * Curves.easeInOut.transform(_c.value)),
        child: child,
      ),
      child: Text(widget.emoji, style: TextStyle(fontSize: widget.size)),
    );
  }
}

class _Particle {
  final double x, speed, phase, size;
  final Color color;
  _Particle(this.x, this.speed, this.phase, this.size, this.color);
}

class _ConfettiPainter extends CustomPainter {
  final List<_Particle> particles;
  final Animation<double> anim;
  _ConfettiPainter(this.particles, this.anim) : super(repaint: anim);

  @override
  void paint(Canvas canvas, Size size) {
    final t = anim.value;
    for (final p in particles) {
      final y = -20 + t * (size.height + 40) * p.speed;
      final x = p.x * size.width + math.sin(t * 8 + p.phase) * 18;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(t * 10 + p.phase);
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size * 0.6),
        Paint()..color = p.color.withOpacity((1 - t * 0.6).clamp(0.0, 1.0)),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter old) => false;
}

class _CelebrationBody extends StatefulWidget {
  final String title;
  final String message;
  const _CelebrationBody(this.title, this.message);
  @override
  State<_CelebrationBody> createState() => _CelebrationBodyState();
}

class _CelebrationBodyState extends State<_CelebrationBody>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2800),
  )..forward();

  late final List<_Particle> _particles = () {
    final r = math.Random(7);
    const cols = [
      Colors.red, Colors.orange, Colors.yellow, Colors.green,
      Colors.blue, Colors.purple, Colors.pink, Colors.teal,
    ];
    return List.generate(
      45,
      (_) => _Particle(r.nextDouble(), 0.5 + r.nextDouble() * 0.7,
          r.nextDouble() * 6, 8 + r.nextDouble() * 8, cols[r.nextInt(cols.length)]),
    );
  }();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 270,
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(painter: _ConfettiPainter(_particles, _c)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const BouncingEmoji('🎉', size: 60),
                const SizedBox(height: 10),
                Text(widget.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(widget.message, textAlign: TextAlign.center),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Yay! OK'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Confetti wala celebration popup.
Future<void> showCelebration(BuildContext context, String title, String message) {
  return showDialog(
    context: context,
    builder: (_) => Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: _CelebrationBody(title, message),
    ),
  );
}
