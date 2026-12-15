import 'package:flutter/material.dart';
import '../app_state.dart';
import '../services/db_service.dart';
import '../widgets.dart';

const double _unit = 300;

List<Path> _buildRegions() {
  Path rect(double l, double t, double w, double h) =>
      Path()..addRect(Rect.fromLTWH(l, t, w, h));
  Path oval(double l, double t, double w, double h) =>
      Path()..addOval(Rect.fromLTWH(l, t, w, h));
  return [
    rect(0, 0, 300, 300), // 0 sky
    rect(0, 230, 300, 70), // 1 grass
    oval(210, 20, 60, 60), // 2 sun
    oval(20, 35, 80, 36), // 3 cloud
    rect(40, 150, 16, 80), // 4 trunk
    oval(15, 95, 66, 66), // 5 crown
    rect(110, 150, 130, 90), // 6 wall
    Path()
      ..moveTo(95, 150)
      ..lineTo(175, 85)
      ..lineTo(255, 150)
      ..close(), // 7 roof
    rect(160, 190, 28, 50), // 8 door
    rect(122, 168, 26, 26), // 9 window
    rect(198, 168, 26, 26), // 10 window
  ];
}

class _ScenePainter extends CustomPainter {
  final List<Path> regions;
  final List<Color> fills;
  _ScenePainter(this.regions, this.fills);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / _unit, size.height / _unit);
    for (int i = 0; i < regions.length; i++) {
      canvas.drawPath(regions[i], Paint()..color = fills[i]);
      canvas.drawPath(
        regions[i],
        Paint()
          ..color = Colors.black
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class ColoringPage extends StatefulWidget {
  const ColoringPage({super.key});
  @override
  State<ColoringPage> createState() => _ColoringPageState();
}

class _ColoringPageState extends State<ColoringPage> {
  final regions = _buildRegions();
  late List<Color> fills = List.filled(regions.length, Colors.white);
  Color color = Colors.red;

  void _tap(Offset p, double scale) {
    final point = p / scale;
    for (int i = regions.length - 1; i >= 0; i--) {
      if (regions[i].contains(point)) {
        setState(() => fills[i] = color);
        return;
      }
    }
  }

  bool _claimed = false;

  Future<void> _done() async {
    if (_claimed) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Already claimed! Tap ↻ to color again.')));
      return;
    }
    if (fills.every((c) => c == Colors.white)) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Color something first! 🖍️')));
      return;
    }
    _claimed = true;
    try {
      await DbService.logActivity('coloring', 'Colored the village scene', 10);
    } catch (_) {}
    if (!mounted) return;
    await showCelebration(context, 'Amazing!', 'You completed your coloring! +10 ⭐');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Coloring'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => setState(() {
              fills = List.filled(regions.length, Colors.white);
              _claimed = false;
            }),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Image.asset('assets/images/crayons.png', height: 56),
            const SizedBox(height: 6),
            const Text('Tap a part of the picture to fill it with color'),
            const SizedBox(height: 12),
            AspectRatio(
              aspectRatio: 1,
              child: LayoutBuilder(builder: (context, box) {
                final scale = box.maxWidth / _unit;
                return GestureDetector(
                  onTapDown: (d) => _tap(d.localPosition, scale),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: CustomPaint(
                      size: Size.infinite,
                      painter: _ScenePainter(regions, fills),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                    child: ColorDots(
                        selected: color, onPick: (c) => setState(() => color = c))),
                IconButton.filledTonal(
                  icon: const Icon(Icons.cleaning_services),
                  onPressed: () => setState(() => color = Colors.white),
                ),
              ],
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton.icon(
                onPressed: _done,
                icon: const Icon(Icons.check),
                label: const Text('Done'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
