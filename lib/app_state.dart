import 'package:flutter/material.dart';
import 'models.dart';

class Stroke {
  final List<Offset> points;
  final Color color;
  final double size;
  Stroke(this.points, this.color, this.size);

  /// Points ko flat list [x1,y1,x2,y2,...] bana kar JSON mein store karte hain.
  Map<String, dynamic> toJson() {
    final flat = <double>[];
    for (final p in points) {
      flat.add(double.parse(p.dx.toStringAsFixed(1)));
      flat.add(double.parse(p.dy.toStringAsFixed(1)));
    }
    return {'c': color.value, 's': size, 'p': flat};
  }

  factory Stroke.fromJson(Map<String, dynamic> j) {
    final flat = (j['p'] as List).map((e) => (e as num).toDouble()).toList();
    final pts = <Offset>[];
    for (int i = 0; i + 1 < flat.length; i += 2) {
      pts.add(Offset(flat[i], flat[i + 1]));
    }
    return Stroke(pts, Color((j['c'] as num).toInt()), (j['s'] as num).toDouble());
  }
}

class SavedDrawing {
  final String? id; // Supabase row id (guest mode mein null)
  final String title;
  final List<Stroke> strokes;
  final Size canvasSize;
  final DateTime date;
  SavedDrawing(this.title, this.strokes, this.canvasSize, this.date, {this.id});

  factory SavedDrawing.fromRow(Map<String, dynamic> r) {
    final strokes = (r['strokes'] as List)
        .map((s) => Stroke.fromJson(Map<String, dynamic>.from(s as Map)))
        .toList();
    return SavedDrawing(
      r['title'] as String,
      strokes,
      Size((r['canvas_width'] as num).toDouble(),
          (r['canvas_height'] as num).toDouble()),
      DateTime.parse(r['created_at'] as String).toLocal(),
      id: r['id'] as String?,
    );
  }
}

/// App ka state. Logged-in user ka data Supabase se aata hai (DbService),
/// guest ka data sirf memory mein rehta hai.
class AppState {
  static const List<Color> seeds = [
    Colors.deepPurple, Colors.pink, Colors.orange,
    Colors.green, Colors.blue, Colors.teal,
  ];

  static final ValueNotifier<ThemeMode> themeMode = ValueNotifier(ThemeMode.light);
  static final ValueNotifier<Color> seed = ValueNotifier(seeds[0]);
  static final ValueNotifier<int> stars = ValueNotifier(0);
  static final ValueNotifier<List<SavedDrawing>> gallery = ValueNotifier([]);
  static final ValueNotifier<String> userName = ValueNotifier('Little Artist');

  static final ValueNotifier<String> avatar = ValueNotifier('🦊');
  static final ValueNotifier<List<Activity>> activities = ValueNotifier([]);
  static final ValueNotifier<List<AppNotification>> inbox = ValueNotifier([]);
  static final ValueNotifier<Set<String>> unlocked = ValueNotifier<Set<String>>({});

  static bool sound = true;
  static bool music = true;
  static bool notifications = true;

  static int countOf(String type) =>
      activities.value.where((a) => a.type == type).length;

  static int get unreadCount => inbox.value.where((n) => !n.read).length;

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// Aaj ka daily challenge ho chuka hai?
  static bool get challengeDoneToday {
    final now = DateTime.now();
    return activities.value
        .any((a) => a.type == 'challenge' && _sameDay(a.date, now));
  }

  /// Lagatar kitne din activity ki (aaj ya kal tak).
  static int streak() {
    final days = <DateTime>{
      for (final a in activities.value)
        DateTime(a.date.year, a.date.month, a.date.day)
    };
    var day = DateTime.now();
    day = DateTime(day.year, day.month, day.day);
    if (!days.contains(day)) {
      day = day.subtract(const Duration(days: 1));
    }
    var n = 0;
    while (days.contains(day)) {
      n++;
      day = day.subtract(const Duration(days: 1));
    }
    return n;
  }

  /// Pichle 7 din (purana -> aaj) ki activity counts.
  static List<int> last7Days() {
    final today = DateTime.now();
    return List.generate(7, (i) {
      final d = today.subtract(Duration(days: 6 - i));
      return activities.value.where((a) => _sameDay(a.date, d)).length;
    });
  }

  /// Har 50 stars par ek level.
  static int levelOf(int s) => s ~/ 50 + 1;

  static void reset() {
    themeMode.value = ThemeMode.light;
    seed.value = seeds[0];
    stars.value = 0;
    gallery.value = [];
    userName.value = 'Little Artist';
    avatar.value = '🦊';
    activities.value = [];
    inbox.value = [];
    unlocked.value = {};
    sound = true;
    music = true;
    notifications = true;
  }
}
