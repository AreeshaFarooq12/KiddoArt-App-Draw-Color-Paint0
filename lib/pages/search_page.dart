import 'package:flutter/material.dart';
import '../app_state.dart';
import '../models.dart';
import '../widgets.dart';
import 'categories_page.dart';
import 'draw_page.dart';

/// Drawing topics aur meri drawings mein search.
class SearchPage extends StatefulWidget {
  const SearchPage({super.key});
  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final q = _q.trim().toLowerCase();

    // Topics (Cat, Dog, Rocket ...)
    final topics = <List<String>>[];
    CategoriesPage.levels.forEach((level, items) {
      for (final it in items) {
        if (q.isEmpty || it[1].toLowerCase().contains(q)) {
          topics.add([it[0], it[1], level]);
        }
      }
    });

    final drawings = AppState.gallery.value
        .where((d) => q.isNotEmpty && d.title.toLowerCase().contains(q))
        .toList();
    final acts = AppState.activities.value
        .where((a) => q.isNotEmpty && a.detail.toLowerCase().contains(q))
        .take(10)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          autofocus: true,
          onChanged: (v) => setState(() => _q = v),
          decoration: const InputDecoration(
            hintText: 'Search topics, drawings...',
            border: InputBorder.none,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          const Text('Drawing topics',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          if (topics.isEmpty) const Text('No topic found'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: topics
                .map((t) => ActionChip(
                      avatar: Text(t[0]),
                      label: Text('${t[1]} · ${t[2]}'),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => DrawPage(title: 'Draw a ${t[1]}')),
                      ),
                    ))
                .toList(),
          ),
          if (q.isNotEmpty) ...[
            const SizedBox(height: 20),
            const Text('My drawings',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            if (drawings.isEmpty) const Text('No drawing found'),
            for (final d in drawings)
              Card(
                child: ListTile(
                  leading: SizedBox(
                      width: 52, height: 52, child: DrawingThumb(d)),
                  title: Text(d.title),
                  subtitle: Text(timeAgo(d.date)),
                  onTap: () => showDialog(
                    context: context,
                    builder: (_) => Dialog(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: DrawingThumb(d),
                      ),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 20),
            const Text('My activity',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            if (acts.isEmpty) const Text('Nothing found'),
            for (final a in acts)
              ListTile(
                leading: Text(a.emoji, style: const TextStyle(fontSize: 26)),
                title: Text(a.detail),
                subtitle: Text('+${a.stars} ⭐ · ${timeAgo(a.date)}'),
              ),
          ],
        ],
      ),
    );
  }
}
