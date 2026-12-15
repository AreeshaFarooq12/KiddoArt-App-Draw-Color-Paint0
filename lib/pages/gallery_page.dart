import 'package:flutter/material.dart';
import '../app_state.dart';
import '../services/db_service.dart';
import '../widgets.dart';
import 'draw_page.dart';

class GalleryPage extends StatelessWidget {
  const GalleryPage({super.key});

  String _date(DateTime d) => '${d.day}/${d.month}/${d.year}';

  Future<void> _delete(BuildContext context, SavedDrawing d) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete drawing?'),
        content: Text('"${d.title}" hamesha ke liye delete ho jayegi.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await DbService.deleteDrawing(d);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Delete failed. Check internet.')));
      }
    }
  }

  Future<void> _refresh() async {
    try {
      await DbService.loadDrawings();
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Gallery')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
            context, MaterialPageRoute(builder: (_) => const DrawPage())),
        icon: const Icon(Icons.add),
        label: const Text('New Drawing'),
      ),
      body: ValueListenableBuilder<List<SavedDrawing>>(
        valueListenable: AppState.gallery,
        builder: (_, list, __) {
          if (list.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset('assets/images/easel.png', height: 150),
                  const SizedBox(height: 12),
                  const Text('No drawings yet.\nTap "New Drawing" to start! 🎨',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16)),
                ],
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: _refresh,
            child: GridView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 90),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 0.85,
              ),
              itemCount: list.length,
              itemBuilder: (_, i) {
                final d = list[i];
                return Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => showDialog(
                      context: context,
                      builder: (_) => Dialog(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: DrawingThumb(d),
                        ),
                      ),
                    ),
                    child: Column(
                      children: [
                        Expanded(
                          child: Container(
                            color: Colors.white,
                            width: double.infinity,
                            child: DrawingThumb(d),
                          ),
                        ),
                        ListTile(
                          dense: true,
                          title: Text(d.title,
                              maxLines: 1, overflow: TextOverflow.ellipsis),
                          subtitle: Text(_date(d.date)),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => _delete(context, d),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
