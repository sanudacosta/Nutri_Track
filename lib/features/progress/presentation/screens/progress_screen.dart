import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../shared/presentation/providers/user_provider.dart';
import '../../../nutrition/presentation/providers/nutrition_provider.dart';
import '../providers/progress_provider.dart';

class ProgressScreen extends ConsumerStatefulWidget {
  const ProgressScreen({super.key});

  @override
  ConsumerState<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends ConsumerState<ProgressScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final userProfile = ref.watch(userProfileStreamProvider).valueOrNull;
    final weightStats = ref.watch(weightStatisticsProvider).valueOrNull;

    final currentWeight = userProfile?.currentWeightKg ?? 0.0;
    final targetWeight = userProfile?.targetWeightKg ?? 0.0;
    final startWeight = weightStats?['startWeight'] as double? ?? currentWeight;
    final totalChange = currentWeight - startWeight;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Track your journey',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                            ),
                          ).animate().fadeIn().slideX(begin: -0.2, end: 0),
                          const SizedBox(height: 4),
                          Text(
                                'Your Progress',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                ),
                              )
                              .animate()
                              .fadeIn(delay: 100.ms)
                              .slideX(begin: -0.2, end: 0),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.analytics_outlined,
                          color: Colors.white,
                          size: 24,
                        ),
                      ).animate().fadeIn(delay: 200.ms).scale(),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Quick Stats Row
                  Row(
                    children: [
                      Expanded(
                        child: _buildQuickStat(
                          context,
                          '${currentWeight.toStringAsFixed(1)} kg',
                          'Current',
                          Icons.monitor_weight_outlined,
                        ),
                      ),
                      const SizedBox(width: AppConstants.paddingSM),
                      Expanded(
                        child: _buildQuickStat(
                          context,
                          '${totalChange >= 0 ? '+' : ''}${totalChange.toStringAsFixed(1)} kg',
                          totalChange >= 0 ? 'Gained' : 'Lost',
                          totalChange >= 0
                              ? Icons.trending_up
                              : Icons.trending_down,
                        ),
                      ),
                      const SizedBox(width: AppConstants.paddingSM),
                      Expanded(
                        child: _buildQuickStat(
                          context,
                          '${targetWeight.toStringAsFixed(1)} kg',
                          'Goal',
                          Icons.flag_outlined,
                        ),
                      ),
                    ],
                  ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2, end: 0),
                ],
              ),
            ),

            // Tab Bar
            Container(
              margin: const EdgeInsets.all(AppConstants.paddingLG),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppConstants.radiusMD),
                border: Border.all(color: Colors.grey.shade200),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TabBar(
                controller: _tabController,
                indicatorSize: TabBarIndicatorSize.tab,
                indicator: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(AppConstants.radiusMD),
                ),
                indicatorPadding: const EdgeInsets.all(4),
                labelColor: Colors.white,
                unselectedLabelColor: Colors.grey.shade600,
                dividerColor: Colors.transparent,
                tabs: const [
                  Tab(text: 'Weight'),
                  Tab(text: 'Nutrition'),
                  Tab(text: 'Activity'),
                ],
              ),
            ).animate().fadeIn(delay: 300.ms),

            // Tab Content
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildWeightTab(context),
                  _buildNutritionTab(context),
                  _buildActivityTab(context),
                ],
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          heroTag: 'progress_fab',
          onPressed: () => context.push('/log-weight'),
          icon: const Icon(Icons.add),
          label: const Text('Log Weight'),
          backgroundColor: AppTheme.primaryColor,
        ).animate().scale(delay: 500.ms),
      ),
    );
  }

  Widget _buildQuickStat(
    BuildContext context,
    String value,
    String label,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingSM),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(AppConstants.radiusMD),
        border: Border.all(color: Colors.white.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.white, size: 20),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _buildWeightTab(BuildContext context) {
    final weightLogsAsync = ref.watch(weightLogsProvider);
    final weeklyChartAsync = ref.watch(weeklyWeightChartProvider);

    return weightLogsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error loading weight data: $e')),
      data: (weightLogs) {
        final chartData = weeklyChartAsync.valueOrNull ?? [];
        // Convert chart data to FlSpots
        final chartSpots = chartData.asMap().entries.map((entry) {
          final weight = (entry.value['weight'] as num?)?.toDouble() ?? 0.0;
          return FlSpot(entry.key.toDouble(), weight);
        }).toList();

        return ListView(
          padding: const EdgeInsets.fromLTRB(
            AppConstants.paddingLG,
            AppConstants.paddingLG,
            AppConstants.paddingLG,
            100, // Extra bottom padding for nav bar
          ),
          children: [
            // Weight Chart
            Container(
              height: 250,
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Weight Trend (7 Days)',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade800,
                    ),
                  ),
                  const SizedBox(height: AppConstants.paddingMD),
                  Expanded(
                    child: chartSpots.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.show_chart,
                                  size: 48,
                                  color: Colors.grey.shade400,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Log weight to see your trend',
                                  style: TextStyle(color: Colors.grey.shade600),
                                ),
                              ],
                            ),
                          )
                        : LineChart(
                            LineChartData(
                              gridData: FlGridData(show: false),
                              titlesData: FlTitlesData(show: false),
                              borderData: FlBorderData(show: false),
                              lineBarsData: [
                                LineChartBarData(
                                  spots: chartSpots,
                                  isCurved: true,
                                  gradient: AppTheme.primaryGradient,
                                  barWidth: 3,
                                  dotData: FlDotData(show: true),
                                  belowBarData: BarAreaData(
                                    show: true,
                                    gradient: LinearGradient(
                                      colors: [
                                        AppTheme.primaryColor.withOpacity(0.2),
                                        AppTheme.primaryColor.withOpacity(0.0),
                                      ],
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2, end: 0),

            const SizedBox(height: AppConstants.paddingLG),

            // Weight History
            Text(
              'Recent Entries',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade800,
              ),
            ).animate().fadeIn(delay: 500.ms),
            const SizedBox(height: AppConstants.paddingMD),

            if (weightLogs.isEmpty)
              Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppConstants.radiusMD),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.monitor_weight_outlined,
                      size: 48,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No weight entries yet',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tap the button below to log your first weight',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey.shade500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 600.ms)
            else
              ...weightLogs.take(10).toList().asMap().entries.map((entry) {
                final index = entry.key;
                final log = entry.value;
                final prevLog = index < weightLogs.length - 1
                    ? weightLogs[index + 1]
                    : null;
                final change = prevLog != null
                    ? log.weightKg - prevLog.weightKg
                    : 0.0;
                final changeStr = change >= 0
                    ? '+${change.toStringAsFixed(1)}'
                    : change.toStringAsFixed(1);

                final now = DateTime.now();
                final today = DateTime(now.year, now.month, now.day);
                final logDate = DateTime(
                  log.loggedAt.year,
                  log.loggedAt.month,
                  log.loggedAt.day,
                );
                final difference = today.difference(logDate).inDays;

                String dateStr;
                if (difference == 0) {
                  dateStr = 'Today';
                } else if (difference == 1) {
                  dateStr = 'Yesterday';
                } else {
                  dateStr = '$difference days ago';
                }

                return Padding(
                  padding: const EdgeInsets.only(
                    bottom: AppConstants.paddingSM,
                  ),
                  child: _buildWeightEntry(
                    context,
                    '${log.weightKg.toStringAsFixed(1)} kg',
                    dateStr,
                    '$changeStr kg',
                    index * 100,
                  ),
                );
              }),
          ],
        );
      },
    );
  }

  Widget _buildNutritionTab(BuildContext context) {
    final weeklyAverages = ref.watch(weeklyNutritionAveragesProvider);
    final chartData = ref.watch(weeklyCaloriesChartProvider);

    final avgCalories = (weeklyAverages['avgCalories'] as num).toDouble();
    final avgProtein = (weeklyAverages['avgProtein'] as num).toDouble();
    final avgCarbs = (weeklyAverages['avgCarbs'] as num).toDouble();
    final avgFat = (weeklyAverages['avgFat'] as num).toDouble();
    final targetCalories = weeklyAverages['targetCalories'] as int;
    final targetProtein = weeklyAverages['targetProtein'] as int;
    final targetCarbs = weeklyAverages['targetCarbs'] as int;
    final targetFat = weeklyAverages['targetFat'] as int;
    final daysLogged = weeklyAverages['daysLogged'] as int;
    final goalHitRate = (weeklyAverages['goalHitRate'] as num).toDouble();

    // Create chart spots from data
    final chartSpots = chartData.asMap().entries.map((entry) {
      final calories = (entry.value['calories'] as num).toDouble();
      return FlSpot(entry.key.toDouble(), calories);
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppConstants.paddingLG,
        AppConstants.paddingLG,
        AppConstants.paddingLG,
        100, // Extra bottom padding for nav bar
      ),
      children: [
        // Calories Chart
        Container(
          height: 200,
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Calories (7 Days)',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade800,
                ),
              ),
              const SizedBox(height: AppConstants.paddingSM),
              Expanded(
                child: chartSpots.every((s) => s.y == 0)
                    ? Center(
                        child: Text(
                          'Log food to see your calorie trend',
                          style: TextStyle(color: Colors.grey.shade500),
                        ),
                      )
                    : BarChart(
                        BarChartData(
                          alignment: BarChartAlignment.spaceAround,
                          maxY: (targetCalories * 1.3).toDouble(),
                          barTouchData: BarTouchData(enabled: false),
                          titlesData: FlTitlesData(
                            show: true,
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  if (value.toInt() < chartData.length) {
                                    return Text(
                                      chartData[value.toInt()]['day'] as String,
                                      style: TextStyle(
                                        color: Colors.grey.shade600,
                                        fontSize: 10,
                                      ),
                                    );
                                  }
                                  return const Text('');
                                },
                                reservedSize: 20,
                              ),
                            ),
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            topTitles: AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            rightTitles: AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                          ),
                          borderData: FlBorderData(show: false),
                          gridData: FlGridData(show: false),
                          barGroups: chartData.asMap().entries.map((entry) {
                            final calories = (entry.value['calories'] as num)
                                .toDouble();
                            final isGoalMet =
                                calories >= targetCalories * 0.9 &&
                                calories <= targetCalories * 1.1;
                            return BarChartGroupData(
                              x: entry.key,
                              barRods: [
                                BarChartRodData(
                                  toY: calories,
                                  gradient: isGoalMet
                                      ? AppTheme.primaryGradient
                                      : LinearGradient(
                                          colors: [
                                            Colors.grey.shade400,
                                            Colors.grey.shade300,
                                          ],
                                        ),
                                  width: 20,
                                  borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(4),
                                    topRight: Radius.circular(4),
                                  ),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
              ),
            ],
          ),
        ).animate().fadeIn(delay: 300.ms),

        const SizedBox(height: AppConstants.paddingLG),

        Text(
          'Weekly Average',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.grey.shade800,
          ),
        ).animate().fadeIn(delay: 400.ms),
        const SizedBox(height: AppConstants.paddingMD),
        _buildNutritionStat(
          context,
          'Calories',
          '${avgCalories.toInt()}',
          '$targetCalories',
          avgCalories / targetCalories,
          AppTheme.primaryGradient,
          0,
        ),
        const SizedBox(height: AppConstants.paddingSM),
        _buildNutritionStat(
          context,
          'Protein',
          '${avgProtein.toInt()} g',
          '$targetProtein g',
          avgProtein / targetProtein,
          AppTheme.proteinGradient,
          100,
        ),
        const SizedBox(height: AppConstants.paddingSM),
        _buildNutritionStat(
          context,
          'Carbs',
          '${avgCarbs.toInt()} g',
          '$targetCarbs g',
          avgCarbs / targetCarbs,
          AppTheme.carbsGradient,
          200,
        ),
        const SizedBox(height: AppConstants.paddingSM),
        _buildNutritionStat(
          context,
          'Fat',
          '${avgFat.toInt()} g',
          '$targetFat g',
          avgFat / targetFat,
          AppTheme.fatGradient,
          300,
        ),
        const SizedBox(height: AppConstants.paddingLG),

        Text(
          'Consistency',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.grey.shade800,
          ),
        ).animate().fadeIn(delay: 800.ms),
        const SizedBox(height: AppConstants.paddingMD),
        _buildConsistencyCard(
          context,
          '$daysLogged',
          'Days Logged (7 days)',
          Icons.calendar_today,
          400,
        ),
        const SizedBox(height: AppConstants.paddingSM),
        _buildConsistencyCard(
          context,
          '${goalHitRate.toInt()}%',
          'Goal Hit Rate',
          Icons.track_changes,
          500,
        ),
      ],
    );
  }

  Widget _buildActivityTab(BuildContext context) {
    final weeklyAverages = ref.watch(weeklyNutritionAveragesProvider);

    final daysLogged = weeklyAverages['daysLogged'] as int;
    final avgCalories = (weeklyAverages['avgCalories'] as num).toDouble();
    final targetCalories = weeklyAverages['targetCalories'] as int;

    // Calculate estimated calorie deficit/surplus
    final weeklyCalorieDiff = (avgCalories - targetCalories) * daysLogged;
    final estimatedWeightChange = weeklyCalorieDiff / 7700; // ~7700 kcal per kg

    // Default water goal
    const waterGoal = 2000;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppConstants.paddingLG,
        AppConstants.paddingLG,
        AppConstants.paddingLG,
        100, // Extra bottom padding for nav bar
      ),
      children: [
        Text(
          'This Week Summary',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.grey.shade800,
          ),
        ).animate().fadeIn(delay: 400.ms),
        const SizedBox(height: AppConstants.paddingMD),

        // Streak Card
        Container(
              padding: const EdgeInsets.all(AppConstants.paddingLG),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(AppConstants.radiusMD),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryColor.withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      Icons.local_fire_department,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: AppConstants.paddingMD),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$daysLogged Day${daysLogged != 1 ? 's' : ''} Logged',
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Keep up the great work!',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
            .animate()
            .fadeIn(delay: 500.ms)
            .scale(begin: const Offset(0.95, 0.95)),

        const SizedBox(height: AppConstants.paddingLG),

        Text(
          'Insights',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.grey.shade800,
          ),
        ).animate().fadeIn(delay: 600.ms),
        const SizedBox(height: AppConstants.paddingMD),

        // Average calories card
        _buildInsightCard(
          context,
          'Daily Average',
          '${avgCalories.toInt()} kcal',
          avgCalories >= targetCalories * 0.9 &&
                  avgCalories <= targetCalories * 1.1
              ? 'Right on target! 🎯'
              : avgCalories < targetCalories * 0.9
              ? 'Below goal by ${(targetCalories - avgCalories).toInt()} kcal'
              : 'Above goal by ${(avgCalories - targetCalories).toInt()} kcal',
          Icons.restaurant_menu,
          0,
        ),
        const SizedBox(height: AppConstants.paddingSM),

        // Weight impact estimate
        _buildInsightCard(
          context,
          'Estimated Impact',
          '${estimatedWeightChange >= 0 ? '+' : ''}${estimatedWeightChange.toStringAsFixed(2)} kg',
          estimatedWeightChange.abs() < 0.1
              ? 'Maintaining weight 👍'
              : estimatedWeightChange > 0
              ? 'On track to gain weight'
              : 'On track to lose weight',
          Icons.trending_up,
          100,
        ),
        const SizedBox(height: AppConstants.paddingSM),

        // Water goal reminder
        _buildInsightCard(
          context,
          'Water Goal',
          '${(waterGoal / 1000).toStringAsFixed(1)} L daily',
          'Stay hydrated! 💧',
          Icons.water_drop,
          200,
        ),

        const SizedBox(height: AppConstants.paddingLG),

        // Tips Section
        Text(
          'Tips',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.grey.shade800,
          ),
        ).animate().fadeIn(delay: 900.ms),
        const SizedBox(height: AppConstants.paddingMD),

        _buildTipCard(
          context,
          '💡 Log meals consistently',
          'Track your food at every meal for the most accurate insights.',
          300,
        ),
        const SizedBox(height: AppConstants.paddingSM),
        _buildTipCard(
          context,
          ' Set reminders',
          'Logging right after eating helps you remember portions better.',
          400,
        ),
      ],
    );
  }

  Widget _buildInsightCard(
    BuildContext context,
    String title,
    String value,
    String subtitle,
    IconData icon,
    int delayMs,
  ) {
    return Container(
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
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey.shade600,
                      ),
                    ),
                    Text(
                      value,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade800,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        )
        .animate()
        .fadeIn(delay: Duration(milliseconds: 700 + delayMs))
        .slideX(begin: 0.2, end: 0);
  }

  Widget _buildTipCard(
    BuildContext context,
    String title,
    String description,
    int delayMs,
  ) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingMD),
      decoration: BoxDecoration(
        color: Colors.amber.shade50,
        borderRadius: BorderRadius.circular(AppConstants.radiusMD),
        border: Border.all(color: Colors.amber.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: Colors.amber.shade900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: Colors.amber.shade800),
          ),
        ],
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: 900 + delayMs));
  }

  Widget _buildWeightEntry(
    BuildContext context,
    String weight,
    String date,
    String change,
    int delayMs,
  ) {
    final isPositive = change.startsWith('-');
    return Container(
          padding: const EdgeInsets.all(AppConstants.paddingMD),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppConstants.radiusMD),
            border: Border.all(color: Colors.grey.shade200),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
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
                child: Icon(
                  Icons.monitor_weight_outlined,
                  color: AppTheme.primaryColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: AppConstants.paddingMD),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      weight,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade800,
                      ),
                    ),
                    Text(
                      date,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.paddingSM,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: isPositive ? Colors.green.shade50 : Colors.red.shade50,
                  borderRadius: BorderRadius.circular(AppConstants.radiusSM),
                ),
                child: Text(
                  change,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: isPositive ? Colors.green : Colors.red,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        )
        .animate()
        .fadeIn(delay: Duration(milliseconds: 600 + delayMs))
        .slideX(begin: 0.2, end: 0);
  }

  Widget _buildNutritionStat(
    BuildContext context,
    String name,
    String current,
    String target,
    double progress,
    Gradient gradient,
    int delayMs,
  ) {
    final clampedProgress = progress.clamp(0.0, 1.0);
    return Container(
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
                  gradient: gradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.check, color: Colors.white, size: 24),
              ),
              const SizedBox(width: AppConstants.paddingMD),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          name,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: Colors.grey.shade800,
                              ),
                        ),
                        Text(
                          '$current / $target',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: clampedProgress,
                        backgroundColor: Colors.grey.shade200,
                        minHeight: 6,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          clampedProgress >= 0.9
                              ? AppTheme.primaryColor
                              : Colors.orange,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        )
        .animate()
        .fadeIn(delay: Duration(milliseconds: 500 + delayMs))
        .slideX(begin: 0.2, end: 0);
  }

  Widget _buildConsistencyCard(
    BuildContext context,
    String value,
    String label,
    IconData icon,
    int delayMs,
  ) {
    return Container(
          padding: const EdgeInsets.all(AppConstants.paddingMD),
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
            borderRadius: BorderRadius.circular(AppConstants.radiusMD),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryColor.withOpacity(0.3),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(icon, color: Colors.white, size: 32),
              const SizedBox(width: AppConstants.paddingMD),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    label,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: Colors.white70),
                  ),
                ],
              ),
            ],
          ),
        )
        .animate()
        .fadeIn(delay: Duration(milliseconds: 600 + delayMs))
        .scale(begin: const Offset(0.8, 0.8));
  }
}
