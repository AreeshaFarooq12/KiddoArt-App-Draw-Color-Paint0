import 'package:flutter/material.dart';
import '../app_state.dart';
import '../services/db_service.dart';
import '../widgets.dart';

class DrawPage extends StatefulWidget {
  final String title;
  final bool challenge;
  const DrawPage({super.key, this.title = 'Free Draw', this.challenge = false});
  @override
  State<DrawPage> createState() => _DrawPageState();
}

class _DrawPageState extends State<DrawPage> {
  // Har pan (ek ungli ka swipe) ek "group" hai. Mirror mode mein group mein 2 strokes hote hain.
  final List<List<Stroke>> _groups = [];
  final List<List<Stroke>> _redo = [];
  List<Stroke> _active = [];

  Color _color = Colors.red;
  double _size = 8;
  bool _eraser = false;
  bool _mirror = false;
  bool _rainbow = false;
  double _hue = 0;
  bool _saving = false;
  Size _canvasSize = const Size(300, 400);

  List<Stroke> get _allStrokes => [for (final g in _groups) ...g];

  Color get _currentColor {
    if (_eraser) return Colors.white;
    if (_rainbow) return HSVColor.fromAHSV(1, _hue % 360, 0.9, 1).toColor();
    return _color;
  }

  Offset _mirrorOf(Offset p) => Offset(_canvasSize.width - p.dx, p.dy);

  void _start(Offset p) {
    final c = _currentColor;
    final group = <Stroke>[Stroke([p], c, _size)];
    if (_mirror) group.add(Stroke([_mirrorOf(p)], c, _size));
    setState(() {
      _groups.add(group);
      _active = List.of(group);
      _redo.clear();
    });
  }

  void _update(Offset p) {
    if (_active.isEmpty) return;
    setState(() {
      _active[0].points.add(p);
      if (_mirror && _active.length > 1) {
        _active[1].points.add(_mirrorOf(p));
      }
      // Rainbow: har kuch points ke baad naya rang
      if (_rainbow && !_eraser && _active[0].points.length >= 6) {
        _hue += 28;
        final c = _currentColor;
        final next = <Stroke>[Stroke([p], c, _size)];
        if (_mirror) next.add(Stroke([_mirrorOf(p)], c, _size));
        _groups.last.addAll(next);
        _active = next;
      }
    });
  }

  void _undo() {
    if (_groups.isEmpty) return;
    setState(() => _redo.add(_groups.removeLast()));
  }

  void _redoStroke() {
    if (_redo.isEmpty) return;
    setState(() => _groups.add(_redo.removeLast()));
  }

  void _clear() {
    setState(() {
      _groups.clear();
      _redo.clear();
      _active = [];
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    if (_allStrokes.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Draw something first!')));
      return;
    }
    setState(() => _saving = true);
    try {
      final bonus = widget.challenge && !AppState.challengeDoneToday;
      await DbService.saveDrawing(
        widget.title,
        _allStrokes,
        _canvasSize,
        challenge: widget.challenge,
      );
      if (!mounted) return;
      await showCelebration(
        context,
        'Amazing!',
        '${bonus ? 'Challenge complete! +30 ⭐' : 'Saved to your Gallery. +10 ⭐'}'
        '${DbService.loggedIn ? '' : '\nLogin karo to data hamesha save rahe.'}',
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Save failed. Check your internet and try again.')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset('assets/images/palette.png', height: 28),
            const SizedBox(width: 8),
            Expanded(
              child: Text(widget.title, overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
        actions: [
          IconButton(icon: const Icon(Icons.undo), onPressed: _undo),
          IconButton(icon: const Icon(Icons.redo), onPressed: _redoStroke),
          IconButton(icon: const Icon(Icons.delete_outline), onPressed: _clear),
          IconButton(
            icon: _saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.save),
            onPressed: _saving ? null : _save,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(11),
                  child: LayoutBuilder(builder: (context, box) {
                    _canvasSize = Size(box.maxWidth, box.maxHeight);
                    return GestureDetector(
                      onPanStart: (d) => _start(d.localPosition),
                      onPanUpdate: (d) => _update(d.localPosition),
                      child: Stack(
                        children: [
                          SizedBox.expand(
                            child: CustomPaint(
                                painter: StrokesPainter(_allStrokes)),
                          ),
                          if (_mirror)
                            Positioned(
                              left: box.maxWidth / 2 - 0.5,
                              top: 0,
                              bottom: 0,
                              child: IgnorePointer(
                                child: Container(
                                    width: 1, color: Colors.purple.withOpacity(0.35)),
                              ),
                            ),
                        ],
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
          // Magic tools
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('🦋 Mirror'),
                  selected: _mirror,
                  onSelected: (v) => setState(() => _mirror = v),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('🌈 Rainbow'),
                  selected: _rainbow,
                  onSelected: (v) => setState(() {
                    _rainbow = v;
                    if (v) _eraser = false;
                  }),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Expanded(
                  child: ColorDots(
                    selected: _eraser ? Colors.transparent : _color,
                    onPick: (c) => setState(() {
                      _color = c;
                      _eraser = false;
                      _rainbow = false;
                    }),
                  ),
                ),
                IconButton.filledTonal(
                  isSelected: _eraser,
                  icon: const Icon(Icons.cleaning_services),
                  onPressed: () => setState(() {
                    _eraser = !_eraser;
                    if (_eraser) _rainbow = false;
                  }),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Row(
              children: [
                const Icon(Icons.brush, size: 18),
                Expanded(
                  child: Slider(
                    min: 2,
                    max: 30,
                    value: _size,
                    onChanged: (v) => setState(() => _size = v),
                  ),
                ),
                Text('${_size.round()}'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
