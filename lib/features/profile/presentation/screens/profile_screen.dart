import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../shared/providers/auth_providers.dart';
import '../../../shared/presentation/providers/user_provider.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateChangesProvider);
    final userProfile = ref.watch(userProfileStreamProvider);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.grey.shade50,
        body: authState.when(
          data: (user) {
            final profile = userProfile.valueOrNull;
            final userName = profile?.displayName ?? user?.displayName ?? 'User';
            final email = user?.email ?? '';
            return _buildProfile(context, ref, userName, email, profile);
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, __) => const Center(child: Text('Error loading profile')),
        ),
      ),
    );
  }

  Widget _buildProfile(BuildContext context, WidgetRef ref, String userName, String email, dynamic profile) {
    final topPadding = MediaQuery.of(context).padding.top;
    
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        // Profile Header
        SliverToBoxAdapter(
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(32),
                bottomRight: Radius.circular(32),
              ),
            ),
            padding: EdgeInsets.fromLTRB(20, topPadding + 16, 20, 24),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Your account',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                          ),
                        ).animate().fadeIn().slideX(begin: -0.2, end: 0),
                        const SizedBox(height: 4),
                        Text(
                          'Profile',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ).animate().fadeIn(delay: 100.ms).slideX(begin: -0.2, end: 0),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.settings_outlined,
                        color: Colors.white,
                        size: 24,
                      ),
                    ).animate().fadeIn(delay: 200.ms).scale(),
                  ],
                ),
                const SizedBox(height: 24),
                CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.white,
                  child: Text(
                    userName[0].toUpperCase(),
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                          color: AppTheme.primaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ).animate().scale(duration: AppConstants.mediumDuration),
                const SizedBox(height: AppConstants.paddingMD),
                Text(
                  userName,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                ).animate().fadeIn(delay: 100.ms),
                const SizedBox(height: 4),
                Text(
                  email,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white70,
                      ),
                ).animate().fadeIn(delay: 200.ms),
                const SizedBox(height: AppConstants.paddingLG),
                
                // Stats Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildStatBadge(context, '25', 'Days Active'),
                    Container(width: 1, height: 40, color: Colors.white30),
                    _buildStatBadge(context, '12', 'Achievements'),
                    Container(width: 1, height: 40, color: Colors.white30),
                    _buildStatBadge(context, '89%', 'Goal Rate'),
                  ],
                ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.2, end: 0),
                const SizedBox(height: AppConstants.paddingMD),
              ],
            ),
          ),
        ),

        // Settings Section
        SliverPadding(
          padding: const EdgeInsets.all(AppConstants.paddingLG),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Profile Settings',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade800,
                      ),
                ).animate().fadeIn(delay: 400.ms),
                const SizedBox(height: AppConstants.paddingMD),
                _buildSettingCard(
                  context,
                  'Personal Information',
                  'Update your profile details',
                  Icons.person_outline,
                  0,
                  onTap: () => context.push('/edit-profile/personal'),
                ),
                const SizedBox(height: AppConstants.paddingSM),
                _buildSettingCard(
                  context,
                  'Goals & Targets',
                  'Manage your fitness goals',
                  Icons.flag_outlined,
                  100,
                  onTap: () => context.push('/edit-profile/goals'),
                ),
                const SizedBox(height: AppConstants.paddingSM),
                _buildSettingCard(
                  context,
                  'Dietary Preferences',
                  'Set your food preferences',
                  Icons.restaurant_menu,
                  200,
                  onTap: () => context.push('/edit-profile/preferences'),
                ),
                const SizedBox(height: AppConstants.paddingLG),
                
                Text(
                  'App Settings',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade800,
                      ),
                ).animate().fadeIn(delay: 700.ms),
                const SizedBox(height: AppConstants.paddingMD),
                _buildSettingCard(
                  context,
                  'Notifications',
                  'Manage notification preferences',
                  Icons.notifications_outlined,
                  300,
                  onTap: () => context.push('/notifications'),
                ),

                const SizedBox(height: AppConstants.paddingSM),
                _buildSettingCard(
                  context,
                  'Privacy & Security',
                  'Control your privacy settings',
                  Icons.lock_outline,
                  400,
                  onTap: () => context.push('/privacy-security'),
                ),
                const SizedBox(height: AppConstants.paddingSM),
                _buildSettingCard(
                  context,
                  'Help & Support',
                  'Get help and contact support',
                  Icons.help_outline,
                  500,
                  onTap: () => context.push('/help-support'),
                ),
                const SizedBox(height: AppConstants.paddingLG),
                
                // Logout Button
                Container(
                  width: double.infinity,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.red.shade400, Colors.red.shade600],
                    ),
                    borderRadius: BorderRadius.circular(AppConstants.radiusMD),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.red.withOpacity(0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        _showLogoutDialog(context, ref);
                      },
                      borderRadius: BorderRadius.circular(AppConstants.radiusMD),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.logout, color: Colors.white),
                          const SizedBox(width: AppConstants.paddingSM),
                          Text(
                            'Logout',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ).animate().fadeIn(delay: 1000.ms).slideY(begin: 0.2, end: 0),
                const SizedBox(height: AppConstants.paddingLG),
                
                // App Version
                Center(
                  child: Text(
                    'Version 1.0.0',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey,
                        ),
                  ),
                ).animate().fadeIn(delay: 1100.ms),
                const SizedBox(height: AppConstants.paddingLG),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatBadge(BuildContext context, String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.white70,
              ),
        ),
      ],
    );
  }

  Widget _buildSettingCard(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    int delayMs, {
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppConstants.paddingMD),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppConstants.radiusMD),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: AppTheme.primaryColor, size: 24),
            ),
            const SizedBox(width: AppConstants.paddingMD),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade800,
                        ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
          ],
        ),
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: 500 + delayMs)).slideX(begin: 0.2, end: 0);
  }

  void _showLogoutDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text('Are you sure you want to logout?'),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusMD),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                ref.read(authControllerProvider.notifier).signOut();
              },
              style: TextButton.styleFrom(
                foregroundColor: Colors.red,
              ),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );
  }
}
