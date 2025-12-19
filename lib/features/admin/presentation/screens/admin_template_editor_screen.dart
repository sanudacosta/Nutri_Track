import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../meal_plans/data/models/meal_plan_template_model.dart';

class AdminTemplateEditorScreen extends ConsumerStatefulWidget {
  final String? templateId; // null for create, non-null for edit

  const AdminTemplateEditorScreen({super.key, this.templateId});

  @override
  ConsumerState<AdminTemplateEditorScreen> createState() =>
      _AdminTemplateEditorScreenState();
}

class _AdminTemplateEditorScreenState
    extends ConsumerState<AdminTemplateEditorScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _formKey = GlobalKey<FormState>();

  // Template info controllers
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  MealPlanCategory _selectedCategory = MealPlanCategory.maintainWeight;

  // Meal data
  final List<String> _days = [
    'monday',
    'tuesday',
    'wednesday',
    'thursday',
    'friday',
    'saturday',
    'sunday',
  ];
  final List<String> _mealTypes = ['breakfast', 'lunch', 'dinner', 'snack'];

  // Store meals in a map: day -> mealType -> TemplateMeal
  Map<String, Map<String, TemplateMeal?>> _meals = {};

  bool _isLoading = false;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 7, vsync: this);
    _isEditing = widget.templateId != null;
    _initializeMealsStructure();
    if (_isEditing) {
      _loadTemplate();
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _initializeMealsStructure() {
    for (final day in _days) {
      _meals[day] = {};
      for (final mealType in _mealTypes) {
        _meals[day]![mealType] = null;
      }
    }
  }

  Future<void> _loadTemplate() async {
    if (widget.templateId == null) return;

    setState(() => _isLoading = true);
    try {
      final doc = await FirebaseFirestore.instance
          .collection('meal_plan_templates')
          .doc(widget.templateId)
          .get();

      if (doc.exists) {
        final template = MealPlanTemplateModel.fromFirestore(doc);
        _nameController.text = template.name;
        _descriptionController.text = template.description;
        _selectedCategory = template.category;

        // Load meals into the structure
        for (final meal in template.meals) {
          _meals[meal.day]![meal.mealType] = meal;
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error loading template: $e',
              style: const TextStyle(color: Colors.white),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveTemplate() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      // Collect all meals
      final List<TemplateMeal> allMeals = [];
      double totalCalories = 0;
      double totalProtein = 0;
      double totalCarbs = 0;
      double totalFat = 0;

      for (final day in _days) {
        for (final mealType in _mealTypes) {
          final meal = _meals[day]![mealType];
          if (meal != null) {
            allMeals.add(meal);
            totalCalories += meal.calories;
            totalProtein += meal.proteinG;
            totalCarbs += meal.carbsG;
            totalFat += meal.fatG;
          }
        }
      }

      if (allMeals.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Please add at least one meal',
              style: TextStyle(color: Colors.white),
            ),
            backgroundColor: Colors.orange,
          ),
        );
        setState(() => _isLoading = false);
        return;
      }

      final template = MealPlanTemplateModel(
        id: widget.templateId ?? '',
        name: _nameController.text,
        description: _descriptionController.text,
        category: _selectedCategory,
        totalDays: 7,
        avgCalories: totalCalories / 7, // Average per day
        avgProteinG: totalProtein / 7,
        avgCarbsG: totalCarbs / 7,
        avgFatG: totalFat / 7,
        meals: allMeals,
        isActive: true,
        createdAt: DateTime.now(),
      );

      if (_isEditing) {
        await FirebaseFirestore.instance
            .collection('meal_plan_templates')
            .doc(widget.templateId)
            .update({...template.toFirestore(), 'updatedAt': Timestamp.now()});
      } else {
        await FirebaseFirestore.instance
            .collection('meal_plan_templates')
            .add(template.toFirestore());
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditing
                  ? 'Template updated successfully'
                  : 'Template created successfully',
              style: const TextStyle(color: Colors.white),
            ),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error saving template: $e',
              style: const TextStyle(color: Colors.white),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _editMeal(String day, String mealType) {
    showDialog(
      context: context,
      builder: (context) => _MealEditorDialog(
        day: day,
        mealType: mealType,
        existingMeal: _meals[day]![mealType],
        onSave: (meal) {
          setState(() {
            _meals[day]![mealType] = meal;
          });
        },
      ),
    );
  }

  void _deleteMeal(String day, String mealType) {
    setState(() {
      _meals[day]![mealType] = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading && _isEditing) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: Text(
          _isEditing ? 'Edit Template' : 'Create Template',
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.black),
        elevation: 1,
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _saveTemplate,
            style: TextButton.styleFrom(
              foregroundColor: AppTheme.primaryColor,
              textStyle: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
            child: _isLoading
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppTheme.primaryColor,
                    ),
                  )
                : const Text('Save'),
          ),
        ],
      ),
      body: Theme(
        data: Theme.of(context).copyWith(
          inputDecorationTheme: Theme.of(context).inputDecorationTheme.copyWith(
            errorStyle: const TextStyle(
              color: Colors.red,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Template Info
              Container(
                color: Colors.white,
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    TextFormField(
                      controller: _nameController,
                      style: const TextStyle(color: Colors.black, fontSize: 16),
                      decoration: InputDecoration(
                        labelText: 'Template Name *',
                        labelStyle: const TextStyle(color: Colors.black87),
                        hintText: 'Enter template name...',
                        hintStyle: TextStyle(color: Colors.grey.shade500),
                        border: const OutlineInputBorder(),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: AppTheme.primaryColor,
                            width: 2,
                          ),
                        ),
                        prefixIcon: const Icon(
                          Icons.title,
                          color: Colors.black54,
                        ),
                      ),
                      validator: (value) {
                        if (value?.isEmpty ?? true) {
                          return 'Please enter a template name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descriptionController,
                      style: const TextStyle(color: Colors.black, fontSize: 16),
                      decoration: InputDecoration(
                        labelText: 'Description *',
                        labelStyle: const TextStyle(color: Colors.black87),
                        hintText: 'Enter description...',
                        hintStyle: TextStyle(color: Colors.grey.shade500),
                        border: const OutlineInputBorder(),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: AppTheme.primaryColor,
                            width: 2,
                          ),
                        ),
                        prefixIcon: const Icon(
                          Icons.description,
                          color: Colors.black54,
                        ),
                      ),
                      maxLines: 2,
                      validator: (value) {
                        if (value?.isEmpty ?? true) {
                          return 'Please enter a description';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<MealPlanCategory>(
                      value: _selectedCategory,
                      style: const TextStyle(color: Colors.black, fontSize: 16),
                      decoration: InputDecoration(
                        labelText: 'Category *',
                        labelStyle: const TextStyle(color: Colors.black87),
                        border: const OutlineInputBorder(),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: AppTheme.primaryColor,
                            width: 2,
                          ),
                        ),
                        prefixIcon: const Icon(
                          Icons.category,
                          color: Colors.black54,
                        ),
                      ),
                      dropdownColor: Colors.white,
                      items: MealPlanCategory.values
                          .map(
                            (category) => DropdownMenuItem(
                              value: category,
                              child: Text(
                                category.displayName,
                                style: const TextStyle(color: Colors.black),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _selectedCategory = value);
                        }
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),

              // Day Tabs
              Container(
                color: Colors.white,
                child: TabBar(
                  controller: _tabController,
                  isScrollable: true,
                  labelColor: AppTheme.primaryColor,
                  unselectedLabelColor: Colors.black54,
                  labelStyle: const TextStyle(fontWeight: FontWeight.w600),
                  unselectedLabelStyle: const TextStyle(
                    fontWeight: FontWeight.normal,
                  ),
                  indicatorColor: AppTheme.primaryColor,
                  indicatorWeight: 3,
                  tabs: _days
                      .map(
                        (day) => Tab(
                          text: day[0].toUpperCase() + day.substring(1, 3),
                        ),
                      )
                      .toList(),
                ),
              ),

              // Meals Content
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: _days.map((day) => _buildDayMeals(day)).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDayMeals(String day) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _mealTypes.length,
      itemBuilder: (context, index) {
        final mealType = _mealTypes[index];
        final meal = _meals[day]![mealType];

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(13),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: meal == null
              ? _buildEmptyMealCard(day, mealType)
              : _buildFilledMealCard(day, mealType, meal),
        );
      },
    );
  }

  Widget _buildEmptyMealCard(String day, String mealType) {
    return InkWell(
      onTap: () => _editMeal(day, mealType),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Icon(_getMealIcon(mealType), color: Colors.grey.shade400),
                const SizedBox(width: 12),
                Text(
                  _getMealTypeLabel(mealType),
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    color: Colors.black87,
                  ),
                ),
                const Spacer(),
                Icon(Icons.add, color: AppTheme.primaryColor),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Tap to add ${mealType.toLowerCase()}',
              style: const TextStyle(color: Colors.black54, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilledMealCard(String day, String mealType, TemplateMeal meal) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(_getMealIcon(mealType), color: AppTheme.primaryColor),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _getMealTypeLabel(mealType),
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                    Text(
                      meal.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => _editMeal(day, mealType),
                icon: const Icon(Icons.edit, size: 20),
                color: Colors.blue,
              ),
              IconButton(
                onPressed: () => _deleteMeal(day, mealType),
                icon: const Icon(Icons.delete, size: 20),
                color: Colors.red,
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Nutrition Info
          Row(
            children: [
              _buildNutritionChip(
                '${meal.calories.toInt()} cal',
                Colors.orange,
              ),
              const SizedBox(width: 8),
              _buildNutritionChip('${meal.proteinG.toInt()}g P', Colors.red),
              const SizedBox(width: 8),
              _buildNutritionChip('${meal.carbsG.toInt()}g C', Colors.blue),
              const SizedBox(width: 8),
              _buildNutritionChip('${meal.fatG.toInt()}g F', Colors.green),
            ],
          ),

          if (meal.ingredients.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              'Ingredients:',
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 12,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: meal.ingredients
                  .map(
                    (ingredient) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        ingredient,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildNutritionChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withAlpha(26),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 10, color: Colors.black87),
      ),
    );
  }

  IconData _getMealIcon(String mealType) {
    switch (mealType) {
      case 'breakfast':
        return Icons.wb_sunny;
      case 'lunch':
        return Icons.wb_cloudy;
      case 'dinner':
        return Icons.nights_stay;
      case 'snack':
        return Icons.local_cafe;
      default:
        return Icons.restaurant;
    }
  }

  String _getMealTypeLabel(String mealType) {
    return mealType[0].toUpperCase() + mealType.substring(1);
  }
}

class _MealEditorDialog extends StatefulWidget {
  final String day;
  final String mealType;
  final TemplateMeal? existingMeal;
  final Function(TemplateMeal) onSave;

  const _MealEditorDialog({
    required this.day,
    required this.mealType,
    this.existingMeal,
    required this.onSave,
  });

  @override
  State<_MealEditorDialog> createState() => _MealEditorDialogState();
}

class _MealEditorDialogState extends State<_MealEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _caloriesController;
  late TextEditingController _proteinController;
  late TextEditingController _carbsController;
  late TextEditingController _fatController;
  late TextEditingController _ingredientsController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.existingMeal?.name ?? '',
    );
    _descriptionController = TextEditingController(
      text: widget.existingMeal?.description ?? '',
    );
    _caloriesController = TextEditingController(
      text: widget.existingMeal?.calories.toString() ?? '0',
    );
    _proteinController = TextEditingController(
      text: widget.existingMeal?.proteinG.toString() ?? '0',
    );
    _carbsController = TextEditingController(
      text: widget.existingMeal?.carbsG.toString() ?? '0',
    );
    _fatController = TextEditingController(
      text: widget.existingMeal?.fatG.toString() ?? '0',
    );
    _ingredientsController = TextEditingController(
      text: widget.existingMeal?.ingredients.join(', ') ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatController.dispose();
    _ingredientsController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final meal = TemplateMeal(
      day: widget.day,
      mealType: widget.mealType,
      name: _nameController.text,
      description: _descriptionController.text.isEmpty
          ? null
          : _descriptionController.text,
      calories: double.tryParse(_caloriesController.text) ?? 0,
      proteinG: double.tryParse(_proteinController.text) ?? 0,
      carbsG: double.tryParse(_carbsController.text) ?? 0,
      fatG: double.tryParse(_fatController.text) ?? 0,
      ingredients: _ingredientsController.text
          .split(',')
          .map((i) => i.trim())
          .where((i) => i.isNotEmpty)
          .toList(),
    );

    widget.onSave(meal);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        '${widget.existingMeal == null ? 'Add' : 'Edit'} ${widget.mealType[0].toUpperCase() + widget.mealType.substring(1)}',
        style: const TextStyle(color: Colors.black),
      ),
      content: SizedBox(
        width: 400,
        child: Theme(
          data: Theme.of(context).copyWith(
            inputDecorationTheme: Theme.of(context).inputDecorationTheme
                .copyWith(
                  errorStyle: const TextStyle(
                    color: Colors.red,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
          ),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: _nameController,
                    style: const TextStyle(color: Colors.black, fontSize: 16),
                    decoration: InputDecoration(
                      labelText: 'Meal Name *',
                      labelStyle: const TextStyle(color: Colors.black87),
                      hintText: 'e.g., Scrambled Eggs with Toast',
                      hintStyle: TextStyle(color: Colors.grey.shade500),
                      border: const OutlineInputBorder(),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                          color: AppTheme.primaryColor,
                          width: 2,
                        ),
                      ),
                    ),
                    validator: (value) =>
                        value?.isEmpty == true ? 'Required' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _descriptionController,
                    style: const TextStyle(color: Colors.black, fontSize: 16),
                    decoration: InputDecoration(
                      labelText: 'Description (optional)',
                      labelStyle: const TextStyle(color: Colors.black87),
                      hintText: 'Enter meal description...',
                      hintStyle: TextStyle(color: Colors.grey.shade500),
                      border: const OutlineInputBorder(),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                          color: AppTheme.primaryColor,
                          width: 2,
                        ),
                      ),
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _caloriesController,
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 16,
                          ),
                          decoration: InputDecoration(
                            labelText: 'Calories',
                            labelStyle: const TextStyle(color: Colors.black87),
                            border: const OutlineInputBorder(),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: AppTheme.primaryColor,
                                width: 2,
                              ),
                            ),
                          ),
                          keyboardType: TextInputType.number,
                          validator: (value) =>
                              double.tryParse(value ?? '') == null
                              ? 'Invalid number'
                              : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _proteinController,
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 16,
                          ),
                          decoration: InputDecoration(
                            labelText: 'Protein (g)',
                            labelStyle: const TextStyle(color: Colors.black87),
                            border: const OutlineInputBorder(),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: AppTheme.primaryColor,
                                width: 2,
                              ),
                            ),
                          ),
                          keyboardType: TextInputType.number,
                          validator: (value) =>
                              double.tryParse(value ?? '') == null
                              ? 'Invalid number'
                              : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _carbsController,
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 16,
                          ),
                          decoration: InputDecoration(
                            labelText: 'Carbs (g)',
                            labelStyle: const TextStyle(color: Colors.black87),
                            border: const OutlineInputBorder(),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: AppTheme.primaryColor,
                                width: 2,
                              ),
                            ),
                          ),
                          keyboardType: TextInputType.number,
                          validator: (value) =>
                              double.tryParse(value ?? '') == null
                              ? 'Invalid number'
                              : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _fatController,
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 16,
                          ),
                          decoration: InputDecoration(
                            labelText: 'Fat (g)',
                            labelStyle: const TextStyle(color: Colors.black87),
                            border: const OutlineInputBorder(),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: AppTheme.primaryColor,
                                width: 2,
                              ),
                            ),
                          ),
                          keyboardType: TextInputType.number,
                          validator: (value) =>
                              double.tryParse(value ?? '') == null
                              ? 'Invalid number'
                              : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _ingredientsController,
                    style: const TextStyle(color: Colors.black, fontSize: 16),
                    decoration: InputDecoration(
                      labelText: 'Ingredients',
                      labelStyle: const TextStyle(color: Colors.black87),
                      hintText: 'eggs, butter, bread, salt (comma separated)',
                      hintStyle: TextStyle(color: Colors.grey.shade500),
                      border: const OutlineInputBorder(),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                          color: AppTheme.primaryColor,
                          width: 2,
                        ),
                      ),
                    ),
                    maxLines: 3,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          style: TextButton.styleFrom(foregroundColor: Colors.grey.shade600),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _save,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primaryColor,
            foregroundColor: Colors.white,
          ),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
