import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme.dart';
import 'providers/auth_provider.dart';
import 'screens/login_screen.dart';
import 'screens/profile_setup_screen.dart';
import 'screens/home_screen.dart';
import 'screens/camera_screen.dart';
import 'screens/analysis_screen.dart';
import 'screens/alternatives_screen.dart';


void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: KozmetikApp()));
}

class KozmetikApp extends StatelessWidget {
  const KozmetikApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kozmetik Analiz',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.coquetteTheme,
      home: const _AuthGate(),
      routes: {
        '/login': (_) => const LoginScreen(),
        '/profile-setup': (_) => const ProfileSetupScreen(),
        '/home': (_) => const HomeScreen(),
        '/camera': (_) => const CameraScreen(),
        '/analysis': (_) => const AnalysisScreen(),
        '/alternatives': (_) => const AlternativesScreen(),
      },
    );
  }
}

/// İlk açılışta token kontrol eder, giriş yapmışsa home, yoksa login'e yönlendirir.
class _AuthGate extends ConsumerStatefulWidget {
  const _AuthGate();

  @override
  ConsumerState<_AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends ConsumerState<_AuthGate> {
  @override
  void initState() {
    super.initState();
    // Token kontrolü yap
    Future.microtask(() => ref.read(authProvider.notifier).checkAuth());
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    switch (authState) {
      case AuthState.initial:
      case AuthState.loading:
        return Scaffold(
          body: Container(
            decoration: AppTheme.gradientBackground,
            child: const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: AppTheme.primaryPink),
SizedBox(height: 16),
Text('Yükleniyor...', style: TextStyle(color: AppTheme.textDarkBrown)),
                ],
              ),
            ),
          ),
        );
      case AuthState.authenticated:
        return const HomeScreen();
      case AuthState.unauthenticated:
      case AuthState.error:
        return const LoginScreen();
    }
  }
}