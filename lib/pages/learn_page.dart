import 'package:flutter/material.dart';
import '../services/db_service.dart';
import '../widgets.dart';
import 'draw_page.dart';

class _CatPainter extends CustomPainter {
  final int step;
  _CatPainter(this.step);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 200, size.height / 220);
    final line = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    final fillBlack = Paint()..color = Colors.black;

    if (step >= 4) {
      canvas.drawOval(const Rect.fromLTWH(55, 160, 90, 55), line);
    }
    if (step >= 1) {
      canvas.drawCircle(const Offset(100, 110), 55, line);
    }
    if (step >= 2) {
      canvas.drawPath(
          Path()
            ..moveTo(55, 80)
            ..lineTo(58, 28)
            ..lineTo(95, 58),
          line);
      canvas.drawPath(
          Path()
            ..moveTo(145, 80)
            ..lineTo(142, 28)
            ..lineTo(105, 58),
          line);
    }
    if (step >= 3) {
      canvas.drawCircle(const Offset(78, 105), 6, fillBlack);
      canvas.drawCircle(const Offset(122, 105), 6, fillBlack);
      canvas.drawPath(
          Path()
            ..moveTo(94, 120)
            ..lineTo(106, 120)
            ..lineTo(100, 128)
            ..close(),
          fillBlack);
      canvas.drawPath(
          Path()
            ..moveTo(100, 128)
            ..quadraticBezierTo(90, 142, 82, 134)
            ..moveTo(100, 128)
            ..quadraticBezierTo(110, 142, 118, 134),
          line);
    }
    if (step >= 4) {
      for (final dy in [-6.0, 4.0]) {
        canvas.drawLine(Offset(60, 125 + dy), const Offset(20, 120), line);
        canvas.drawLine(Offset(140, 125 + dy), const Offset(180, 120), line);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CatPainter old) => old.step != step;
}

class LearnPage extends StatefulWidget {
  const LearnPage({super.key});
  @override
  State<LearnPage> createState() => _LearnPageState();
}

class _LearnPageState extends State<LearnPage> {
  int step = 1;
  bool _claimed = false;

  Future<void> _finish() async {
    if (_claimed) return;
    setState(() => _claimed = true);
    try {
      await DbService.logActivity('lesson', 'Learned to draw a cat', 10);
    } catch (_) {}
    if (!mounted) return;
    await showCelebration(context, 'Lesson complete!', 'You learned to draw a cat. +10 ⭐');
  }
  static const hints = [
    'Draw a big circle for the head',
    'Add two pointy ears on top',
    'Draw eyes, a nose and a smile',
    'Add whiskers and a body. Done!',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Learn to Draw')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text('Draw a Cat 🐱',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text('Step $step of 4: ${hints[step - 1]}'),
            const SizedBox(height: 14),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 200 / 220,
                    child: CustomPaint(painter: _CatPainter(step)),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: step > 1 ? () => setState(() => step--) : null,
                    child: const Text('Previous'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: step < 4 ? () => setState(() => step++) : null,
                    child: const Text('Next'),
                  ),
                ),
              ],
            ),
            if (step == 4) ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  icon: const Icon(Icons.check_circle),
                  label: Text(_claimed ? 'Lesson done ✅' : 'I finished! (+10 ⭐)'),
                  onPressed: _claimed ? null : _finish,
                ),
              ),
            ],
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: FilledButton.tonalIcon(
                icon: const Icon(Icons.brush),
                label: const Text('Try Yourself'),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const DrawPage(title: 'Draw a Cat')),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
