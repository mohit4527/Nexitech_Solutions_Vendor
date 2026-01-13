/// Main entry point for FIXS Vendor (Salon) App
///
/// Professional salon booking management application built with Flutter
/// and Riverpod for state management, featuring complete vendor workflow

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'firebase_options.dart';
import 'src/core/themes.dart';
import 'src/routes/app_router.dart';
import 'src/services/fcm_service.dart';

void main() async {
  // Ensure Flutter bindings are initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print('✅ [FIREBASE] Firebase initialized successfully');

    // Initialize FCM Service
    final fcmService = FcmService();
    await fcmService.initialize();
  } catch (e) {
    print('❌ [FIREBASE] Error initializing Firebase: $e');
  }

  // TODO: Initialize crash reporting
  // TODO: Initialize analytics

  runApp(
    const ProviderScope(
      child: FixsVendorApp(),
    ),
  );
}

/// Root application widget
class FixsVendorApp extends ConsumerWidget {
  const FixsVendorApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch router but don't rebuild on every auth change
    final router = ref.read(appRouterProvider);

    return MaterialApp.router(
      // App Configuration
      title: 'FIXS Vendor - Salon Management',
      debugShowCheckedModeBanner: false,

      // Routing
      routerConfig: router,

      // Theming - Force light theme for red and white design
      theme: AppThemes.lightTheme,
      themeMode: ThemeMode.light, // Pure red and white theme only

      // Localization
      // TODO: Add localization support
      // localizationsDelegates: AppLocalizations.localizationsDelegates,
      // supportedLocales: AppLocalizations.supportedLocales,

      // Builder for global overlays
      builder: (context, child) {
        return MediaQuery(
          // Prevent font scaling beyond reasonable limits
          data: MediaQuery.of(context).copyWith(
            textScaleFactor:
                MediaQuery.of(context).textScaleFactor.clamp(0.8, 1.3),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
