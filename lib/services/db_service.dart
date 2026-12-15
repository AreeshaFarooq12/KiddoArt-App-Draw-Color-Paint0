import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../app_state.dart';
import '../badges.dart';
import '../models.dart';

/// Supabase ke saath saari baat-cheet yahin hoti hai.
/// Guest user (login nahi) ke liye sab kuch sirf memory mein chalta hai.
class DbService {
  static SupabaseClient get _db => Supabase.instance.client;

  static User? get user => _db.auth.currentUser;
  static bool get loggedIn => user != null;
  static String get email => user?.email ?? '';

  // ------------------------------------------------------------ AUTH

  static Future<AuthResponse> signUp(
      String name, String email, String password) {
    return _db.auth.signUp(
      email: email,
      password: password,
      data: {'name': name},
    );
  }

  static Future<AuthResponse> signIn(String email, String password) {
    return _db.auth.signInWithPassword(email: email, password: password);
  }

  static Future<void> sendPasswordReset(String email) {
    return _db.auth.resetPasswordForEmail(email);
  }

  static Future<void> changePassword(String newPassword) async {
    await _db.auth.updateUser(UserAttributes(password: newPassword));
  }

  static Future<void> signOut() async {
    if (loggedIn) {
      await _db.auth.signOut();
    }
    AppState.reset();
  }

  // ------------------------------------------------------------ LOAD

  /// Login ke baad profile, drawings, activities, badges, notifications download karta hai.
  static Future<void> loadAll() async {
    final u = user;
    if (u == null) return;

    Map<String, dynamic>? p =
        await _db.from('profiles').select().eq('id', u.id).maybeSingle();

    if (p == null) {
      // Trigger na chala ho to khud bana do.
      final name = (u.userMetadata?['name'] as String?) ??
          (u.email ?? 'Little Artist').split('@').first;
      await _db.from('profiles').upsert({'id': u.id, 'name': name});
      p = await _db.from('profiles').select().eq('id', u.id).maybeSingle();
    }
    if (p != null) _applyProfile(p);

    await loadDrawings();
    await loadActivities();
    await loadBadges();
    await loadNotifications();
  }

  static void _applyProfile(Map<String, dynamic> p) {
    AppState.userName.value = (p['name'] as String?) ?? 'Little Artist';
    AppState.avatar.value = (p['avatar'] as String?) ?? '🦊';
    AppState.stars.value = (p['stars'] as num?)?.toInt() ?? 0;
    AppState.themeMode.value =
        p['theme_mode'] == 'dark' ? ThemeMode.dark : ThemeMode.light;
    final idx = (p['seed_index'] as num?)?.toInt() ?? 0;
    AppState.seed.value =
        AppState.seeds[idx.clamp(0, AppState.seeds.length - 1)];
    AppState.sound = (p['sound'] as bool?) ?? true;
    AppState.music = (p['music'] as bool?) ?? true;
    AppState.notifications = (p['notifications'] as bool?) ?? true;
  }

  static Future<void> loadDrawings() async {
    final u = user;
    if (u == null) return;
    final rows = await _db
        .from('drawings')
        .select()
        .eq('user_id', u.id)
        .order('created_at', ascending: false);
    AppState.gallery.value = (rows as List)
        .map((r) => SavedDrawing.fromRow(Map<String, dynamic>.from(r as Map)))
        .toList();
  }

  static Future<void> loadActivities() async {
    final u = user;
    if (u == null) return;
    final rows = await _db
        .from('activities')
        .select()
        .eq('user_id', u.id)
        .order('created_at', ascending: false)
        .limit(300);
    AppState.activities.value = (rows as List)
        .map((r) => Activity.fromRow(Map<String, dynamic>.from(r as Map)))
        .toList();
  }

  static Future<void> loadBadges() async {
    final u = user;
    if (u == null) return;
    final rows =
        await _db.from('achievements').select('badge_key').eq('user_id', u.id);
    AppState.unlocked.value =
        (rows as List).map((r) => (r as Map)['badge_key'] as String).toSet();
  }

  static Future<void> loadNotifications() async {
    final u = user;
    if (u == null) return;
    final rows = await _db
        .from('notifications')
        .select()
        .eq('user_id', u.id)
        .order('created_at', ascending: false)
        .limit(60);
    AppState.inbox.value = (rows as List)
        .map((r) =>
            AppNotification.fromRow(Map<String, dynamic>.from(r as Map)))
        .toList();
  }

  // ------------------------------------------------------------ DRAWINGS

