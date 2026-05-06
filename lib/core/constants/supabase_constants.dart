class SupabaseConstants {

  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://qsbxxilojkglzpsnarpk.supabase.co',
  );

  static const String anonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'sb_publishable_C5UJgJgffZxyfiw2OUEHqQ_w_t4-D_e',
  );
}

