import 'package:flutter/material.dart';
import 'draw_page.dart';

class CategoriesPage extends StatelessWidget {
  const CategoriesPage({super.key});

  static const levels = <String, List<List<String>>>{
    'Easy': [['☀️', 'Sun'], ['🏠', 'House'], ['🌸', 'Flower'], ['🍎', 'Apple'], ['☁️', 'Cloud']],
    'Beginner': [['🐱', 'Cat'], ['🐶', 'Dog'], ['🦋', 'Butterfly'], ['🐟', 'Fish'], ['🚗', 'Car']],
    'Medium': [['🦖', 'Dinosaur'], ['🤖', 'Robot'], ['🚀', 'Rocket'], ['🏰', 'Castle'], ['🧜', 'Mermaid']],
    'Advanced': [['🌌', 'Space'], ['🌊', 'Ocean'], ['🌴', 'Jungle'], ['🦄', 'Fantasy'], ['🏙️', 'City']],
  };
  static const colors = {
    'Easy': Colors.green,
    'Beginner': Colors.blue,
    'Medium': Colors.orange,
    'Advanced': Colors.purple,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Choose a Drawing')),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: levels.entries.map((e) {
          final color = colors[e.key]!;
          return Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              border: Border.all(color: color, width: 2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Chip(
                  label: Text(e.key,
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold)),
                  backgroundColor: color,
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 78,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: e.value.map((item) {
                      return InkWell(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  DrawPage(title: 'Draw a ${item[1]}')),
                        ),
                        child: Container(
                          width: 76,
                          margin: const EdgeInsets.only(right: 8),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(item[0], style: const TextStyle(fontSize: 30)),
                              Text(item[1], style: const TextStyle(fontSize: 12)),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
