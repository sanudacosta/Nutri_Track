import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/services/local_storage_service.dart';
import '../../../shared/providers/auth_providers.dart';
import '../../../shared/presentation/providers/user_provider.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateAfterDelay();
  }

  Future<void> _navigateAfterDelay() async {
    // Wait for 2 seconds to show splash
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    // Check auth state
    final authState = await ref.read(authStateChangesProvider.future);
    final isOnboarded = LocalStorageService.getBool(
          AppConstants.isOnboardedKey,
        ) ?? false;

    if (!mounted) return;

    // Navigate based on state
    if (authState != null) {
      // User is logged in - check if profile setup is complete
      final userRepository = ref.read(userRepositoryProvider);
      final userProfile = await userRepository.getUserProfile(authState.uid);
      
      if (!mounted) return;
      
      if (userProfile != null && userProfile.onboardingCompleted) {
        // Setup complete, go to home
        context.go('/home');
      } else {
        // Need to complete setup
        context.go('/setup');
      }
    } else if (!isOnboarded) {
      // First time user, show onboarding
      context.go('/onboarding');
    } else {
      // Returning user, show login
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.primaryGradient,
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // App Logo/Icon
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppConstants.radiusXXL),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.restaurant_menu,
                  size: 60,
                  color: AppTheme.primaryColor,
                ),
              )
                  .animate()
                  .scale(
                    duration: AppConstants.longDuration,
                    curve: Curves.easeOutBack,
                  )
                  .fadeIn(),
              
              const SizedBox(height: AppConstants.paddingXL),
              
              // App Name
              Text(
                AppConstants.appName,
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
              )
                  .animate()
                  .fadeIn(delay: 200.ms, duration: AppConstants.mediumDuration)
                  .slideY(begin: 0.3, end: 0),
              
              const SizedBox(height: AppConstants.paddingSM),
              
              // Tagline
              Text(
                'Track. Plan. Achieve.',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.white.withOpacity(0.9),
                      fontWeight: FontWeight.w300,
                    ),
              )
                  .animate()
                  .fadeIn(delay: 400.ms, duration: AppConstants.mediumDuration)
                  .slideY(begin: 0.3, end: 0),
              
              const SizedBox(height: AppConstants.paddingXL * 2),
              
              // Loading indicator
              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              )
                  .animate()
                  .fadeIn(delay: 600.ms, duration: AppConstants.mediumDuration),
            ],
          ),
        ),
      ),
    );
  }
}
