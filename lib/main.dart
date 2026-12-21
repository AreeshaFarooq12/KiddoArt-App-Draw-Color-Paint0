import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app_state.dart';
import 'supabase_config.dart';
import 'pages/splash_page.dart';
import 'package:flutter/cupertino.dart';
/// password of project KiddoArt App= z&)F84S5a(C(@s5areesha
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (SupabaseConfig
      .isConfigured) {
    await Supabase.initialize(
      url: 'https://jndwcawrmyjoucgvisrb.supabase.co',
      anonKey: 'sb_publishable_dYREF4ID4N_krH343TZ9OQ_EzW_xBLq',
    );
  }
  runApp(const KiddoArtApp());
}

final PageTransitionsTheme _transitions = PageTransitionsTheme(
  builders: {
    TargetPlatform.android: ZoomPageTransitionsBuilder(),
    TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
    TargetPlatform.windows: ZoomPageTransitionsBuilder(),
    TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
    TargetPlatform.linux: ZoomPageTransitionsBuilder(),
  },
);

class KiddoArtApp extends StatelessWidget {
  const KiddoArtApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: AppState.themeMode,
      builder: (_, mode, __) => ValueListenableBuilder<Color>(
        valueListenable: AppState.seed,
        builder: (_, seed, __) => MaterialApp(
          title: 'KiddoArt',
          debugShowCheckedModeBanner: false,
          themeMode: mode,
          theme: ThemeData(
            useMaterial3: true,
            colorSchemeSeed: seed,
            pageTransitionsTheme: _transitions,
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            colorSchemeSeed: seed,
            brightness: Brightness.dark,
            pageTransitionsTheme: _transitions,
          ),
          home: SupabaseConfig.isConfigured
              ? const SplashPage()
              : const SetupNeededPage(),
        ),
      ),
    );
  }
}

/// Jab tak Supabase keys nahi daali, ye page dikhta hai.
class SetupNeededPage extends StatelessWidget {
  const SetupNeededPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('🔧', style: TextStyle(fontSize: 56)),
              SizedBox(height: 12),
              Text('Supabase setup baqi hai',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text(
                'lib/supabase_config.dart kholo aur apna Supabase URL aur '
                'anon key paste karo. Phir app dobara run karo.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
