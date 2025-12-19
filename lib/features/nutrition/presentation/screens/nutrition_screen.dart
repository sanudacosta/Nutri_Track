import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../shared/presentation/providers/user_provider.dart';
import '../providers/nutrition_provider.dart';
import '../widgets/meal_history_card.dart';

class NutritionScreen extends ConsumerWidget {
  const NutritionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final topPadding = MediaQuery.of(context).padding.top;
    final userProfile = ref.watch(userProfileStreamProvider).valueOrNull;
    final dailyNutrition = ref.watch(todayNutritionProvider).valueOrNull;
    
    // Goals
    final calorieGoal = userProfile?.dailyCalorieGoal ?? 2000;
    final proteinGoal = userProfile?.proteinGoalG ?? 150;
    final carbsGoal = userProfile?.carbsGoalG ?? 250;
    final fatGoal = userProfile?.fatGoalG ?? 65;
    
    // Consumed
    final caloriesConsumed = dailyNutrition?.totalCalories.toInt() ?? 0;
    final proteinConsumed = dailyNutrition?.totalProteinG.toInt() ?? 0;
    final carbsConsumed = dailyNutrition?.totalCarbsG.toInt() ?? 0;
    final fatConsumed = dailyNutrition?.totalFatG.toInt() ?? 0;
    
    final caloriesRemaining = calorieGoal - caloriesConsumed;
    
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.grey.shade50,
        body: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // Custom Header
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Track your daily intake',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                              ),
                            ).animate().fadeIn().slideX(begin: -0.2, end: 0),
                            const SizedBox(height: 4),
                            Text(
                              'Nutrition Tracker',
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
                            Icons.restaurant_menu_outlined,
                            color: Colors.white,
                            size: 24,
                          ),
                        ).animate().fadeIn(delay: 200.ms).scale(),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Calorie Summary Card
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(AppConstants.paddingLG),
                child: Container(
                  padding: const EdgeInsets.all(AppConstants.paddingLG),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.orange.shade400, Colors.deepOrange.shade600],
                    ),
                    borderRadius: BorderRadius.circular(AppConstants.radiusLG),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.orange.withOpacity(0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Calories Remaining',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: Colors.white70,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${caloriesRemaining.clamp(0, calorieGoal * 2)}',
                        style: Theme.of(context).textTheme.displayLarge?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildCalorieStat(context, 'Goal', _formatNumber(calorieGoal)),
                          Container(width: 1, height: 40, color: Colors.white30),
                          _buildCalorieStat(context, 'Food', _formatNumber(caloriesConsumed)),
                          Container(width: 1, height: 40, color: Colors.white30),
                          _buildCalorieStat(context, 'Exercise', '0'),
                        ],
                      ),
                    ],
                  ),
                ).animate().fadeIn().slideY(begin: -0.2, end: 0),
              ),
            ),

            // Macros Section
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: AppConstants.paddingLG),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: AppConstants.paddingMD),
                    Text(
                      'Macronutrients',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.grey.shade800,
                          ),
                    ).animate().fadeIn(delay: 100.ms),
                    const SizedBox(height: AppConstants.paddingMD),
                    _buildMacroCard(
                      context,
                      'Protein',
                      proteinConsumed,
                      proteinGoal,
                      AppTheme.proteinGradient,
                      Icons.egg_outlined,
                      0,
                    ),
                    const SizedBox(height: AppConstants.paddingSM),
                    _buildMacroCard(
                      context,
                      'Carbs',
                      carbsConsumed,
                      carbsGoal,
                      AppTheme.carbsGradient,
                      Icons.grain,
                      100,
                    ),
                    const SizedBox(height: AppConstants.paddingSM),
                    _buildMacroCard(
                      context,
                      'Fats',
                      fatConsumed,
                      fatGoal,
                      AppTheme.fatGradient,
                      Icons.water_drop_outlined,
                      200,
                    ),
                  ],
                ),
              ),
            ),

            // Meals Section - Use new expandable meal history
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: AppConstants.paddingMD),
                child: TodaysMealsSection(
                  onAddFood: (mealType) => context.push('/add-food'),
                ),
              ),
            ),

            // Bottom padding for FAB
            const SliverToBoxAdapter(
              child: SizedBox(height: 100),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          heroTag: 'nutrition_fab',
          onPressed: () => context.push('/add-food'),
          icon: const Icon(Icons.add),
          label: const Text('Log Food'),
          backgroundColor: AppTheme.primaryColor,
        ).animate().scale(delay: 500.ms),
      ),
    );
  }
  
  String _formatNumber(int number) {
    if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}k';
    }
    return number.toString();
  }

  Widget _buildCalorieStat(BuildContext context, String label, String value) {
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

  Widget _buildMacroCard(
    BuildContext context,
    String name,
    int current,
    int target,
    Gradient gradient,
    IconData icon,
    int delayMs,
  ) {
    final percentage = (current / target * 100).clamp(0, 100).toInt();
    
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: gradient,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: Colors.white, size: 20),
              ),
              const SizedBox(width: AppConstants.paddingSM),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: Colors.grey.shade800,
                          ),
                    ),
                    Text(
                      '$current / $target g',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey.shade600,
                          ),
                    ),
                  ],
                ),
              ),
              Text(
                '$percentage%',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade800,
                    ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.paddingSM),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppConstants.radiusSM),
            child: LinearProgressIndicator(
              value: current / target,
              minHeight: 8,
              backgroundColor: Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation(
                gradient.colors.first,
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: 200 + delayMs)).slideX(begin: 0.2, end: 0);
  }
}
