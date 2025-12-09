import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'auth/login_page.dart';
import 'auth/signup_page.dart';
import 'pages/home_page.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'services/auth_service.dart';
import 'pages/create_post_page.dart';
import 'services/websocket_service.dart';
import 'dart:async'; // Import for StreamSubscription

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  StreamSubscription<AuthState>? _authStateSubscription;

  @override
  void initState() {
    super.initState();
    _authStateSubscription = ref
        .read(authServiceProvider)
        .authStateChanges
        .skipWhile((value) => value == null)
        .listen((authState) {
          final websocketService = ref.read(websocketServiceProvider);
          if (authState.event == AuthChangeEvent.signedIn) {
            websocketService.connect();
          } else if (authState.event == AuthChangeEvent.signedOut) {
            websocketService.disconnect();
          }
        });
  }

  @override
  void dispose() {
    _authStateSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authService = ref.watch(authServiceProvider);

    return MaterialApp(
      title: 'KatsuFeed',
      theme: ThemeData(
        primarySwatch: Colors.blueGrey,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) {
          return StreamBuilder<AuthState>(
            stream: authService.authStateChanges,
            builder: (context, snapshot) {
              final session = snapshot.data?.session ?? authService.currentSession;
              if (session != null) {
                return const HomePage();
              }
              return const LoginPage();
            },
          );
        },
        '/login': (context) => const LoginPage(),
        '/signup': (context) => const SignupPage(),
        '/create-post': (context) => const CreatePostPage(),
        // TODO: Add other routes as needed
      },
    );
  }
}
