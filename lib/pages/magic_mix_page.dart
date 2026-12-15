import 'package:flutter/material.dart';
import '../services/db_service.dart';
import '../widgets.dart';

class MagicMixPage extends StatefulWidget {
  const MagicMixPage({super.key});
  @override
  State<MagicMixPage> createState() => _MagicMixPageState();
}

class _MagicMixPageState extends State<MagicMixPage> {
  static const names = ['Red', 'Yellow', 'Blue'];
  static const cols = [Colors.red, Colors.yellow, Colors.blue];
  int a = 2;
  int b = 1;
  bool _claimed = false;

  Future<void> _learned() async {
    if (_claimed) return;
    setState(() => _claimed = true);
    try {
      await DbService.logActivity('mix', '${names[a]} + ${names[b]} = ${_mixName()}', 5);
    } catch (_) {}
    if (!mounted) return;
    await showCelebration(context, 'Great mixing!', 'You learned a new color. +5 ⭐');
  }

  Color _mix() {
    final pair = {a, b};
    if (pair.length == 1) return cols[a];
    if (pair.containsAll([2, 1])) return Colors.green;
    if (pair.containsAll([0, 1])) return Colors.orange;
    return Colors.purple;
  }

  String _mixName() {
    final c = _mix();
    if (c == Colors.green) return 'Green';
    if (c == Colors.orange) return 'Orange';
    if (c == Colors.purple) return 'Purple';
    return names[a];
  }

  Widget _row(String label, int selected, ValueChanged<int> onPick) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(label),
        const SizedBox(width: 10),
        for (int i = 0; i < 3; i++)
          GestureDetector(
            onTap: () => onPick(i),
            child: Container(
              width: 44,
              height: 44,
              margin: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: cols[i],
                shape: BoxShape.circle,
                border: Border.all(
                    color: selected == i ? Colors.black : Colors.white, width: 4),
              ),
            ),
          ),
      ],
    );
  }

  Widget _example(Color x, Color y, Color z, String text) {
    Widget dot(Color c) => CircleAvatar(radius: 18, backgroundColor: c);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            dot(x), const Text('  +  '), dot(y), const Text('  =  '), dot(z),
            const SizedBox(width: 14),
            Text(text),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Magic Mix 🪄')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(child: Image.asset('assets/images/wand.png', height: 100)),
          const SizedBox(height: 8),
          _example(Colors.blue, Colors.yellow, Colors.green, 'Green'),
          _example(Colors.red, Colors.yellow, Colors.orange, 'Orange'),
          _example(Colors.red, Colors.blue, Colors.purple, 'Purple'),
          const SizedBox(height: 18),
          const Text('Try Yourself',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          _row('Color 1', a, (i) => setState(() => a = i)),
          _row('Color 2', b, (i) => setState(() => b = i)),
          const SizedBox(height: 16),
          Center(
            child: CircleAvatar(radius: 48, backgroundColor: _mix()),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text('${names[a]} + ${names[b]} = ${_mixName()}',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            icon: const Icon(Icons.auto_awesome),
            label: Text(_claimed ? 'Learned ✅' : 'I learned it! (+5 ⭐)'),
            onPressed: _claimed ? null : _learned,
          ),
        ],
      ),
    );
  }
}
