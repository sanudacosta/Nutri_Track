import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../notifications/presentation/providers/notification_provider.dart';

import '../../../notifications/data/models/notification_model.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    _initializeServices();
  }

  Future<void> _initializeServices() async {
    // Initialize notification services
    final localService = ref.read(localNotificationServiceProvider);
    final fcmService = ref.read(fcmServiceProvider);
    
    await localService.initialize();
    await fcmService.initialize();
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final settingsAsync = ref.watch(notificationSettingsNotifierProvider);

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(32),
                bottomRight: Radius.circular(32),
              ),
            ),
            padding: EdgeInsets.fromLTRB(20, topPadding + 16, 20, 24),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => context.pop(),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'App Settings',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                        ),
                      ).animate().fadeIn(),
                      const SizedBox(height: 4),
                      const Text(
                        'Notifications',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ).animate().fadeIn(delay: 100.ms),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.notifications_outlined, color: Colors.white, size: 24),
                ).animate().fadeIn(delay: 200.ms).scale(),
              ],
            ),
          ),

          // Content
          Expanded(
            child: settingsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(
                child: Text('Error loading settings: $error'),
              ),
              data: (settings) => ListView(
              padding: const EdgeInsets.all(AppConstants.paddingLG),
              children: [
                // Meal Reminders Section
                _buildSectionTitle('Meal Reminders', 0),
                const SizedBox(height: 12),
                _buildSwitchTile(
                  'Enable Meal Reminders',
                  'Get reminded to log your meals',
                  Icons.restaurant_menu,
                  settings.mealReminders,
                  (val) => ref.read(notificationSettingsNotifierProvider.notifier)
                      .updateMealReminders(val),
                  100,
                ),
                if (settings.mealReminders) ...[
                  const SizedBox(height: 8),
                  _buildTimeTile(
                    'Breakfast',
                    TimeOfDay(
                      hour: settings.breakfastTime['hour']!,
                      minute: settings.breakfastTime['minute']!,
                    ),
                    (time) => ref.read(notificationSettingsNotifierProvider.notifier)
                        .updateMealTime('breakfast', time),
                    150,
                  ),
                  const SizedBox(height: 8),
                  _buildTimeTile(
                    'Lunch',
                    TimeOfDay(
                      hour: settings.lunchTime['hour']!,
                      minute: settings.lunchTime['minute']!,
                    ),
                    (time) => ref.read(notificationSettingsNotifierProvider.notifier)
                        .updateMealTime('lunch', time),
                    200,
                  ),
                  const SizedBox(height: 8),
                  _buildTimeTile(
                    'Dinner',
                    TimeOfDay(
                      hour: settings.dinnerTime['hour']!,
                      minute: settings.dinnerTime['minute']!,
                    ),
                    (time) => ref.read(notificationSettingsNotifierProvider.notifier)
                        .updateMealTime('dinner', time),
                    250,
                  ),
                ],
                
                const SizedBox(height: 24),
                
                // Water Reminders Section
                _buildSectionTitle('Hydration', 300),
                const SizedBox(height: 12),
                _buildSwitchTile(
                  'Water Reminders',
                  'Stay hydrated throughout the day',
                  Icons.water_drop,
                  settings.waterReminders,
                  (val) => ref.read(notificationSettingsNotifierProvider.notifier)
                      .updateWaterReminders(val, null),
                  350,
                ),
                if (settings.waterReminders) ...[
                  const SizedBox(height: 8),
                  _buildIntervalTile(settings, 400),
                ],
                
                const SizedBox(height: 24),
                
                // Progress Section
                _buildSectionTitle('Progress & Goals', 450),
                const SizedBox(height: 12),
                _buildSwitchTile(
                  'Weight Tracking Reminders',
                  'Get reminded to log your weight',
                  Icons.monitor_weight_outlined,
                  settings.weightReminders,
                  (val) => ref.read(notificationSettingsNotifierProvider.notifier)
                      .updateWeightReminders(val),
                  500,
                ),
                const SizedBox(height: 8),
                _buildSwitchTile(
                  'Goal Achievements',
                  'Celebrate when you hit your goals',
                  Icons.emoji_events_outlined,
                  settings.goalAchievements,
                  (val) => ref.read(notificationSettingsNotifierProvider.notifier)
                      .updateGoalAchievements(val),
                  550,
                ),
                
                const SizedBox(height: 24),
                
                // Other Section
                _buildSectionTitle('Other', 600),
                const SizedBox(height: 12),
                _buildSwitchTile(
                  'Weekly Reports',
                  'Receive weekly progress summaries',
                  Icons.analytics_outlined,
                  settings.weeklyReports,
                  (val) => ref.read(notificationSettingsNotifierProvider.notifier)
                      .updateWeeklyReports(val),
                  650,
                ),
                const SizedBox(height: 8),
                _buildSwitchTile(
                  'Tips & Articles',
                  'Get nutrition tips and health articles',
                  Icons.lightbulb_outline,
                  settings.tipsAndArticles,
                  (val) => ref.read(notificationSettingsNotifierProvider.notifier)
                      .updateTipsAndArticles(val),
                  700,
                ),
                
                const SizedBox(height: 32),
                
                // Info card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.green.shade100),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle_outline, color: Colors.green.shade600),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Notification settings are now active! Your preferences will be automatically saved and notifications will be scheduled accordingly.',
                          style: TextStyle(
                            color: Colors.green.shade700,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: 800.ms),
                
                const SizedBox(height: 24),
                
                // Test notification button
                _buildTestNotificationButton().animate().fadeIn(delay: 850.ms),
                
                const SizedBox(height: 32),
              ],
            ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, int delayMs) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Colors.grey.shade800,
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: delayMs));
  }

  Widget _buildSwitchTile(
    String title,
    String subtitle,
    IconData icon,
    bool value,
    Function(bool) onChanged,
    int delayMs,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppTheme.primaryColor, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    color: Colors.grey.shade800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppTheme.primaryColor,
          ),
        ],
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: delayMs)).slideX(begin: 0.1, end: 0);
  }

  Widget _buildTimeTile(String meal, TimeOfDay time, Function(TimeOfDay) onChanged, int delayMs) {
    return GestureDetector(
      onTap: () async {
        final newTime = await showTimePicker(
          context: context,
          initialTime: time,
        );
        if (newTime != null) {
          onChanged(newTime);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        margin: const EdgeInsets.only(left: 40),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              meal,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey.shade800,
              ),
            ),
            Row(
              children: [
                Text(
                  time.format(context),
                  style: TextStyle(
                    color: AppTheme.primaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.access_time, size: 18, color: Colors.grey.shade500),
              ],
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: delayMs));
  }

  Widget _buildIntervalTile(NotificationSettings settings, int delayMs) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      margin: const EdgeInsets.only(left: 40),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Remind every',
            style: TextStyle(
              fontWeight: FontWeight.w500,
              color: Colors.grey.shade800,
            ),
          ),
          DropdownButton<int>(
            value: settings.waterReminderInterval,
            underline: const SizedBox(),
            dropdownColor: Colors.white,
            items: [1, 2, 3, 4].map((hours) {
              return DropdownMenuItem(
                value: hours,
                child: Text(
                  '$hours ${hours == 1 ? 'hour' : 'hours'}',
                  style: TextStyle(
                    color: AppTheme.primaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              );
            }).toList(),
            onChanged: (val) {
              if (val != null) {
                ref.read(notificationSettingsNotifierProvider.notifier)
                    .updateWaterReminders(settings.waterReminders, val);
              }
            },
          ),
        ],
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: delayMs));
  }
  
  Widget _buildTestNotificationButton() {
    final testState = ref.watch(testNotificationNotifierProvider);
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.blue.shade100),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.notification_add_outlined, color: Colors.blue.shade600),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Test Notifications',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.blue.shade700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Send immediate + 5-second test notifications to verify everything is working',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.blue.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: testState
                  ? null
                  : () {
                      ref.read(testNotificationNotifierProvider.notifier).sendTestNotification();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('🧪 Immediate notification sent + 5-second notification scheduled!'),
                          duration: Duration(seconds: 3),
                        ),
                      );
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: testState ? Colors.grey.shade300 : Colors.blue.shade600,
                foregroundColor: testState ? Colors.grey.shade600 : Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: testState
                  ? const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.grey,
                          ),
                        ),
                        SizedBox(width: 8),
                        Text('Sending...'),
                      ],
                    )
                  : const Text('Send Test Notification'),
            ),
          ),
        ],
      ),
    );
  }
}
