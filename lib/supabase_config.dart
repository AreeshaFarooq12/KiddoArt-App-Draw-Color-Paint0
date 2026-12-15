/// Supabase dashboard > Project Settings > API se in dono values ko copy karo.
class SupabaseConfig {
  static const String url = 'https://jndwcawrmyjoucgvisrb.supabase.co';
  static const String anonKey = 'sb_publishable_dYREF4ID4N_krH343TZ9OQ_EzW_xBLq';

  static bool get isConfigured =>
      !url.contains('YOUR-PROJECT-ID') && !anonKey.startsWith('YOUR-');
}
