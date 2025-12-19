import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/local_storage_service.dart';
import '../constants/app_constants.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/onboarding_screen.dart';
import '../../features/auth/presentation/screens/user_setup_screen.dart';
import '../../features/main/presentation/screens/main_scaffold.dart';
import '../../features/nutrition/presentation/screens/add_food_screen.dart';
import '../../features/progress/presentation/screens/log_weight_screen.dart';
import '../../features/meal_planning/presentation/screens/add_meal_screen.dart';
import '../../features/profile/presentation/screens/edit_profile_screen.dart';
import '../../features/profile/presentation/screens/notifications_screen.dart';
import '../../features/profile/presentation/screens/privacy_security_screen.dart';
import '../../features/profile/presentation/screens/help_support_screen.dart';
import '../../features/nutrition/presentation/screens/plate_screen.dart';
import '../../features/shared/presentation/providers/user_provider.dart';
import '../../features/meal_plans/presentation/screens/meal_plan_categories_screen.dart';
import '../../features/meal_plans/presentation/screens/meal_plan_templates_screen.dart';
import '../../features/meal_plans/presentation/screens/meal_plan_preview_screen.dart';
import '../../features/admin/presentation/screens/admin_scaffold.dart';

final goRouterProvider = Provider<GoRouter>((ref) {
  // Create a notifier for auth state changes
  final notifier = _AuthStateNotifier();
  
  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: notifier,
    redirect: (context, state) async {
      final path = state.matchedLocation;
      
      // Always allow splash on first load
      if (path == '/splash' || path == '/') {
        return null;
      }

      // Get auth state directly from Firebase (synchronous)
      final user = FirebaseAuth.instance.currentUser;
      
      // Check if admin
      final isAdmin = user?.email == 'admin@nutritrack.com';
      final isOnAdmin = path.startsWith('/admin');
      
      // Get onboarding status
      final isOnboarded = LocalStorageService.getBool(
            AppConstants.isOnboardedKey,
          ) ?? false;

      final isLoggedIn = user != null;
      final isOnAuth = path == '/login' || path == '/register';
      final isOnOnboarding = path == '/onboarding';
      final isOnSetup = path == '/setup';
      
      // If trying to access admin but not admin, redirect
      if (isOnAdmin && !isAdmin) {
        return '/home';
      }
      
      // If admin, allow admin access and skip setup
      if (isAdmin && isLoggedIn) {
        if (isOnAuth || isOnOnboarding || isOnSetup) {
          return '/admin';
        }
        if (isOnAdmin || path == '/home') {
          return null;
        }
      }
      
      // If not logged in
      if (!isLoggedIn) {
        // If not onboarded and not already on onboarding, show onboarding
        if (!isOnboarded && !isOnOnboarding) {
          return '/onboarding';
        }
        // If on auth screens or onboarding, allow
        if (isOnAuth || isOnOnboarding) {
          return null;
        }
        // Otherwise go to login
        return '/login';
      }
      
      // User is logged in - check if setup is complete
      // Use the stream value if available, otherwise fetch directly
      final userProfileAsync = ref.read(userProfileStreamProvider);
      final userProfile = userProfileAsync.valueOrNull;
      
      // If profile data is loading, let the navigation proceed
      // The splash screen already handles the initial routing
      if (userProfileAsync.isLoading) {
        return null;
      }
      
      final needsSetup = userProfile == null || !userProfile.onboardingCompleted;
      
      // If user needs to complete setup
      if (needsSetup) {
        if (isOnSetup) {
          return null; // Already on setup
        }
        return '/setup';
      }
      
      // User is logged in and setup is complete
      // Don't allow auth screens or setup when complete
      if (isOnAuth || isOnOnboarding || isOnSetup) {
        return '/home';
      }
      
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        redirect: (context, state) => '/splash',
      ),
      GoRoute(
        path: '/splash',
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        name: 'onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/setup',
        name: 'setup',
        builder: (context, state) => const UserSetupScreen(),
      ),
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (context, state) => const MainScaffold(),
      ),
      GoRoute(
        path: '/add-food',
        name: 'add-food',
        builder: (context, state) => const AddFoodScreen(),
      ),
      GoRoute(
        path: '/log-weight',
        name: 'log-weight',
        builder: (context, state) => const LogWeightScreen(),
      ),
      GoRoute(
        path: '/add-meal',
        name: 'add-meal',
        builder: (context, state) => const AddMealScreen(),
      ),
      GoRoute(
        path: '/plate',
        name: 'plate',
        builder: (context, state) => const PlateScreen(),
      ),
      GoRoute(
        path: '/edit-profile/:section',
        name: 'edit-profile',
        builder: (context, state) {
          final section = state.pathParameters['section'] ?? 'personal';
          return EditProfileScreen(section: section);
        },
      ),
      GoRoute(
        path: '/notifications',
        name: 'notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/privacy-security',
        name: 'privacy-security',
        builder: (context, state) => const PrivacySecurityScreen(),
      ),
      GoRoute(
        path: '/help-support',
        name: 'help-support',
        builder: (context, state) => const HelpSupportScreen(),
      ),
      GoRoute(
        path: '/meal-plan-categories',
        name: 'meal-plan-categories',
        builder: (context, state) => const MealPlanCategoriesScreen(),
      ),
      GoRoute(
        path: '/meal-plan-templates/:categoryId',
        name: 'meal-plan-templates',
        builder: (context, state) {
          final categoryId = state.pathParameters['categoryId'] ?? 'maintain_weight';
          return MealPlanTemplatesScreen(categoryId: categoryId);
        },
      ),
      GoRoute(
        path: '/meal-plan-preview/:templateId',
        name: 'meal-plan-preview',
        builder: (context, state) {
          final templateId = state.pathParameters['templateId'] ?? '';
          return MealPlanPreviewScreen(templateId: templateId);
        },
      ),
      // Admin Routes
      GoRoute(
        path: '/admin',
        name: 'admin',
        builder: (context, state) => const AdminScaffold(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 16),
            Text('Error: ${state.error}'),
          ],
        ),
      ),
    ),
  );
});

class AppRouter {
  static GoRouter get router => throw UnimplementedError(
        'Use goRouterProvider instead',
      );
}

// Notifier to make GoRouter reactive to auth state changes
class _AuthStateNotifier extends ChangeNotifier {
  _AuthStateNotifier() {
    // Subscribe directly to Firebase auth state changes
    _subscription = FirebaseAuth.instance.authStateChanges().listen((_) {
      notifyListeners();
    });
  }

  late final StreamSubscription _subscription;
  
  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
