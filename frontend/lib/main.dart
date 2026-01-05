import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:frontend/screens/app_startup_screen.dart';
import 'package:frontend/screens/enter_email_screen.dart';
import 'package:frontend/services/api_client.dart';
import 'package:frontend/services/token_storage.dart';
import 'package:frontend/viewModels/auth_state.dart';
import 'package:frontend/viewModels/general_state.dart';
import 'package:frontend/viewModels/user_state.dart';
import 'package:provider/provider.dart';
import 'generated/l10n.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() async {
  // Catch errors from async operations
  runZonedGuarded(
    () async {
      // CRITICAL: Initialize Flutter binding INSIDE the zone
      WidgetsFlutterBinding.ensureInitialized();
      debugPrint('App starting...');

      // Load environment variables
      try {
        await dotenv.load(fileName: ".env");
        debugPrint('✅ Environment variables loaded successfully');
        final baseUrl = dotenv.env['BASE_URL'];
        if (baseUrl != null && baseUrl.isNotEmpty) {
          debugPrint('📋 BASE_URL from .env: $baseUrl');
        } else {
          debugPrint(
            '⚠️  No BASE_URL found in .env, will use platform defaults',
          );
        }
      } catch (e) {
        debugPrint('❌ Error loading environment variables: $e');
        debugPrint(
          'Ensure .env file exists in frontend/ directory and is included in pubspec.yaml assets',
        );
      }

      debugPaintSizeEnabled = false;
      debugPaintBaselinesEnabled = false;
      debugPaintPointersEnabled = false;
      debugPaintLayerBordersEnabled = false;

      // Error handling for Flutter framework errors
      FlutterError.onError = (FlutterErrorDetails details) {
        FlutterError.presentError(details);
        if (kDebugMode) {
          print('Flutter Error: ${details.exception}');
          print('Stack trace: ${details.stack}');
        }
      };

      // Optional: handle platform errors
      PlatformDispatcher.instance.onError = (error, stack) {
        if (kDebugMode) {
          print('Platform Error: $error');
          print('Stack: $stack');
        }
        return true;
      };

      runApp(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => GeneralState()),
            ChangeNotifierProvider(create: (_) => AuthState()),
            ChangeNotifierProvider(create: (_) => UserState()),
          ],
          child: const MyApp(),
        ),
      );
    },
    (error, stack) {
      if (kDebugMode) {
        print('Uncaught error: $error');
        print('Stack: $stack');
      }
    },
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    // Set up the global unauthorized callback
    // This will be called when token refresh fails
    ApiClient().onUnauthorized = _handleUnauthorized;
  }

  Future<void> _handleUnauthorized() async {
    print('🚪 Session expired - logging out user');
    // Clear stored tokens
    await TokenStorage.clearTokens();
    // Navigate to login screen
    _navigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => EmailEntryScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GeneralState>(
      builder: (context, state, child) {
        return MaterialApp(
          navigatorKey: _navigatorKey,
          title: 'Social Impact',
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
            fontFamily: 'Outfit',
          ),
          locale: state.locale, // reactive locale from GeneralState
          localizationsDelegates: const [
            S.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: S.delegate.supportedLocales,
          debugShowCheckedModeBanner: false,
          builder: (context, child) {
            // Error boundary - catch any rendering errors
            try {
              final mediaQuery = MediaQuery.maybeOf(context);
              if (mediaQuery != null) {
                return MediaQuery(
                  data: mediaQuery.copyWith(textScaler: TextScaler.linear(1.0)),
                  child:
                      child ??
                      const Scaffold(
                        body: Center(child: CircularProgressIndicator()),
                      ),
                );
              }
              // Fallback if MediaQuery is not available
              return child ??
                  const Scaffold(
                    body: Center(child: CircularProgressIndicator()),
                  );
            } catch (e) {
              // Fallback if MediaQuery is not available - show error screen
              if (kDebugMode) {
                print('Error in builder: $e');
              }
              return Scaffold(
                body: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 48,
                        color: Colors.red,
                      ),
                      const SizedBox(height: 16),
                      Text('Initialization error: $e'),
                    ],
                  ),
                ),
              );
            }
          },
          home: StartUpScreen(), // no need to pass anything
        );
      },
    );
  }
}