  /// Drawing save karta hai, activity log karta hai (+stars) aur badges check karta hai.
  static Future<void> saveDrawing(
      String title, List<Stroke> strokes, Size canvas,
      {bool challenge = false}) async {
    SavedDrawing saved;
    final u = user;
    if (u != null) {
      final row = await _db
          .from('drawings')
          .insert({
            'user_id': u.id,
            'title': title,
            'strokes': strokes.map((s) => s.toJson()).toList(),
            'canvas_width': canvas.width,
            'canvas_height': canvas.height,
          })
          .select()
          .single();
      saved = SavedDrawing.fromRow(Map<String, dynamic>.from(row));
    } else {
      saved = SavedDrawing(title, strokes, canvas, DateTime.now());
    }
    AppState.gallery.value = [saved, ...AppState.gallery.value];

    final bonus = challenge && !AppState.challengeDoneToday;
    await logActivity(bonus ? 'challenge' : 'draw', title, bonus ? 30 : 10);
  }

  static Future<void> deleteDrawing(SavedDrawing d) async {
    if (loggedIn && d.id != null) {
      await _db.from('drawings').delete().eq('id', d.id!);
    }
    AppState.gallery.value =
        AppState.gallery.value.where((x) => x != d).toList();
  }

  // ------------------------------------------------------------ ACTIVITY, STARS, BADGES

  /// Ek activity record karta hai, stars deta hai, level-up/badges check karta hai.
  static Future<void> logActivity(String type, String detail, int stars) async {
    final act = Activity(type, detail, stars, DateTime.now());
    AppState.activities.value = [act, ...AppState.activities.value];

    final u = user;
    if (u != null) {
      try {
        await _db.from('activities').insert({
          'user_id': u.id,
          'type': type,
          'detail': detail,
          'stars': stars,
        });
      } catch (e) {
        debugPrint('activity insert failed: $e');
      }
    }
    await addStars(stars);
    await checkBadges();
  }

  static Future<void> addStars(int n) async {
    final before = AppState.levelOf(AppState.stars.value);
    AppState.stars.value += n;
    final after = AppState.levelOf(AppState.stars.value);
    await _updateProfile({'stars': AppState.stars.value});
    if (after > before) {
      await addNotification(
          'Level up!', 'You reached Level $after. Keep going!', '🚀');
    }
  }

  static Future<void> checkBadges() async {
    final stats = Stats.current();
    for (final b in kBadges) {
      if (AppState.unlocked.value.contains(b.key)) continue;
      if (b.value(stats) < b.goal) continue;

      AppState.unlocked.value = {...AppState.unlocked.value, b.key};
      final u = user;
      if (u != null) {
        try {
          await _db.from('achievements').upsert(
            {'user_id': u.id, 'badge_key': b.key},
            onConflict: 'user_id,badge_key',
            ignoreDuplicates: true,
          );
        } catch (e) {
          debugPrint('badge insert failed: $e');
        }
      }
      await addNotification(
          'New badge: ${b.title}', b.desc, b.emoji);
    }
  }

  // ------------------------------------------------------------ NOTIFICATIONS

  static Future<void> addNotification(
      String title, String body, String icon) async {
    if (!AppState.notifications) return;
    final n = AppNotification(title, body, icon, DateTime.now());
    final u = user;
    AppNotification shown = n;
    if (u != null) {
      try {
        final row = await _db
            .from('notifications')
            .insert({
              'user_id': u.id,
              'title': title,
              'body': body,
              'icon': icon,
            })
            .select()
            .single();
        shown = AppNotification.fromRow(Map<String, dynamic>.from(row));
      } catch (e) {
        debugPrint('notification insert failed: $e');
      }
    }
    AppState.inbox.value = [shown, ...AppState.inbox.value];
  }

  static Future<void> markAllRead() async {
    if (AppState.unreadCount == 0) return;
    for (final n in AppState.inbox.value) {
      n.read = true;
    }
    AppState.inbox.value = List.of(AppState.inbox.value);
    final u = user;
    if (u == null) return;
    try {
      await _db
          .from('notifications')
          .update({'read': true})
          .eq('user_id', u.id)
          .eq('read', false);
    } catch (e) {
      debugPrint('mark read failed: $e');
    }
  }

  static Future<void> clearNotifications() async {
    AppState.inbox.value = [];
    final u = user;
    if (u == null) return;
    try {
      await _db.from('notifications').delete().eq('user_id', u.id);
    } catch (e) {
      debugPrint('clear notifications failed: $e');
    }
  }

  // ------------------------------------------------------------ PROFILE

  static Future<void> updateName(String name) async {
    AppState.userName.value = name;
    await _updateProfile({'name': name});
  }

  static Future<void> updateAvatar(String emoji) async {
    AppState.avatar.value = emoji;
    await _updateProfile({'avatar': emoji});
  }

  static Future<void> saveSettings() {
    return _updateProfile({
      'theme_mode': AppState.themeMode.value == ThemeMode.dark ? 'dark' : 'light',
      'seed_index': AppState.seeds.indexOf(AppState.seed.value),
      'sound': AppState.sound,
      'music': AppState.music,
      'notifications': AppState.notifications,
    });
  }

  static Future<void> _updateProfile(Map<String, dynamic> data) async {
    final u = user;
    if (u == null) return; // guest
    try {
      await _db.from('profiles').update(data).eq('id', u.id);
    } catch (e) {
      debugPrint('profile update failed: $e');
    }
  }
}
