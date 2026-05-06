import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'services/auth_service.dart';
import 'theme/app_theme.dart';
import 'screens/landing_screen.dart';
import 'screens/app_shell.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState(),
      child: const BarangayPortalApp(),
    ),
  );
}

class BarangayPortalApp extends StatelessWidget {
  const BarangayPortalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DMPDP',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const _AuthGate(),
    );
  }
}

// ── Auth Gate — listens to Firebase auth stream ──────────────
class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: AuthService.authStateChanges,
      builder: (context, snapshot) {
        // Loading
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: AppColors.navy,
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('BPS', style: TextStyle(fontSize: 36, fontWeight: FontWeight.w900, color: AppColors.gold2)),
                  SizedBox(height: 16),
                  CircularProgressIndicator(color: AppColors.gold2, strokeWidth: 2),
                ],
              ),
            ),
          );
        }

        final user = snapshot.data;

        // Not logged in
        if (user == null) return const LandingScreen();

        // Logged in — load user profile then show shell
        return _ProfileLoader(uid: user.uid);
      },
    );
  }
}

// ── Profile Loader — fetches Firestore user before rendering shell ──
class _ProfileLoader extends StatelessWidget {
  final String uid;
  const _ProfileLoader({super.key, required this.uid});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    // If profile not loaded yet, load it
    if (!appState.isLoggedIn) {
      appState.loadUser(uid);
      return const Scaffold(
        backgroundColor: AppColors.slate,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return const AppShell();
  }
}
