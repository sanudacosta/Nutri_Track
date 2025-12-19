import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../nutrition/data/models/food_entry_model.dart';
import '../../../shared/presentation/providers/user_provider.dart';
import '../../data/models/meal_model.dart';
import '../providers/meal_plan_provider.dart';

class AddMealScreen extends ConsumerStatefulWidget {
  const AddMealScreen({super.key});

  @override
  ConsumerState<AddMealScreen> createState() => _AddMealScreenState();
}

class _AddMealScreenState extends ConsumerState<AddMealScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  MealType _selectedMealType = MealType.breakfast;
  int _selectedWeekday = DateTime.now().weekday; // 1=Mon to 7=Sun
  final List<MealFoodItem> _foods = [];
  bool _isSaving = false;

  final List<String> _weekDays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

  // Quick add foods - same as in add_food_screen
  final List<Map<String, dynamic>> _quickAddFoods = [
    {'name': 'Banana', 'calories': 105, 'protein': 1.3, 'carbs': 27, 'fat': 0.4, 'icon': '🍌'},
    {'name': 'Apple', 'calories': 95, 'protein': 0.5, 'carbs': 25, 'fat': 0.3, 'icon': '🍎'},
    {'name': 'Chicken Breast', 'calories': 165, 'protein': 31, 'carbs': 0, 'fat': 3.6, 'icon': '🍗'},
    {'name': 'Egg', 'calories': 78, 'protein': 6, 'carbs': 0.6, 'fat': 5, 'icon': '🥚'},
    {'name': 'Rice (1 cup)', 'calories': 206, 'protein': 4.3, 'carbs': 45, 'fat': 0.4, 'icon': '🍚'},
    {'name': 'Oatmeal', 'calories': 150, 'protein': 5, 'carbs': 27, 'fat': 3, 'icon': '🥣'},
    {'name': 'Greek Yogurt', 'calories': 100, 'protein': 17, 'carbs': 6, 'fat': 0.7, 'icon': '🥛'},
    {'name': 'Salmon', 'calories': 208, 'protein': 20, 'carbs': 0, 'fat': 13, 'icon': '🐟'},
    {'name': 'Avocado', 'calories': 234, 'protein': 3, 'carbs': 12, 'fat': 21, 'icon': '🥑'},
    {'name': 'Almonds (1oz)', 'calories': 164, 'protein': 6, 'carbs': 6, 'fat': 14, 'icon': '🥜'},
    {'name': 'Broccoli', 'calories': 55, 'protein': 3.7, 'carbs': 11, 'fat': 0.6, 'icon': '🥦'},
    {'name': 'Sweet Potato', 'calories': 103, 'protein': 2.3, 'carbs': 24, 'fat': 0.1, 'icon': '🍠'},
  ];

  // Controllers for adding foods
  final _foodNameController = TextEditingController();
  final _foodCaloriesController = TextEditingController();
  final _foodProteinController = TextEditingController();
  final _foodCarbsController = TextEditingController();
  final _foodFatController = TextEditingController();
  final _foodServingController = TextEditingController(text: '1');
  String _foodServingUnit = 'serving';

  double get _totalCalories =>
      _foods.fold(0.0, (sum, food) => sum + food.calories);
  double get _totalProtein =>
      _foods.fold(0.0, (sum, food) => sum + food.proteinG);
  double get _totalCarbs => _foods.fold(0.0, (sum, food) => sum + food.carbsG);
  double get _totalFat => _foods.fold(0.0, (sum, food) => sum + food.fatG);

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _foodNameController.dispose();
    _foodCaloriesController.dispose();
    _foodProteinController.dispose();
    _foodCarbsController.dispose();
    _foodFatController.dispose();
    _foodServingController.dispose();
    super.dispose();
  }

  void _showAddFoodDialog() {
    _foodNameController.clear();
    _foodCaloriesController.clear();
    _foodProteinController.clear();
    _foodCarbsController.clear();
    _foodFatController.clear();
    _foodServingController.text = '1';
    _foodServingUnit = 'serving';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          height: MediaQuery.of(context).size.height * 0.85,
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              // Handle and header
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Add Food to Meal',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.grey.shade800,
                          ),
                    ),
                  ],
                ),
              ),
              
              // Scrollable content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Quick Add Section
                      Text(
                        'Quick Add',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: Colors.grey.shade700,
                            ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 90,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: _quickAddFoods.length,
                          itemBuilder: (context, index) {
                            final food = _quickAddFoods[index];
                            return GestureDetector(
                              onTap: () {
                                // Directly add to foods list
                                final mealFood = MealFoodItem(
                                  name: food['name'],
                                  calories: (food['calories'] as num).toDouble(),
                                  proteinG: (food['protein'] as num).toDouble(),
                                  carbsG: (food['carbs'] as num).toDouble(),
                                  fatG: (food['fat'] as num).toDouble(),
                                  servingSize: 1,
                                  servingUnit: 'serving',
                                );
                                setState(() {
                                  _foods.add(mealFood);
                                });
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('${food['name']} added'),
                                    backgroundColor: AppTheme.primaryColor,
                                    duration: const Duration(seconds: 1),
                                  ),
                                );
                              },
                              child: Container(
                                width: 85,
                                margin: const EdgeInsets.only(right: 10),
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade50,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.grey.shade200),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      food['icon'],
                                      style: const TextStyle(fontSize: 24),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      food['name'],
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.grey.shade700,
                                      ),
                                      textAlign: TextAlign.center,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Divider with "OR"
                      Row(
                        children: [
                          Expanded(child: Divider(color: Colors.grey.shade300)),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              'OR ADD CUSTOM',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade500,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          Expanded(child: Divider(color: Colors.grey.shade300)),
                        ],
                      ),
                      
                      const SizedBox(height: 20),

                      // Food name
                      TextField(
                        controller: _foodNameController,
                        style: TextStyle(color: Colors.grey.shade800),
                        decoration: InputDecoration(
                          labelText: 'Food Name',
                          labelStyle: TextStyle(color: Colors.grey.shade600),
                          hintText: 'e.g., Grilled Chicken Breast',
                          filled: true,
                          fillColor: Colors.grey.shade50,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey.shade200),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide:
                                BorderSide(color: AppTheme.primaryColor, width: 2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Serving size and unit
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _foodServingController,
                              keyboardType: TextInputType.number,
                              style: TextStyle(color: Colors.grey.shade800),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                    RegExp(r'^\d*\.?\d*')),
                              ],
                              decoration: InputDecoration(
                                labelText: 'Serving Size',
                                labelStyle: TextStyle(color: Colors.grey.shade600),
                                filled: true,
                                fillColor: Colors.grey.shade50,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(color: Colors.grey.shade200),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                      color: AppTheme.primaryColor, width: 2),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _foodServingUnit,
                              decoration: InputDecoration(
                                labelText: 'Unit',
                                filled: true,
                                fillColor: Colors.grey.shade50,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(color: Colors.grey.shade200),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                      color: AppTheme.primaryColor, width: 2),
                                ),
                              ),
                              items: ['serving', 'g', 'oz', 'cup', 'tbsp', 'tsp']
                                  .map((unit) => DropdownMenuItem(
                                        value: unit,
                                        child: Text(unit),
                                      ))
                                  .toList(),
                              onChanged: (value) {
                                setModalState(() {
                                  _foodServingUnit = value ?? 'serving';
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Calories
                      TextField(
                        controller: _foodCaloriesController,
                        keyboardType: TextInputType.number,
                        style: TextStyle(color: Colors.grey.shade800),
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        decoration: InputDecoration(
                          labelText: 'Calories',
                          labelStyle: TextStyle(color: Colors.grey.shade600),
                          suffixText: 'kcal',
                          suffixStyle: TextStyle(color: Colors.grey.shade600),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey.shade200),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide:
                                BorderSide(color: AppTheme.primaryColor, width: 2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Macros row
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _foodProteinController,
                              keyboardType: TextInputType.number,
                              style: TextStyle(color: Colors.grey.shade800),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                    RegExp(r'^\d*\.?\d*')),
                              ],
                              decoration: InputDecoration(
                                labelText: 'Protein',
                                labelStyle: TextStyle(color: Colors.grey.shade600),
                                suffixText: 'g',
                                suffixStyle: TextStyle(color: Colors.grey.shade600),
                                filled: true,
                                fillColor: Colors.grey.shade50,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(color: Colors.grey.shade200),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                      color: AppTheme.primaryColor, width: 2),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _foodCarbsController,
                              keyboardType: TextInputType.number,
                              style: TextStyle(color: Colors.grey.shade800),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                    RegExp(r'^\d*\.?\d*')),
                              ],
                              decoration: InputDecoration(
                                labelText: 'Carbs',
                                labelStyle: TextStyle(color: Colors.grey.shade600),
                                suffixText: 'g',
                                suffixStyle: TextStyle(color: Colors.grey.shade600),
                                filled: true,
                                fillColor: Colors.grey.shade50,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(color: Colors.grey.shade200),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                      color: AppTheme.primaryColor, width: 2),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _foodFatController,
                              keyboardType: TextInputType.number,
                              style: TextStyle(color: Colors.grey.shade800),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                    RegExp(r'^\d*\.?\d*')),
                              ],
                              decoration: InputDecoration(
                                labelText: 'Fat',
                                labelStyle: TextStyle(color: Colors.grey.shade600),
                                suffixText: 'g',
                                suffixStyle: TextStyle(color: Colors.grey.shade600),
                                filled: true,
                                fillColor: Colors.grey.shade50,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(color: Colors.grey.shade200),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                      color: AppTheme.primaryColor, width: 2),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Add button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            if (_foodNameController.text.isEmpty ||
                                _foodCaloriesController.text.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Please fill in food name and calories'),
                                ),
                              );
                              return;
                            }

                            final food = MealFoodItem(
                              name: _foodNameController.text,
                              calories:
                                  double.tryParse(_foodCaloriesController.text) ?? 0,
                              proteinG:
                                  double.tryParse(_foodProteinController.text) ?? 0,
                              carbsG:
                                  double.tryParse(_foodCarbsController.text) ?? 0,
                              fatG: double.tryParse(_foodFatController.text) ?? 0,
                              servingSize:
                                  double.tryParse(_foodServingController.text) ?? 1,
                              servingUnit: _foodServingUnit,
                            );

                            setState(() {
                              _foods.add(food);
                            });

                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Add Custom Food',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _saveMeal() async {
    if (!_formKey.currentState!.validate()) return;

    if (_foods.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add at least one food item'),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    final userId = ref.read(currentUserIdProvider);
    if (userId == null) {
      setState(() => _isSaving = false);
      return;
    }

    final now = DateTime.now();
    final meal = MealModel(
      id: '',
      userId: userId,
      name: _nameController.text,
      description: _descriptionController.text.isEmpty
          ? null
          : _descriptionController.text,
      mealType: _selectedMealType,
      foods: _foods,
      totalCalories: _totalCalories,
      totalProteinG: _totalProtein,
      totalCarbsG: _totalCarbs,
      totalFatG: _totalFat,
      scheduledWeekday: _selectedWeekday,
      createdAt: now,
      updatedAt: now,
    );

    final mealState = ref.read(mealPlanStateProvider.notifier);
    final mealId = await mealState.createMeal(meal);

    setState(() => _isSaving = false);

    if (mealId != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Meal saved successfully!'),
          backgroundColor: Colors.green,
        ),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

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
                      Text(
                        'Create new meal',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                        ),
                      ).animate().fadeIn(),
                      const SizedBox(height: 4),
                      Text(
                        'Add Meal',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ).animate().fadeIn(delay: 100.ms),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Content
          Expanded(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(AppConstants.paddingLG),
                children: [
                  // Meal Name
                  TextFormField(
                    controller: _nameController,
                    style: TextStyle(color: Colors.grey.shade800),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter a meal name';
                      }
                      return null;
                    },
                    decoration: InputDecoration(
                      labelText: 'Meal Name',
                      labelStyle: TextStyle(color: Colors.grey.shade600),
                      hintText: 'e.g., Healthy Breakfast Bowl',
                      hintStyle: TextStyle(color: Colors.grey.shade400),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: Colors.grey.shade200),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide:
                            BorderSide(color: AppTheme.primaryColor, width: 2),
                      ),
                    ),
                  ).animate().fadeIn(delay: 200.ms),
                  const SizedBox(height: 16),

                  // Description
                  TextFormField(
                    controller: _descriptionController,
                    maxLines: 2,
                    style: TextStyle(color: Colors.grey.shade800),
                    decoration: InputDecoration(
                      labelText: 'Description (optional)',
                      labelStyle: TextStyle(color: Colors.grey.shade600),
                      hintText: 'Add a description for your meal',
                      hintStyle: TextStyle(color: Colors.grey.shade400),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: Colors.grey.shade200),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide:
                            BorderSide(color: AppTheme.primaryColor, width: 2),
                      ),
                    ),
                  ).animate().fadeIn(delay: 300.ms),
                  const SizedBox(height: 16),

                  // Meal Type
                  DropdownButtonFormField<MealType>(
                    value: _selectedMealType,
                    decoration: InputDecoration(
                      labelText: 'Meal Type',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: Colors.grey.shade200),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide:
                            BorderSide(color: AppTheme.primaryColor, width: 2),
                      ),
                    ),
                    items: MealType.values
                        .map((type) => DropdownMenuItem(
                              value: type,
                              child: Row(
                                children: [
                                  Icon(
                                    _getMealTypeIcon(type),
                                    color: AppTheme.primaryColor,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 12),
                                  Text(type.displayName),
                                ],
                              ),
                            ))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _selectedMealType = value;
                        });
                      }
                    },
                  ).animate().fadeIn(delay: 400.ms),
                  const SizedBox(height: 16),

                  // Scheduled Weekday
                  DropdownButtonFormField<int>(
                    value: _selectedWeekday,
                    decoration: InputDecoration(
                      labelText: 'Scheduled Day',
                      labelStyle: TextStyle(color: Colors.grey.shade600),
                      prefixIcon: Icon(Icons.calendar_today, color: AppTheme.primaryColor),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: Colors.grey.shade200),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide:
                            BorderSide(color: AppTheme.primaryColor, width: 2),
                      ),
                    ),
                    items: List.generate(7, (index) {
                      final weekday = index + 1; // 1=Mon to 7=Sun
                      return DropdownMenuItem(
                        value: weekday,
                        child: Text(
                          _weekDays[index],
                          style: TextStyle(color: Colors.grey.shade800),
                        ),
                      );
                    }),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _selectedWeekday = value;
                        });
                      }
                    },
                  ).animate().fadeIn(delay: 450.ms),
                  const SizedBox(height: 24),

                  // Foods section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Foods',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.grey.shade800,
                            ),
                      ),
                      TextButton.icon(
                        onPressed: _showAddFoodDialog,
                        icon: const Icon(Icons.add),
                        label: const Text('Add Food'),
                      ),
                    ],
                  ).animate().fadeIn(delay: 500.ms),
                  const SizedBox(height: 12),

                  // Foods list
                  if (_foods.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.grey.shade200,
                          style: BorderStyle.solid,
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.restaurant_menu,
                            size: 48,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No foods added yet',
                            style:
                                Theme.of(context).textTheme.titleMedium?.copyWith(
                                      color: Colors.grey.shade600,
                                    ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Tap "Add Food" to add items to this meal',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Colors.grey.shade500,
                                    ),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(delay: 600.ms)
                  else
                    ..._foods.asMap().entries.map((entry) {
                      final index = entry.key;
                      final food = entry.value;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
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
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  Icons.fastfood_outlined,
                                  color: AppTheme.primaryColor,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      food.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 15,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${food.calories.toInt()} kcal • ${food.servingSize} ${food.servingUnit}',
                                      style: TextStyle(
                                        color: Colors.grey.shade600,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                onPressed: () {
                                  setState(() {
                                    _foods.removeAt(index);
                                  });
                                },
                                icon: Icon(
                                  Icons.delete_outline,
                                  color: Colors.red.shade400,
                                ),
                              ),
                            ],
                          ),
                        ).animate().fadeIn(delay: Duration(milliseconds: 100 * index)),
                      );
                    }),

                  const SizedBox(height: 24),

                  // Nutritional Summary
                  if (_foods.isNotEmpty) ...[
                    Text(
                      'Nutritional Summary',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.grey.shade800,
                          ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildNutrientSummary(
                              '${_totalCalories.toInt()}', 'Calories'),
                          _buildNutrientSummary(
                              '${_totalProtein.toInt()}g', 'Protein'),
                          _buildNutrientSummary(
                              '${_totalCarbs.toInt()}g', 'Carbs'),
                          _buildNutrientSummary(
                              '${_totalFat.toInt()}g', 'Fat'),
                        ],
                      ),
                    ).animate().fadeIn(delay: 700.ms),
                    const SizedBox(height: 32),
                  ],

                  // Save button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _saveMeal,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        disabledBackgroundColor:
                            AppTheme.primaryColor.withOpacity(0.6),
                      ),
                      child: _isSaving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Save Meal',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ).animate().fadeIn(delay: 800.ms),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNutrientSummary(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  IconData _getMealTypeIcon(MealType type) {
    switch (type) {
      case MealType.breakfast:
        return Icons.wb_sunny_outlined;
      case MealType.lunch:
        return Icons.lunch_dining_outlined;
      case MealType.dinner:
        return Icons.dinner_dining_outlined;
      case MealType.snack:
        return Icons.fastfood_outlined;
    }
  }
}
