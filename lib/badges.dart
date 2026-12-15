import 'app_state.dart';

/// Badge (achievement) definitions + daily challenge.
class Stats {
  final int drawings;
  final int colorings;
  final int lessons;
  final int challenges;
  final int streak;
  final int stars;
  Stats(this.drawings, this.colorings, this.lessons, this.challenges,
      this.streak, this.stars);

  factory Stats.current() => Stats(
        AppState.gallery.value.length,
        AppState.countOf('coloring'),
        AppState.countOf('lesson'),
        AppState.countOf('challenge'),
        AppState.streak(),
        AppState.stars.value,
      );
}

class BadgeDef {
  final String key;
  final String emoji;
  final String title;
  final String desc;
  final int goal;
  final int Function(Stats) value;
  const BadgeDef(this.key, this.emoji, this.title, this.desc, this.goal, this.value);
}

final List<BadgeDef> kBadges = [
  BadgeDef('first_drawing', '🎨', 'First Drawing', 'Save 1 drawing', 1, (s) => s.drawings),
  BadgeDef('drawings_5', '🖌️', 'Little Painter', 'Save 5 drawings', 5, (s) => s.drawings),
  BadgeDef('drawings_10', '🌟', 'Star Artist', 'Save 10 drawings', 10, (s) => s.drawings),
  BadgeDef('drawings_20', '🌈', 'Rainbow Artist', 'Save 20 drawings', 20, (s) => s.drawings),
  BadgeDef('colorist', '🖍️', 'Colorist', 'Finish 3 colorings', 3, (s) => s.colorings),
  BadgeDef('learner', '💡', 'Quick Learner', 'Finish 3 lessons', 3, (s) => s.lessons),
  BadgeDef('challenger', '🎯', 'Challenger', 'Do 1 daily challenge', 1, (s) => s.challenges),
  BadgeDef('streak_3', '🔥', 'On Fire', '3 days in a row', 3, (s) => s.streak),
  BadgeDef('stars_100', '⭐', 'Star Collector', 'Collect 100 stars', 100, (s) => s.stars),
];

/// Roz ka naya drawing challenge (date se choose hota hai, sab users ke liye same).
class DailyChallenge {
  final String emoji;
  final String title;
  const DailyChallenge(this.emoji, this.title);

  static const List<DailyChallenge> _all = [
    DailyChallenge('🐘', 'Draw a happy elephant'),
    DailyChallenge('🚀', 'Draw a rocket going to the moon'),
    DailyChallenge('🌈', 'Draw a rainbow over a house'),
    DailyChallenge('🐠', 'Draw fish in the sea'),
    DailyChallenge('🦁', 'Draw a friendly lion'),
    DailyChallenge('🍕', 'Draw your favourite food'),
    DailyChallenge('🏰', 'Draw a castle with a flag'),
    DailyChallenge('🦋', 'Draw a colorful butterfly'),
    DailyChallenge('🚗', 'Draw a car on a road'),
    DailyChallenge('🌳', 'Draw a big tree with birds'),
  ];

  static DailyChallenge today() {
    final now = DateTime.now();
    final dayNumber = DateTime(now.year, now.month, now.day)
        .difference(DateTime(2024, 1, 1))
        .inDays;
    return _all[dayNumber % _all.length];
  }
}
