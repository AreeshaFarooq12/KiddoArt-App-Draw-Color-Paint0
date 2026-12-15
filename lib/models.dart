/// Chhote data models: Activity, AppNotification.

class Activity {
  final String type; // draw | coloring | lesson | mix | challenge
  final String detail;
  final int stars;
  final DateTime date;
  Activity(this.type, this.detail, this.stars, this.date);

  factory Activity.fromRow(Map<String, dynamic> r) => Activity(
        r['type'] as String,
        (r['detail'] as String?) ?? '',
        (r['stars'] as num?)?.toInt() ?? 0,
        DateTime.parse(r['created_at'] as String).toLocal(),
      );

  String get emoji {
    switch (type) {
      case 'draw':
        return '✏️';
      case 'coloring':
        return '🖍️';
      case 'lesson':
        return '💡';
      case 'mix':
        return '🧪';
      case 'challenge':
        return '🎯';
      default:
        return '⭐';
    }
  }
}

class AppNotification {
  final String? id;
  final String title;
  final String body;
  final String icon;
  final DateTime date;
  bool read;
  AppNotification(this.title, this.body, this.icon, this.date,
      {this.id, this.read = false});

  factory AppNotification.fromRow(Map<String, dynamic> r) => AppNotification(
        r['title'] as String,
        (r['body'] as String?) ?? '',
        (r['icon'] as String?) ?? '🔔',
        DateTime.parse(r['created_at'] as String).toLocal(),
        id: r['id'] as String?,
        read: (r['read'] as bool?) ?? false,
      );
}

String timeAgo(DateTime d) {
  final diff = DateTime.now().difference(d);
  if (diff.inMinutes < 1) return 'just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
  if (diff.inHours < 24) return '${diff.inHours} h ago';
  if (diff.inDays < 7) return '${diff.inDays} d ago';
  return '${d.day}/${d.month}/${d.year}';
}
