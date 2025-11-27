import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:frontend/utils/env_key.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: ".env");

  // TODO: Replace with your actual Supabase URL and Anon Key
  await Supabase.initialize(
    url: dotenv.env[EnvKey.supabaseUrl.value]!,
    anonKey: dotenv.env[EnvKey.supabaseAnonKey.value]!,
  );

  runApp(const ProviderScope(child: MyApp()));
}
