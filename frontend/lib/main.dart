import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:frontend/screens/app_startup_screen.dart';
import 'package:frontend/viewModels/auth_state.dart';
import 'package:frontend/viewModels/general_state.dart';
import 'package:frontend/viewModels/user_state.dart';
import 'package:provider/provider.dart';
import 'generated/l10n.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() async {
  // CRITICAL: Initialize Flutter binding before anything else
  // This is required for native plugins to work properly on iOS
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables
  await dotenv.load(fileName: ".env");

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
    if (kReleaseMode) {
      // In release mode, you might want to log to a crash reporting service
    }
  };

  // Catch errors from async operations
  PlatformDispatcher.instance.onError = (error, stack) {
    if (kDebugMode) {
      print('Platform Error: $error');
      print('Stack: $stack');
    }
    return true;
  };

  // Wrap app in error boundary
  runZonedGuarded(
    () {
      runApp(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => GeneralState()),
            ChangeNotifierProvider(create: (_) => AuthState()),
            ChangeNotifierProvider(create: (_) => UserState()),

            // Add more providers here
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

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<GeneralState>(
      builder: (context, state, child) {
        return MaterialApp(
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
