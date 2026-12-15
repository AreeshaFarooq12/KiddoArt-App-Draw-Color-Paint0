import 'package:flutter/material.dart';
import '../app_state.dart';
import '../services/db_service.dart';
import 'login_page.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  static const seeds = AppState.seeds;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          SwitchListTile(
            secondary: const Icon(Icons.volume_up),
            title: const Text('Sound'),
            value: AppState.sound,
            onChanged: (v) {
              setState(() => AppState.sound = v);
              DbService.saveSettings();
            },
          ),
          SwitchListTile(
            secondary: const Icon(Icons.music_note),
            title: const Text('Music'),
            value: AppState.music,
            onChanged: (v) {
              setState(() => AppState.music = v);
              DbService.saveSettings();
            },
          ),
          SwitchListTile(
            secondary: const Icon(Icons.notifications),
            title: const Text('Notifications'),
            value: AppState.notifications,
            onChanged: (v) {
              setState(() => AppState.notifications = v);
              DbService.saveSettings();
            },
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Text('Theme', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(
                    value: ThemeMode.light,
                    icon: Icon(Icons.wb_sunny),
                    label: Text('Light')),
                ButtonSegment(
                    value: ThemeMode.dark,
                    icon: Icon(Icons.nightlight_round),
                    label: Text('Dark')),
              ],
              selected: {AppState.themeMode.value},
              onSelectionChanged: (s) {
                AppState.themeMode.value = s.first;
                setState(() {});
                DbService.saveSettings();
              },
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 20, 16, 8),
            child: Text('App Colors', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 12,
              children: seeds.map((c) {
                final on = AppState.seed.value == c;
                return GestureDetector(
                  onTap: () {
                    AppState.seed.value = c;
                    setState(() {});
                    DbService.saveSettings();
                  },
                  child: CircleAvatar(
                    backgroundColor: c,
                    radius: 20,
                    child: on ? const Icon(Icons.check, color: Colors.white) : null,
                  ),
                );
              }).toList(),
            ),
          ),
          const Divider(height: 32),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About KiddoArt'),
            subtitle: const Text('Version 1.0.0'),
            onTap: () => showAboutDialog(
              context: context,
              applicationName: 'KiddoArt',
              applicationVersion: '1.0.0',
              children: const [Text('Little Hands, Big Imagination!')],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Logout'),
            onTap: () async {
              await DbService.signOut();
              if (!context.mounted) return;
              Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginPage()),
                (r) => false,
              );
            },
          ),
        ],
      ),
    );
  }
}
