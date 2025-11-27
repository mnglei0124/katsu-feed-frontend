enum EnvKey {
  supabaseUrl,
  supabaseAnonKey,
  backendUrl,
}

extension EnvKeyExtension on EnvKey {
  String get value {
    switch (this) {
      case EnvKey.supabaseUrl:
        return 'SUPABASE_URL';
      case EnvKey.supabaseAnonKey:
        return 'SUPABASE_ANON_KEY';
      case EnvKey.backendUrl:
        return 'BACKEND_URL';
    }
  }
}
