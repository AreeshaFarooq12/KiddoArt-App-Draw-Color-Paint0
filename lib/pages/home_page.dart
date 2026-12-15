import 'package:flutter/material.dart';
import '../app_state.dart';
import '../badges.dart';
import '../widgets.dart';
import 'coloring_page.dart';
import 'draw_page.dart';
import 'learn_page.dart';
import 'magic_mix_page.dart';
import 'notifications_page.dart';
import 'search_page.dart';
import 'settings_page.dart';

/// Dashboard: level, stats, streak, daily challenge, weekly chart, quick actions, recent drawings.
class HomePage extends StatelessWidget {
  final ValueChanged<int> onTab;
  const HomePage({super.key, required this.onTab});

  void _open(BuildContext c, Widget page) =>
      Navigator.push(c, MaterialPageRoute(builder: (_) => page));

  Widget _action(BuildContext c, String emoji, String label, Color color, Widget page) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => _open(c, page),
      child: Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 38)),
            const SizedBox(height: 4),
            Text(label,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _stat(String emoji, String value, String label) {
    return Expanded(
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Column(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 26)),
              const SizedBox(height: 4),
              Text(value,
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.bold)),
              Text(label, style: const TextStyle(fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _weekChart(BuildContext context) {
    final counts = AppState.last7Days();
    final maxV = counts.reduce((a, b) => a > b ? a : b);
    final now = DateTime.now();
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final color = Theme.of(context).colorScheme.primary;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('This week',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            SizedBox(
              height: 90,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(7, (i) {
                  final day = now.subtract(Duration(days: 6 - i));
                  final h = maxV == 0 ? 4.0 : 4 + 56.0 * counts[i] / maxV;
                  return Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text('${counts[i]}',
                            style: const TextStyle(fontSize: 11)),
                        const SizedBox(height: 2),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 600),
                          curve: Curves.easeOut,
                          height: h,
                          margin: const EdgeInsets.symmetric(horizontal: 6),
                          decoration: BoxDecoration(
                            color: counts[i] == 0 ? Colors.grey.shade400 : color,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(names[day.weekday - 1],
                            style: const TextStyle(fontSize: 11)),
                      ],
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final challenge = DailyChallenge.today();
    return Scaffold(
      appBar: AppBar(
        title: ValueListenableBuilder<String>(
          valueListenable: AppState.userName,
          builder: (_, name, __) => Text('Hi, $name! 👋'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => _open(context, const SearchPage()),
          ),
          ValueListenableBuilder(
            valueListenable: AppState.inbox,
            builder: (_, __, ___) => IconButton(
              icon: Badge(
                isLabelVisible: AppState.unreadCount > 0,
                label: Text('${AppState.unreadCount}'),
                child: const Icon(Icons.notifications),
              ),
              onPressed: () => _open(context, const NotificationsPage()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => _open(context, const SettingsPage()),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge(
            [AppState.stars, AppState.gallery, AppState.activities, AppState.unlocked]),
        builder: (context, _) {
          final stars = AppState.stars.value;
          final drawings = AppState.gallery.value;
          final level = AppState.levelOf(stars);
          final toNext = 50 - (stars % 50);
          final progress = (stars % 50) / 50;
          final streak = AppState.streak();
          final done = AppState.challengeDoneToday;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: Image.asset('assets/images/rainbow.png', height: 70),
              ),
              const SizedBox(height: 6),
              // Level banner with mascot
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [Colors.indigo, Colors.purple]),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    ValueListenableBuilder<String>(
                      valueListenable: AppState.avatar,
                      builder: (_, a, __) => BouncingEmoji(a, size: 54),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Level $level Artist 🎨',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold)),
                          const SizedBox(height: 10),
                          TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: progress),
                            duration: const Duration(milliseconds: 800),
                            builder: (_, v, __) => LinearProgressIndicator(
                              value: v,
                              minHeight: 10,
                              borderRadius: BorderRadius.circular(8),
                              backgroundColor: Colors.white24,
                              color: Colors.amber,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text('$toNext ⭐ more to reach Level ${level + 1}',
                              style: const TextStyle(color: Colors.white70)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  _stat('⭐', '$stars', 'Stars'),
                  _stat('🖼️', '${drawings.length}', 'Drawings'),
                  _stat('🔥', '$streak', 'Day streak'),
                  _stat('🏅', '${AppState.unlocked.value.length}/${kBadges.length}',
                      'Badges'),
                ],
              ),
              const SizedBox(height: 14),
              // Daily challenge
              Card(
                color: done
                    ? Colors.green.shade100
                    : Theme.of(context).colorScheme.tertiaryContainer,
                child: ListTile(
                  leading: Image.asset('assets/images/rocket.png', height: 46),
                  title: Text(done ? 'Challenge done today ✅' : "Today's Challenge 🎯"),
                  subtitle: Text(done
                      ? 'Come back tomorrow for a new one!'
                      : '${challenge.title}  (+30 ⭐)'),
                  trailing: done ? null : const Icon(Icons.chevron_right),
                  onTap: done
                      ? null
                      : () => _open(
                            context,
                            DrawPage(
                              title: 'Challenge: ${challenge.title}',
                              challenge: true,
                            ),
                          ),
                ),
              ),
              const SizedBox(height: 10),
              _weekChart(context),
              const SizedBox(height: 18),
              const Text('What do you want to do today?',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.45,
                children: [
                  _action(context, '✏️', 'Free Draw', Colors.orange,
                      const DrawPage()),
                  _action(context, '🖍️', 'Coloring', Colors.pink,
                      const ColoringPage()),
                  _action(context, '💡', 'Learn to Draw', Colors.green,
                      const LearnPage()),
                  _action(context, '🧪', 'Magic Mix', Colors.blue,
                      const MagicMixPage()),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  const Expanded(
                    child: Text('Recent Drawings',
                        style:
                            TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                  ),
                  TextButton(
                      onPressed: () => onTab(2), child: const Text('See all')),
                ],
              ),
              if (drawings.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(
                        child: Text('No drawings yet. Start creating! 🎨')),
                  ),
                )
              else
                SizedBox(
                  height: 120,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: drawings.length > 6 ? 6 : drawings.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 10),
                    itemBuilder: (_, i) => AspectRatio(
                      aspectRatio: 1,
                      child: Card(
                        clipBehavior: Clip.antiAlias,
                        child: DrawingThumb(drawings[i]),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
