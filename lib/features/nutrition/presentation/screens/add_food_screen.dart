import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../shared/presentation/providers/user_provider.dart';
import '../../data/models/food_entry_model.dart';
import '../providers/nutrition_provider.dart';
import '../providers/plate_provider.dart';

class AddFoodScreen extends ConsumerStatefulWidget {
  final MealType? preselectedMealType;

  const AddFoodScreen({super.key, this.preselectedMealType});

  @override
  ConsumerState<AddFoodScreen> createState() => _AddFoodScreenState();
}

class _AddFoodScreenState extends ConsumerState<AddFoodScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _formKey = GlobalKey<FormState>();
  
  // Form controllers
  final _nameController = TextEditingController();
  final _caloriesController = TextEditingController();
  final _proteinController = TextEditingController();
  final _carbsController = TextEditingController();
  final _fatController = TextEditingController();
  final _servingSizeController = TextEditingController(text: '1');
  final _searchController = TextEditingController();
  
  MealType _selectedMealType = MealType.breakfast;
  String _servingUnit = 'serving';
  bool _isLoading = false;

  final List<String> _servingUnits = [
    'serving',
    'g',
    'oz',
    'cup',
    'tbsp',
    'tsp',
    'piece',
    'slice',
    'bowl',
  ];

  // Quick add foods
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

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    if (widget.preselectedMealType != null) {
      _selectedMealType = widget.preselectedMealType!;
    } else {
      _setMealTypeByTime();
    }
    // Set the plate meal type
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(plateProvider.notifier).setMealType(_selectedMealType.displayName);
    });
  }

  void _setMealTypeByTime() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 10) {
      _selectedMealType = MealType.breakfast;
    } else if (hour >= 10 && hour < 14) {
      _selectedMealType = MealType.lunch;
    } else if (hour >= 14 && hour < 17) {
      _selectedMealType = MealType.snack;
    } else {
      _selectedMealType = MealType.dinner;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nameController.dispose();
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatController.dispose();
    _servingSizeController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _addFood() async {
    if (!_formKey.currentState!.validate()) return;

    // Add to plate instead of directly saving
    final plateItem = PlateItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      calories: double.parse(_caloriesController.text),
      protein: double.tryParse(_proteinController.text) ?? 0,
      carbs: double.tryParse(_carbsController.text) ?? 0,
      fat: double.tryParse(_fatController.text) ?? 0,
      servingSize: double.tryParse(_servingSizeController.text) ?? 1,
      servingUnit: _servingUnit,
    );

    ref.read(plateProvider.notifier).addItem(plateItem);

    // Clear the form
    _nameController.clear();
    _caloriesController.clear();
    _proteinController.clear();
    _carbsController.clear();
    _fatController.clear();
    _servingSizeController.text = '1';

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${plateItem.name} added to plate'),
          backgroundColor: AppTheme.primaryColor,
          action: SnackBarAction(
            label: 'View Plate',
            textColor: Colors.white,
            onPressed: () => context.push('/plate'),
          ),
        ),
      );
    }
  }

  Future<void> _quickAdd(Map<String, dynamic> food) async {
    // Add to plate instead of directly saving
    final plateItem = PlateItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: food['name'],
      calories: (food['calories'] as num).toDouble(),
      protein: (food['protein'] as num).toDouble(),
      carbs: (food['carbs'] as num).toDouble(),
      fat: (food['fat'] as num).toDouble(),
      servingSize: 1,
      servingUnit: 'serving',
    );

    ref.read(plateProvider.notifier).addItem(plateItem);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${food['name']} added to plate'),
          backgroundColor: AppTheme.primaryColor,
          action: SnackBarAction(
            label: 'View Plate',
            textColor: Colors.white,
            onPressed: () => context.push('/plate'),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final plate = ref.watch(plateProvider);

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: Colors.black87),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'Add Food',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppTheme.primaryColor,
          unselectedLabelColor: Colors.grey.shade600,
          indicatorColor: AppTheme.primaryColor,
          tabs: const [
            Tab(text: 'Quick Add'),
            Tab(text: 'Search'),
            Tab(text: 'Custom'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Meal type selector
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Meal',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: MealType.values.map((type) {
                      final isSelected = _selectedMealType == type;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(type.displayName),
                          selected: isSelected,
                          onSelected: (selected) {
                            if (selected) {
                              setState(() => _selectedMealType = type);
                              ref.read(plateProvider.notifier).setMealType(type.displayName);
                            }
                          },
                          selectedColor: AppTheme.primaryColor.withOpacity(0.2),
                          backgroundColor: Colors.grey.shade100,
                          labelStyle: TextStyle(
                            color: isSelected ? AppTheme.primaryColor : Colors.grey.shade700,
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                          ),
                          side: BorderSide(
                            color: isSelected ? AppTheme.primaryColor : Colors.transparent,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          // Tab content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildQuickAddTab(),
                _buildSearchTab(),
                _buildCustomTab(),
              ],
            ),
          ),
        ],
      ),
      // Plate FAB
      floatingActionButton: plate.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: () => context.push('/plate'),
              backgroundColor: AppTheme.primaryColor,
              icon: const Icon(Icons.restaurant, color: Colors.white),
              label: Text(
                'View Plate (${plate.itemCount})',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildQuickAddTab() {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.3,
      ),
      itemCount: _quickAddFoods.length,
      itemBuilder: (context, index) {
        final food = _quickAddFoods[index];
        return InkWell(
          onTap: _isLoading ? null : () => _quickAdd(food),
          onLongPress: () => _showFavoriteDialog(food),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      food['icon'],
                      style: const TextStyle(fontSize: 24),
                    ),
                    const Spacer(),
                    Icon(
                      Icons.add_circle_outline_rounded,
                      color: AppTheme.primaryColor,
                      size: 24,
                    ),
                  ],
                ),
                const Spacer(),
                Text(
                  food['name'],
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  '${food['calories']} kcal',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showFavoriteDialog(Map<String, dynamic> food) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Text(food['icon'], style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                food['name'],
                style: const TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
        content: const Text('Would you like to add this food to your favorites?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              _addToFavorites(food);
              Navigator.pop(context);
            },
            icon: const Icon(Icons.favorite, size: 18),
            label: const Text('Add to Favorites'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade400,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _addToFavorites(Map<String, dynamic> food) async {
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;
    
    final now = DateTime.now();
    final entry = FoodEntryModel(
      id: 'fav_${now.millisecondsSinceEpoch}',
      userId: userId,
      name: food['name'] as String,
      calories: (food['calories'] as num).toDouble(),
      proteinG: (food['protein'] as num).toDouble(),
      carbsG: (food['carbs'] as num).toDouble(),
      fatG: (food['fat'] as num).toDouble(),
      servingSize: 1,
      servingUnit: 'serving',
      mealType: _selectedMealType,
      loggedAt: now,
      createdAt: now,
      isFavorite: true,
    );

    final repository = ref.read(nutritionRepositoryProvider);
    
    await repository.addFoodEntry(userId, entry);
    // Refresh favorites
    ref.invalidate(favoriteFoodsProvider);
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${food['name']} added to favorites!'),
          backgroundColor: Colors.red.shade400,
        ),
      );
    }
  }

  Widget _buildSearchTab() {
    final favoriteFoods = ref.watch(favoriteFoodsProvider);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search foods...',
                    hintStyle: TextStyle(color: Colors.grey.shade400),
                    prefixIcon: Icon(Icons.search_rounded, color: Colors.grey.shade400),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  ),
                  style: const TextStyle(color: Colors.black87),
                  onSubmitted: (value) {
                    // TODO: Implement food database search
                  },
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.info_outline, size: 16, color: Colors.grey.shade500),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Long-press on Quick Add foods to add them to favorites',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade500,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        // Favorites header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Icon(Icons.favorite, size: 20, color: Colors.red.shade400),
              const SizedBox(width: 8),
              Text(
                'Your Favorites',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade800,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: favoriteFoods.when(
            data: (foods) {
              if (foods.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.favorite_border_rounded,
                        size: 64,
                        color: Colors.grey.shade300,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No favorites yet',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Long-press foods in Quick Add to favorite them',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: foods.length,
                itemBuilder: (context, index) {
                  final food = foods[index];
                  return _buildFoodListTile(food);
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Error: $e')),
          ),
        ),
      ],
    );
  }

  Widget _buildFoodListTile(FoodEntryModel food) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        title: Text(
          food.name,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        subtitle: Text(
          '${food.calories.toInt()} kcal • P: ${food.proteinG.toInt()}g • C: ${food.carbsG.toInt()}g • F: ${food.fatG.toInt()}g',
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(
                Icons.favorite,
                color: Colors.red.shade400,
              ),
              onPressed: () async {
                await ref.read(nutritionStateProvider.notifier).toggleFavorite(food.id, false);
                ref.invalidate(favoriteFoodsProvider);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${food.name} removed from favorites'),
                      backgroundColor: Colors.grey.shade700,
                    ),
                  );
                }
              },
            ),
            IconButton(
              icon: Icon(Icons.add_circle_rounded, color: AppTheme.primaryColor),
              onPressed: () => _quickAdd({
                'name': food.name,
                'calories': food.calories,
                'protein': food.proteinG,
                'carbs': food.carbsG,
                'fat': food.fatG,
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Food name
            _buildTextInput(
              controller: _nameController,
              label: 'Food Name',
              hint: 'e.g. Grilled Chicken Salad',
              icon: Icons.restaurant_rounded,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter food name';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            // Serving size row
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: _buildTextInput(
                    controller: _servingSizeController,
                    label: 'Serving Size',
                    hint: '1',
                    icon: Icons.straighten_rounded,
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Unit',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _servingUnit,
                            isExpanded: true,
                            items: _servingUnits.map((unit) {
                              return DropdownMenuItem(
                                value: unit,
                                child: Text(unit),
                              );
                            }).toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _servingUnit = value);
                              }
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            Text(
              'Nutrition Facts',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.grey.shade800,
              ),
            ),
            const SizedBox(height: 12),

            // Calories
            _buildTextInput(
              controller: _caloriesController,
              label: 'Calories',
              hint: '0',
              icon: Icons.local_fire_department_rounded,
              keyboardType: TextInputType.number,
              suffixText: 'kcal',
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter calories';
                }
                if (double.tryParse(value) == null) {
                  return 'Invalid number';
                }
                return null;
              },
            ),

            const SizedBox(height: 12),

            // Macros row
            Row(
              children: [
                Expanded(
                  child: _buildTextInput(
                    controller: _proteinController,
                    label: 'Protein',
                    hint: '0',
                    keyboardType: TextInputType.number,
                    suffixText: 'g',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildTextInput(
                    controller: _carbsController,
                    label: 'Carbs',
                    hint: '0',
                    keyboardType: TextInputType.number,
                    suffixText: 'g',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildTextInput(
                    controller: _fatController,
                    label: 'Fat',
                    hint: '0',
                    keyboardType: TextInputType.number,
                    suffixText: 'g',
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Add button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _addFood,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Add Food',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextInput({
    required TextEditingController controller,
    required String label,
    required String hint,
    IconData? icon,
    TextInputType? keyboardType,
    String? suffixText,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade800,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            validator: validator,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: Colors.grey.shade400),
              prefixIcon: icon != null
                  ? Icon(icon, color: AppTheme.primaryColor)
                  : null,
              suffixText: suffixText,
              suffixStyle: TextStyle(
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
            style: const TextStyle(
              fontSize: 16,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }
}
