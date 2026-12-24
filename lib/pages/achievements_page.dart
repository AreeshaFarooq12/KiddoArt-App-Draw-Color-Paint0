import 'package:flutter/material.dart';
import '../app_state.dart';
import '../badges.dart';

class AchievementsPage extends StatelessWidget {
  const AchievementsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Achievements 🏆')),
      body: ListenableBuilder(
        listenable: Listenable.merge(
            [AppState.stars, AppState.gallery, AppState.activities, AppState.unlocked]),
        builder: (context, _) {
          final stats = Stats.current();
          final unlockedKeys = AppState.unlocked.value;
          bool isUnlocked(BadgeDef b) =>
              unlockedKeys.contains(b.key) || b.value(stats) >= b.goal;

          final locked = kBadges.where((b) => !isUnlocked(b)).toList()
            ..sort((a, b) => (b.value(stats) / b.goal)
                .compareTo(a.value(stats) / a.goal));
          final next = locked.isEmpty ? null : locked.first;
          final doneCount = kBadges.where(isUnlocked).length;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [Colors.indigo, Colors.purple]),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(children: [
                  Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('⭐ ${stats.stars} Stars',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Text('🖼️ ${stats.drawings} Drawings   🔥 ${stats.streak} day streak',
                        style: const TextStyle(
                            color: Colors.white, fontSize: 15)),
                    const SizedBox(height: 4),
                    Text('🏅 $doneCount / ${kBadges.length} badges',
                        style: const TextStyle(
                            color: Colors.white, fontSize: 15)),
                  ],
                  )),
                  Image.asset('assets/images/trophy.png', height: 84),
                ]),
              ),
              const SizedBox(height: 20),
              const Text('My Badges',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.15,
                children: kBadges.map((b) {
                  final ok = isUnlocked(b);
                  final v = b.value(stats).clamp(0, b.goal);
                  return Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: ok ? Colors.amber.shade100 : Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Opacity(
                          opacity: ok ? 1 : 0.35,
                          child: Text(b.emoji,
                              style: const TextStyle(fontSize: 32)),
                        ),
                        Text(b.title,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: Colors.black87,
                                fontWeight: FontWeight.w600)),
                        Text(b.desc,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: Colors.black54, fontSize: 11)),
                        const SizedBox(height: 4),
                        Text(ok ? 'Unlocked ✅' : '$v / ${b.goal} 🔒',
                            style: const TextStyle(
                                color: Colors.black54, fontSize: 12)),
                      ],
                    ),
                  );
                }).toList(),
              ),
              if (next != null) ...[
                const SizedBox(height: 20),
                const Text('Next Achievement',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ListTile(
                  leading: Text(next.emoji, style: const TextStyle(fontSize: 30)),
                  title: Text(next.title),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: LinearProgressIndicator(
                      value: (next.value(stats) / next.goal).clamp(0.0, 1.0),
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  trailing: Text(
                      '${((next.value(stats) / next.goal).clamp(0.0, 1.0) * 100).round()}%'),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
