import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'core/theme/app_theme.dart';
import 'core/constants/app_constants.dart';
import 'core/services/local_storage_service.dart';
import 'core/router/app_router.dart';
import 'features/notifications/data/services/local_notification_service.dart';
import 'features/notifications/data/services/fcm_service.dart';
import 'features/notifications/data/services/meal_reminder_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  // Initialize Firebase
  await Firebase.initializeApp();

  // Initialize timezone data for notifications
  tz.initializeTimeZones();

  // Set FCM background message handler
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  // Initialize Local Storage
  await LocalStorageService.initialize();

  // Initialize notification services
  await _initializeNotificationServices();

  runApp(
    const ProviderScope(
      child: NutriTrackApp(),
    ),
  );
}

// Initialize notification services
Future<void> _initializeNotificationServices() async {
  try {
    // Initialize local notifications
    final localService = LocalNotificationService();
    await localService.initialize();

    // Initialize FCM
    final fcmService = FCMService();
    await fcmService.initialize();

    // Initialize and start meal reminder service
    final mealReminderService = MealReminderService();
    await mealReminderService.start();
  } catch (e) {
    // Silent fail
  }
}

// Background message handler (must be top-level function)
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

class NutriTrackApp extends ConsumerWidget {
  const NutriTrackApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(goRouterProvider);

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      routerConfig: router,
    );
  }
}
