import 'package:flutter/material.dart';
import '../app_state.dart';
import '../models.dart';
import '../services/db_service.dart';
import 'login_page.dart';
import 'settings_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  static const avatars = ['🦊', '🐼', '🦁', '🐸', '🐵', '🦄', '🐙', '🐯', '🐰', '🐧'];

  void _snack(BuildContext c, String t) {
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(t)));
  }

  Future<void> _pickAvatar(BuildContext context) async {
    final pick = await showModalBottomSheet<String>(
      context: context,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Choose your avatar',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 14),
            Wrap(
              spacing: 14,
              runSpacing: 14,
              children: avatars
                  .map((a) => GestureDetector(
                        onTap: () => Navigator.pop(context, a),
                        child: Text(a, style: const TextStyle(fontSize: 40)),
                      ))
                  .toList(),
            ),
          ],
        ),
      ),
    );
    if (pick != null) await DbService.updateAvatar(pick);
  }

  Future<void> _editName(BuildContext context) async {
    final ctrl = TextEditingController(text: AppState.userName.value);
    final name = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Change name'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(context, ctrl.text.trim()),
              child: const Text('Save')),
        ],
      ),
    );
    ctrl.dispose();
    if (name != null && name.isNotEmpty) {
      await DbService.updateName(name);
    }
  }

  Future<void> _changePassword(BuildContext context) async {
    final ctrl = TextEditingController();
    final pass = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Change password'),
        content: TextField(
          controller: ctrl,
          obscureText: true,
          autofocus: true,
          decoration: const InputDecoration(
              labelText: 'New password (min 6)', border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(context, ctrl.text),
              child: const Text('Update')),
        ],
      ),
    );
    ctrl.dispose();
    if (pass == null) return;
    if (pass.length < 6) {
      if (context.mounted) _snack(context, 'Password must be 6+ characters');
      return;
    }
    try {
      await DbService.changePassword(pass);
      if (context.mounted) _snack(context, 'Password updated ✅');
    } catch (e) {
      if (context.mounted) _snack(context, 'Could not update password');
    }
  }

  Future<void> _logout(BuildContext context) async {
    await DbService.signOut();
    if (!context.mounted) return;
    Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (r) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Profile')),
      body: ListenableBuilder(
        listenable: Listenable.merge([
          AppState.userName,
          AppState.avatar,
          AppState.stars,
          AppState.gallery,
          AppState.activities,
        ]),
        builder: (context, _) {
          final name = AppState.userName.value;
          final stars = AppState.stars.value;
          final recent = AppState.activities.value.take(8).toList();
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Center(
                child: GestureDetector(
                  onTap: () => _pickAvatar(context),
                  child: Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      CircleAvatar(
                        radius: 52,
                        child: Text(AppState.avatar.value,
                            style: const TextStyle(fontSize: 54)),
                      ),
                      const CircleAvatar(
                        radius: 16,
                        child: Icon(Icons.edit, size: 16),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: Text(name,
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.bold)),
              ),
              Center(
                child: Text(
                  DbService.loggedIn ? DbService.email : 'Guest (not saved)',
                  style: const TextStyle(color: Colors.grey),
                ),
              ),
              const SizedBox(height: 20),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Text('🎖️', style: TextStyle(fontSize: 26)),
                      title: Text('Level ${AppState.levelOf(stars)}'),
                    ),
                    ListTile(
                      leading: const Text('⭐', style: TextStyle(fontSize: 26)),
                      title: Text('$stars stars'),
                    ),
                    ListTile(
                      leading: const Text('🖼️', style: TextStyle(fontSize: 26)),
                      title: Text('${AppState.gallery.value.length} drawings'),
                    ),
                    ListTile(
                      leading: const Text('🔥', style: TextStyle(fontSize: 26)),
                      title: Text('${AppState.streak()} day streak'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Text('Recent Activity',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              if (recent.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: Text('Nothing yet. Go draw something! 🎨'),
                ),
              for (final a in recent)
                ListTile(
                  dense: true,
                  leading: Text(a.emoji, style: const TextStyle(fontSize: 24)),
                  title: Text(a.detail.isEmpty ? a.type : a.detail),
                  subtitle: Text(timeAgo(a.date)),
                  trailing: Text('+${a.stars} ⭐'),
                ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.edit),
                title: const Text('Change name'),
                onTap: () => _editName(context),
              ),
              if (DbService.loggedIn)
                ListTile(
                  leading: const Icon(Icons.lock_reset),
                  title: const Text('Change password'),
                  onTap: () => _changePassword(context),
                ),
              ListTile(
                leading: const Icon(Icons.settings),
                title: const Text('Settings'),
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const SettingsPage())),
              ),
              ListTile(
                leading: const Icon(Icons.logout),
                title: Text(DbService.loggedIn ? 'Logout' : 'Back to Login'),
                onTap: () => _logout(context),
              ),
            ],
          );
        },
      ),
    );
  }
}
