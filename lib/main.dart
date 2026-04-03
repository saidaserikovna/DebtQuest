import 'dart:async';

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'providers/game_provider.dart';
import 'settings/app_settings_provider.dart';
import 'settings/app_text.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/splash_screen.dart';
import 'services/notification_service.dart';
import 'utils/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  Object? firebaseInitializationError;

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await NotificationService.instance.initialize();
  } catch (error, stackTrace) {
    firebaseInitializationError = error;
    debugPrint('Firebase initialization failed: $error');
    debugPrintStack(
      stackTrace: stackTrace,
      label: 'while initializing Firebase in main()',
    );
  }

  runApp(
      DebtQuestApp(firebaseInitializationError: firebaseInitializationError));
}

class DebtQuestApp extends StatelessWidget {
  const DebtQuestApp({super.key, this.firebaseInitializationError});

  final Object? firebaseInitializationError;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => GameProvider()),
        ChangeNotifierProvider(create: (_) => AppSettingsProvider()),
      ],
      child: Consumer<AppSettingsProvider>(
        builder: (context, settings, _) => MaterialApp(
          title: 'DebtQuest',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.darkTheme,
          locale: Locale(settings.language.code),
          supportedLocales: const [
            Locale('en'),
            Locale('ru'),
          ],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: firebaseInitializationError == null
              ? const BootFlow()
              : FirebaseSetupScreen(
                  errorMessage: firebaseInitializationError.toString(),
                ),
        ),
      ),
    );
  }
}

class BootFlow extends StatefulWidget {
  const BootFlow({super.key});

  @override
  State<BootFlow> createState() => _BootFlowState();
}

class _BootFlowState extends State<BootFlow> {
  bool _showAuthGate = false;

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 1600), () {
      if (!mounted) return;
      setState(() => _showAuthGate = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 500),
      child: _showAuthGate
          ? const AuthGate()
          : const SplashScreen(status: 'Booting today\'s run...'),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SplashScreen(status: 'Syncing your player profile...');
        }
        if (snapshot.hasData && snapshot.data != null) {
          return AuthenticatedHome(user: snapshot.data!);
        }
        return const SignedOutHome();
      },
    );
  }
}

class AuthenticatedHome extends StatefulWidget {
  const AuthenticatedHome({super.key, required this.user});

  final User user;

  @override
  State<AuthenticatedHome> createState() => _AuthenticatedHomeState();
}

class _AuthenticatedHomeState extends State<AuthenticatedHome> {
  @override
  void initState() {
    super.initState();
    _initialize();
  }

  @override
  void didUpdateWidget(covariant AuthenticatedHome oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.user.uid != widget.user.uid ||
        oldWidget.user.email != widget.user.email) {
      _initialize();
    }
  }

  void _initialize() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(NotificationService.instance.syncForUser(widget.user.uid));
      context.read<GameProvider>().initializeSession(
            widget.user.uid,
            widget.user.email ?? '',
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    return const HomeScreen();
  }
}

class SignedOutHome extends StatefulWidget {
  const SignedOutHome({super.key});

  @override
  State<SignedOutHome> createState() => _SignedOutHomeState();
}

class _SignedOutHomeState extends State<SignedOutHome> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<GameProvider>().clearSession();
    });
  }

  @override
  Widget build(BuildContext context) {
    return const LoginScreen();
  }
}

class FirebaseSetupScreen extends StatelessWidget {
  const FirebaseSetupScreen({super.key, required this.errorMessage});

  final String errorMessage;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: MediaQuery.of(context).size.height - 48,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.settings_rounded,
                      size: 64,
                      color: Colors.amber,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      context.tr('Firebase setup is incomplete'),
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      context.tr(
                        'The app now builds on Android, but authentication and Firestore cannot start until Firebase is configured for this project.',
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      context.tr('Add these files from your Firebase project:'),
                    ),
                    const SizedBox(height: 8),
                    const Text('• android/app/google-services.json'),
                    const Text('• ios/Runner/GoogleService-Info.plist'),
                    const SizedBox(height: 16),
                    Text(
                      context.tr(
                        'Or run flutterfire configure and initialize Firebase with generated options.',
                      ),
                    ),
                    const SizedBox(height: 20),
                    SelectableText(
                      '${context.tr('Current error:')}\n$errorMessage',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
