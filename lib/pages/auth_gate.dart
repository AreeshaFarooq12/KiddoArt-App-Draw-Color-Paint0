import 'package:flutter/material.dart';
import '../services/db_service.dart';
import 'login_page.dart';
import 'main_shell.dart';

/// App khulte hi check karta hai ke user pehle se login hai ya nahi.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});
  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late Future<void> _future = _init();

  Future<void> _init() async {
    if (DbService.loggedIn) {
      await DbService.loadAll();
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (snap.hasError) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('😕', style: TextStyle(fontSize: 56)),
                    const SizedBox(height: 8),
                    const Text('Could not load your data.\nCheck your internet.',
                        textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => setState(() => _future = _init()),
                      child: const Text('Try again'),
                    ),
                    TextButton(
                      onPressed: () async {
                        await DbService.signOut();
                        setState(() => _future = _init());
                      },
                      child: const Text('Logout'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        return DbService.loggedIn ? const MainShell() : const LoginPage();
      },
    );
  }
}
