import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../nutrition/data/models/food_entry_model.dart';
import '../../../nutrition/presentation/providers/plate_provider.dart';
import '../../data/models/meal_model.dart';
import '../providers/meal_plan_provider.dart';

class MealPlanningScreen extends ConsumerStatefulWidget {
  const MealPlanningScreen({super.key});

  @override
  ConsumerState<MealPlanningScreen> createState() => _MealPlanningScreenState();
}

class _MealPlanningScreenState extends ConsumerState<MealPlanningScreen> {
  int selectedDay = DateTime.now().weekday - 1;
  final List<String> weekDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  MealType? selectedMealType;

  // Get weekday number (1=Mon to 7=Sun) from selectedDay index
  int get selectedWeekday => selectedDay + 1;

  // Add meal foods to the plate
  void _addMealToPlate(MealModel meal) {
    final plateNotifier = ref.read(plateProvider.notifier);
    
    // Set meal type
    plateNotifier.setMealType(meal.mealType.displayName);
    
    // Add all foods from the meal to the plate
    for (final food in meal.foods) {
      final plateItem = PlateItem(
        id: DateTime.now().millisecondsSinceEpoch.toString() + food.name,
        name: food.name,
        calories: food.calories,
        protein: food.proteinG,
        carbs: food.carbsG,
        fat: food.fatG,
        servingSize: food.servingSize,
        servingUnit: food.servingUnit,
      );
      plateNotifier.addItem(plateItem);
    }
    
    // Navigate to plate screen
    context.push('/plate');
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${meal.name} added to plate'),
        backgroundColor: AppTheme.primaryColor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final savedMeals = ref.watch(savedMealsProvider);
    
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
                            'Plan your weekly meals',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                            ),
                          ).animate().fadeIn().slideX(begin: -0.2, end: 0),
                          const SizedBox(height: 4),
                          Text(
                            'Meal Planning',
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
                          Icons.calendar_month_outlined,
                          color: Colors.white,
                          size: 24,
                        ),
                      ).animate().fadeIn(delay: 200.ms).scale(),
                    ],
                  ),
                ],
              ),
            ),

            // Week Days Selector
            Padding(
              padding: const EdgeInsets.all(AppConstants.paddingLG),
              child: SizedBox(
                height: 80,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: weekDays.length,
                  itemBuilder: (context, index) {
                    final isSelected = selectedDay == index;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedDay = index;
                        });
                      },
                      child: Container(
                        width: 60,
                        margin: const EdgeInsets.only(right: AppConstants.paddingSM),
                        decoration: BoxDecoration(
                          gradient: isSelected ? AppTheme.primaryGradient : null,
                          color: isSelected ? null : Colors.white,
                          borderRadius: BorderRadius.circular(AppConstants.radiusMD),
                          border: isSelected ? null : Border.all(color: Colors.grey.shade200),
                          boxShadow: [
                            BoxShadow(
                              color: isSelected 
                                  ? AppTheme.primaryColor.withOpacity(0.3)
                                  : Colors.black.withOpacity(0.04),
                              blurRadius: isSelected ? 10 : 6,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              weekDays[index],
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: isSelected ? Colors.white : Colors.grey.shade700,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ).animate().fadeIn(delay: Duration(milliseconds: index * 50)).scale(begin: const Offset(0.8, 0.8));
                  },
                ),
              ),
            ),

            // Filter and Clear All Row
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppConstants.paddingLG),
              child: Row(
                children: [
                  // Meal Type Filter
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<MealType?>(
                          value: selectedMealType,
                          isExpanded: true,
                          hint: Text(
                            'Filter by meal type',
                            style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                          ),
                          icon: Icon(Icons.filter_list, size: 20, color: Colors.grey.shade600),
                          items: [
                            DropdownMenuItem<MealType?>(
                              value: null,
                              child: Text('All Meals', style: TextStyle(color: Colors.grey.shade700)),
                            ),
                            ...MealType.values.map((type) => DropdownMenuItem<MealType?>(
                              value: type,
                              child: Text(type.displayName),
                            )),
                          ],
                          onChanged: (value) {
                            setState(() {
                              selectedMealType = value;
                            });
                          },
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Clear All Button
                  GestureDetector(
                    onTap: () => _showClearAllDialog(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.red.shade200),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline, color: Colors.red.shade700, size: 20),
                          const SizedBox(width: 4),
                          Text(
                            'Clear All',
                            style: TextStyle(
                              color: Colors.red.shade700,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.paddingMD),

            // Browse Meal Plans Card
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppConstants.paddingLG),
              child: GestureDetector(
                onTap: () => context.push('/meal-plan-categories'),
                child: Container(
                  padding: const EdgeInsets.all(AppConstants.paddingMD),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppTheme.primaryColor.withOpacity(0.15),
                        AppTheme.primaryLight.withOpacity(0.1),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(AppConstants.radiusMD),
                    border: Border.all(
                      color: AppTheme.primaryColor.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(AppConstants.radiusSM),
                        ),
                        child: Icon(
                          Icons.auto_awesome,
                          color: AppTheme.primaryDark,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: AppConstants.paddingMD),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Browse Meal Plan Templates',
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.primaryDark,
                                  ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Explore ready-made plans for your goals',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Colors.grey.shade600,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios,
                        size: 16,
                        color: AppTheme.primaryColor,
                      ),
                    ],
                  ),
                ),
              ).animate().fadeIn(delay: 200.ms).slideX(begin: 0.1),
            ),
            const SizedBox(height: AppConstants.paddingMD),

            // Meal Plans List
            Expanded(
              child: savedMeals.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('Error: $e')),
                data: (meals) {
                  // Filter meals by selected weekday (1=Mon to 7=Sun)
                  var filteredMeals = meals.where((m) {
                    return m.scheduledWeekday == selectedWeekday;
                  }).toList();
                  
                  // Apply meal type filter if selected
                  if (selectedMealType != null) {
                    filteredMeals = filteredMeals.where((m) => m.mealType == selectedMealType).toList();
                  }
                  
                  // Group by meal type
                  final breakfastMeals = filteredMeals.where((m) => m.mealType == MealType.breakfast).toList();
                  final lunchMeals = filteredMeals.where((m) => m.mealType == MealType.lunch).toList();
                  final dinnerMeals = filteredMeals.where((m) => m.mealType == MealType.dinner).toList();
                  final snackMeals = filteredMeals.where((m) => m.mealType == MealType.snack).toList();
                  
                  if (filteredMeals.isEmpty) {
                    return _buildEmptyState(context);
                  }
                  
                  return ListView(
                    padding: const EdgeInsets.symmetric(horizontal: AppConstants.paddingLG),
                    children: [
                      Text(
                        '${weekDays[selectedDay]}\'s Meals',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.grey.shade800,
                            ),
                      ).animate().fadeIn(delay: 200.ms),
                      const SizedBox(height: AppConstants.paddingMD),
                      
                      // Breakfast section
                      if (breakfastMeals.isNotEmpty) ...[
                        _buildMealTypeHeader(context, 'Breakfast', Icons.wb_sunny_outlined),
                        ...breakfastMeals.asMap().entries.map((entry) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: _buildSavedMealCard(context, entry.value, entry.key * 50),
                          );
                        }),
                        const SizedBox(height: 16),
                      ],
                      
                      // Lunch section
                      if (lunchMeals.isNotEmpty) ...[
                        _buildMealTypeHeader(context, 'Lunch', Icons.lunch_dining_outlined),
                        ...lunchMeals.asMap().entries.map((entry) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: _buildSavedMealCard(context, entry.value, entry.key * 50 + 100),
                          );
                        }),
                        const SizedBox(height: 16),
                      ],
                      
                      // Dinner section
                      if (dinnerMeals.isNotEmpty) ...[
                        _buildMealTypeHeader(context, 'Dinner', Icons.dinner_dining_outlined),
                        ...dinnerMeals.asMap().entries.map((entry) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: _buildSavedMealCard(context, entry.value, entry.key * 50 + 200),
                          );
                        }),
                        const SizedBox(height: 16),
                      ],
                      
                      // Snack section
                      if (snackMeals.isNotEmpty) ...[
                        _buildMealTypeHeader(context, 'Snacks', Icons.fastfood_outlined),
                        ...snackMeals.asMap().entries.map((entry) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: _buildSavedMealCard(context, entry.value, entry.key * 50 + 300),
                          );
                        }),
                        const SizedBox(height: 16),
                      ],
                      
                      _buildAddMealCard(context, 400),
                      const SizedBox(height: AppConstants.paddingLG),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          heroTag: 'meal_planning_fab',
          onPressed: () => context.push('/add-meal'),
          icon: const Icon(Icons.add),
          label: const Text('New Meal'),
          backgroundColor: AppTheme.primaryColor,
        ).animate().scale(delay: 500.ms),
      ),
    );
  }
  
  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.restaurant_menu,
              size: 64,
              color: AppTheme.primaryColor.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'No Meals Yet',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade700,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Create your first meal to start\nplanning your week!',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey.shade600,
                ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => context.push('/add-meal'),
            icon: const Icon(Icons.add),
            label: const Text('Create Meal'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms);
  }
  
  Widget _buildMealTypeHeader(BuildContext context, String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: AppTheme.primaryColor, size: 18),
          ),
          const SizedBox(width: 8),
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade700,
                ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildSavedMealCard(BuildContext context, MealModel meal, int delayMs) {
    return GestureDetector(
      onTap: () => _showMealDetailsDialog(context, meal),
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
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  meal.name,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade800,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${meal.totalCalories.toInt()} kcal • ${meal.foods.length} items',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey.shade600,
                      ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    _buildMacroChip('P', meal.totalProteinG.toInt()),
                    const SizedBox(width: 6),
                    _buildMacroChip('C', meal.totalCarbsG.toInt()),
                    const SizedBox(width: 6),
                    _buildMacroChip('F', meal.totalFatG.toInt()),
                  ],
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert, color: Colors.grey.shade400),
            onSelected: (value) async {
              if (value == 'delete') {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Delete Meal'),
                    content: Text('Are you sure you want to delete "${meal.name}"?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancel'),
                      ),
                      ElevatedButton(
                        onPressed: () => Navigator.pop(context, true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Delete'),
                      ),
                    ],
                  ),
                );
                
                if (confirmed == true) {
                  await ref.read(mealPlanStateProvider.notifier).deleteMeal(meal.id);
                }
              } else if (value == 'favorite') {
                await ref.read(mealPlanStateProvider.notifier).toggleFavorite(meal.id, !meal.isFavorite);
              } else if (value == 'log') {
                _addMealToPlate(meal);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'log',
                child: Row(
                  children: [
                    Icon(Icons.add_circle_outline, color: Color(0xFF22C55E)),
                    SizedBox(width: 8),
                    Text('Log to Plate', style: TextStyle(color: Color(0xFF22C55E))),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'favorite',
                child: Row(
                  children: [
                    Icon(
                      meal.isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: meal.isFavorite ? Colors.red : Colors.grey,
                    ),
                    const SizedBox(width: 8),
                    Text(meal.isFavorite ? 'Remove Favorite' : 'Add to Favorites'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete_outline, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Delete', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: 300 + delayMs)).slideX(begin: 0.2, end: 0);
  }

  void _showClearAllDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Meals'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Choose what to clear:'),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.today, color: Colors.orange),
              title: Text('Clear ${weekDays[selectedDay]}\'s meals only'),
              subtitle: const Text('Remove meals for the selected day'),
              onTap: () {
                Navigator.pop(context);
                _clearMealsByDay(selectedWeekday);
              },
            ),
            const Divider(),
            if (selectedMealType != null) ...[
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.restaurant, color: Colors.blue),
                title: Text('Clear all ${selectedMealType!.displayName} meals'),
                subtitle: const Text('Remove this meal type from all days'),
                onTap: () {
                  Navigator.pop(context);
                  _clearMealsByType(selectedMealType!);
                },
              ),
              const Divider(),
            ],
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.delete_forever, color: Colors.red),
              title: const Text('Clear entire week'),
              subtitle: const Text('Remove all meals from all days'),
              onTap: () {
                Navigator.pop(context);
                _clearAllMeals();
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  Future<void> _clearMealsByDay(int weekday) async {
    final meals = await ref.read(savedMealsProvider.future);
    final mealsToDelete = meals.where((m) => m.scheduledWeekday == weekday).toList();
    
    for (final meal in mealsToDelete) {
      await ref.read(mealPlanStateProvider.notifier).deleteMeal(meal.id);
    }
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Cleared ${mealsToDelete.length} meals from ${weekDays[selectedDay]}'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  Future<void> _clearMealsByType(MealType type) async {
    final meals = await ref.read(savedMealsProvider.future);
    final mealsToDelete = meals.where((m) => m.mealType == type).toList();
    
    for (final meal in mealsToDelete) {
      await ref.read(mealPlanStateProvider.notifier).deleteMeal(meal.id);
    }
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Cleared ${mealsToDelete.length} ${type.displayName} meals'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  Future<void> _clearAllMeals() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Entire Week?'),
        content: const Text('This will permanently delete all meals from your weekly plan. This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final meals = await ref.read(savedMealsProvider.future);
    
    for (final meal in meals) {
      await ref.read(mealPlanStateProvider.notifier).deleteMeal(meal.id);
    }
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Cleared all ${meals.length} meals from the week'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  void _showMealDetailsDialog(BuildContext context, MealModel meal) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(meal.name),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (meal.description != null) ...[
                Text(
                  meal.description!,
                  style: TextStyle(color: Colors.grey.shade600),
                ),
                const SizedBox(height: 16),
              ],
              Text(
                'Nutrition',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Colors.grey.shade800,
                ),
              ),
              const SizedBox(height: 8),
              _buildNutritionRow('Calories', '${meal.totalCalories.toInt()} kcal'),
              _buildNutritionRow('Protein', '${meal.totalProteinG.toInt()}g'),
              _buildNutritionRow('Carbs', '${meal.totalCarbsG.toInt()}g'),
              _buildNutritionRow('Fat', '${meal.totalFatG.toInt()}g'),
              const SizedBox(height: 16),
              Text(
                'Foods (${meal.foods.length})',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Colors.grey.shade800,
                ),
              ),
              const SizedBox(height: 8),
              ...meal.foods.map((food) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '• ${food.name} (${food.servingSize} ${food.servingUnit})',
                  style: TextStyle(color: Colors.grey.shade700),
                ),
              )),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildNutritionRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade600)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
  
  Widget _buildMacroChip(String label, int value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '$label: ${value}g',
        style: TextStyle(
          fontSize: 11,
          color: Colors.grey.shade600,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildAddMealCard(BuildContext context, int delayMs) {
    return GestureDetector(
      onTap: () => context.push('/add-meal'),
      child: Container(
        padding: const EdgeInsets.all(AppConstants.paddingMD),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppConstants.radiusMD),
          border: Border.all(
            color: AppTheme.primaryColor.withOpacity(0.3),
            width: 2,
            style: BorderStyle.solid,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_circle_outline, color: AppTheme.primaryColor),
            const SizedBox(width: AppConstants.paddingSM),
            Text(
              'Add New Meal',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppTheme.primaryColor,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: 300 + delayMs)).slideX(begin: 0.2, end: 0);
  }
}
