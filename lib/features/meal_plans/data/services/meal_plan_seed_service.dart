import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/meal_plan_template_model.dart';

/// Service to seed meal plan templates into Firestore
/// Run this once to populate the database with sample meal plans
class MealPlanSeedService {
  final FirebaseFirestore _firestore;

  MealPlanSeedService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _templatesCollection =>
      _firestore.collection('meal_plan_templates');

  /// Seeds all meal plan templates
  Future<void> seedAllTemplates() async {
    // Check if templates already exist
    final existing = await _templatesCollection.limit(1).get();
    if (existing.docs.isNotEmpty) {
      print('Templates already exist. Skipping seed.');
      return;
    }

    final templates = [
      ..._muscleBuilding(),
      ..._weightLoss(),
      ..._maintainWeight(),
      ..._keto(),
      ..._vegetarian(),
      ..._heartHealthy(),
    ];

    final batch = _firestore.batch();
    for (final template in templates) {
      final docRef = _templatesCollection.doc();
      batch.set(docRef, template.toFirestore());
    }
    await batch.commit();
    print('Seeded ${templates.length} meal plan templates.');
  }

  // ==================== MUSCLE BUILDING ====================
  List<MealPlanTemplateModel> _muscleBuilding() {
    return [
      MealPlanTemplateModel(
        id: '',
        name: 'High Protein Muscle Gain',
        description: 'Optimized for muscle growth with high protein and moderate carbs',
        category: MealPlanCategory.muscleBuilding,
        totalDays: 7,
        avgCalories: 2800,
        avgProteinG: 180,
        avgCarbsG: 300,
        avgFatG: 85,
        isActive: true,
        createdAt: DateTime.now(),
        meals: [
          // Monday
          TemplateMeal(day: 'monday', mealType: 'breakfast', name: 'Protein Oatmeal Bowl', calories: 550, proteinG: 40, carbsG: 60, fatG: 15, ingredients: ['oats', 'whey protein', 'banana', 'almond butter', 'milk']),
          TemplateMeal(day: 'monday', mealType: 'lunch', name: 'Grilled Chicken & Rice', calories: 750, proteinG: 55, carbsG: 80, fatG: 18, ingredients: ['chicken breast', 'brown rice', 'broccoli', 'olive oil']),
          TemplateMeal(day: 'monday', mealType: 'dinner', name: 'Salmon with Sweet Potato', calories: 700, proteinG: 45, carbsG: 65, fatG: 25, ingredients: ['salmon fillet', 'sweet potato', 'asparagus', 'lemon']),
          TemplateMeal(day: 'monday', mealType: 'snack', name: 'Greek Yogurt Parfait', calories: 350, proteinG: 25, carbsG: 40, fatG: 8, ingredients: ['greek yogurt', 'granola', 'berries', 'honey']),
          // Tuesday
          TemplateMeal(day: 'tuesday', mealType: 'breakfast', name: 'Egg White Omelette', calories: 500, proteinG: 45, carbsG: 30, fatG: 20, ingredients: ['egg whites', 'spinach', 'mushrooms', 'whole wheat toast', 'avocado']),
          TemplateMeal(day: 'tuesday', mealType: 'lunch', name: 'Turkey Quinoa Bowl', calories: 700, proteinG: 50, carbsG: 75, fatG: 20, ingredients: ['ground turkey', 'quinoa', 'black beans', 'corn', 'salsa']),
          TemplateMeal(day: 'tuesday', mealType: 'dinner', name: 'Lean Beef Stir Fry', calories: 750, proteinG: 55, carbsG: 70, fatG: 25, ingredients: ['lean beef strips', 'jasmine rice', 'bell peppers', 'snap peas', 'soy sauce']),
          TemplateMeal(day: 'tuesday', mealType: 'snack', name: 'Protein Shake & Nuts', calories: 400, proteinG: 35, carbsG: 25, fatG: 18, ingredients: ['whey protein', 'almond milk', 'mixed nuts']),
          // Wednesday
          TemplateMeal(day: 'wednesday', mealType: 'breakfast', name: 'Cottage Cheese Pancakes', calories: 520, proteinG: 42, carbsG: 55, fatG: 14, ingredients: ['cottage cheese', 'oat flour', 'eggs', 'blueberries', 'maple syrup']),
          TemplateMeal(day: 'wednesday', mealType: 'lunch', name: 'Tuna Pasta Salad', calories: 680, proteinG: 48, carbsG: 72, fatG: 18, ingredients: ['tuna', 'whole wheat pasta', 'olive oil', 'cherry tomatoes', 'cucumber']),
          TemplateMeal(day: 'wednesday', mealType: 'dinner', name: 'Chicken Breast & Veggies', calories: 720, proteinG: 58, carbsG: 60, fatG: 22, ingredients: ['chicken breast', 'roasted potatoes', 'green beans', 'garlic butter']),
          TemplateMeal(day: 'wednesday', mealType: 'snack', name: 'Protein Bar & Banana', calories: 380, proteinG: 28, carbsG: 45, fatG: 10, ingredients: ['protein bar', 'banana']),
          // Thursday
          TemplateMeal(day: 'thursday', mealType: 'breakfast', name: 'Scrambled Eggs & Toast', calories: 550, proteinG: 38, carbsG: 45, fatG: 24, ingredients: ['whole eggs', 'whole grain bread', 'cheese', 'tomatoes']),
          TemplateMeal(day: 'thursday', mealType: 'lunch', name: 'Grilled Fish Tacos', calories: 720, proteinG: 52, carbsG: 68, fatG: 22, ingredients: ['tilapia', 'corn tortillas', 'cabbage slaw', 'lime crema']),
          TemplateMeal(day: 'thursday', mealType: 'dinner', name: 'Pork Tenderloin Dinner', calories: 700, proteinG: 50, carbsG: 65, fatG: 24, ingredients: ['pork tenderloin', 'mashed potatoes', 'steamed broccoli']),
          TemplateMeal(day: 'thursday', mealType: 'snack', name: 'Cottage Cheese & Fruit', calories: 320, proteinG: 28, carbsG: 35, fatG: 6, ingredients: ['cottage cheese', 'pineapple', 'peaches']),
          // Friday
          TemplateMeal(day: 'friday', mealType: 'breakfast', name: 'Protein Smoothie Bowl', calories: 530, proteinG: 40, carbsG: 62, fatG: 14, ingredients: ['protein powder', 'frozen berries', 'banana', 'granola', 'chia seeds']),
          TemplateMeal(day: 'friday', mealType: 'lunch', name: 'Chicken Caesar Wrap', calories: 700, proteinG: 48, carbsG: 58, fatG: 28, ingredients: ['grilled chicken', 'whole wheat wrap', 'romaine', 'parmesan', 'caesar dressing']),
          TemplateMeal(day: 'friday', mealType: 'dinner', name: 'Shrimp & Pasta', calories: 750, proteinG: 52, carbsG: 80, fatG: 22, ingredients: ['shrimp', 'whole wheat pasta', 'garlic', 'olive oil', 'parsley']),
          TemplateMeal(day: 'friday', mealType: 'snack', name: 'Hard Boiled Eggs', calories: 300, proteinG: 24, carbsG: 4, fatG: 20, ingredients: ['eggs', 'salt', 'pepper']),
          // Saturday
          TemplateMeal(day: 'saturday', mealType: 'breakfast', name: 'Breakfast Burrito', calories: 600, proteinG: 42, carbsG: 52, fatG: 24, ingredients: ['eggs', 'turkey sausage', 'cheese', 'whole wheat tortilla', 'salsa']),
          TemplateMeal(day: 'saturday', mealType: 'lunch', name: 'Steak Salad', calories: 680, proteinG: 55, carbsG: 30, fatG: 38, ingredients: ['sirloin steak', 'mixed greens', 'cherry tomatoes', 'feta', 'balsamic']),
          TemplateMeal(day: 'saturday', mealType: 'dinner', name: 'BBQ Chicken & Corn', calories: 780, proteinG: 58, carbsG: 75, fatG: 26, ingredients: ['chicken thighs', 'bbq sauce', 'corn on cob', 'coleslaw']),
          TemplateMeal(day: 'saturday', mealType: 'snack', name: 'Jerky & Trail Mix', calories: 380, proteinG: 28, carbsG: 30, fatG: 16, ingredients: ['beef jerky', 'trail mix']),
          // Sunday
          TemplateMeal(day: 'sunday', mealType: 'breakfast', name: 'French Toast Protein', calories: 560, proteinG: 38, carbsG: 65, fatG: 16, ingredients: ['whole grain bread', 'eggs', 'protein powder', 'cinnamon', 'berries']),
          TemplateMeal(day: 'sunday', mealType: 'lunch', name: 'Lamb Kebabs & Rice', calories: 750, proteinG: 52, carbsG: 72, fatG: 28, ingredients: ['lamb', 'basmati rice', 'cucumber salad', 'tzatziki']),
          TemplateMeal(day: 'sunday', mealType: 'dinner', name: 'Roast Chicken Dinner', calories: 720, proteinG: 56, carbsG: 62, fatG: 26, ingredients: ['whole chicken', 'roasted vegetables', 'gravy']),
          TemplateMeal(day: 'sunday', mealType: 'snack', name: 'Casein Shake', calories: 300, proteinG: 30, carbsG: 15, fatG: 8, ingredients: ['casein protein', 'almond milk', 'peanut butter']),
        ],
      ),
    ];
  }

  // ==================== WEIGHT LOSS ====================
  List<MealPlanTemplateModel> _weightLoss() {
    return [
      MealPlanTemplateModel(
        id: '',
        name: 'Calorie Deficit Plan',
        description: 'Balanced low-calorie meals for sustainable weight loss',
        category: MealPlanCategory.weightLoss,
        totalDays: 7,
        avgCalories: 1500,
        avgProteinG: 100,
        avgCarbsG: 130,
        avgFatG: 55,
        isActive: true,
        createdAt: DateTime.now(),
        meals: [
          // Monday
          TemplateMeal(day: 'monday', mealType: 'breakfast', name: 'Veggie Egg White Omelette', calories: 280, proteinG: 24, carbsG: 15, fatG: 12, ingredients: ['egg whites', 'spinach', 'tomatoes', 'feta cheese']),
          TemplateMeal(day: 'monday', mealType: 'lunch', name: 'Grilled Chicken Salad', calories: 420, proteinG: 38, carbsG: 25, fatG: 18, ingredients: ['chicken breast', 'mixed greens', 'cucumber', 'light vinaigrette']),
          TemplateMeal(day: 'monday', mealType: 'dinner', name: 'Baked Cod & Vegetables', calories: 380, proteinG: 35, carbsG: 28, fatG: 12, ingredients: ['cod fillet', 'zucchini', 'bell peppers', 'lemon']),
          TemplateMeal(day: 'monday', mealType: 'snack', name: 'Apple & Almond Butter', calories: 180, proteinG: 4, carbsG: 22, fatG: 10, ingredients: ['apple', 'almond butter']),
          // Tuesday
          TemplateMeal(day: 'tuesday', mealType: 'breakfast', name: 'Greek Yogurt Bowl', calories: 300, proteinG: 22, carbsG: 35, fatG: 8, ingredients: ['non-fat greek yogurt', 'berries', 'honey', 'chia seeds']),
          TemplateMeal(day: 'tuesday', mealType: 'lunch', name: 'Turkey Lettuce Wraps', calories: 380, proteinG: 32, carbsG: 18, fatG: 20, ingredients: ['ground turkey', 'lettuce cups', 'water chestnuts', 'hoisin sauce']),
          TemplateMeal(day: 'tuesday', mealType: 'dinner', name: 'Shrimp Cauliflower Rice', calories: 350, proteinG: 30, carbsG: 20, fatG: 16, ingredients: ['shrimp', 'cauliflower rice', 'peas', 'carrots', 'soy sauce']),
          TemplateMeal(day: 'tuesday', mealType: 'snack', name: 'Cucumber & Hummus', calories: 150, proteinG: 5, carbsG: 15, fatG: 8, ingredients: ['cucumber', 'hummus']),
          // Wednesday
          TemplateMeal(day: 'wednesday', mealType: 'breakfast', name: 'Overnight Oats', calories: 320, proteinG: 14, carbsG: 48, fatG: 8, ingredients: ['oats', 'almond milk', 'chia seeds', 'berries']),
          TemplateMeal(day: 'wednesday', mealType: 'lunch', name: 'Tuna Stuffed Avocado', calories: 400, proteinG: 28, carbsG: 12, fatG: 28, ingredients: ['tuna', 'avocado', 'celery', 'lemon juice']),
          TemplateMeal(day: 'wednesday', mealType: 'dinner', name: 'Chicken Vegetable Soup', calories: 320, proteinG: 30, carbsG: 28, fatG: 10, ingredients: ['chicken breast', 'mixed vegetables', 'chicken broth', 'herbs']),
          TemplateMeal(day: 'wednesday', mealType: 'snack', name: 'Protein Shake', calories: 200, proteinG: 25, carbsG: 10, fatG: 5, ingredients: ['whey protein', 'water', 'ice']),
          // Thursday
          TemplateMeal(day: 'thursday', mealType: 'breakfast', name: 'Avocado Toast', calories: 310, proteinG: 12, carbsG: 30, fatG: 18, ingredients: ['whole grain bread', 'avocado', 'egg', 'everything seasoning']),
          TemplateMeal(day: 'thursday', mealType: 'lunch', name: 'Asian Chicken Salad', calories: 400, proteinG: 35, carbsG: 28, fatG: 16, ingredients: ['chicken', 'cabbage', 'edamame', 'mandarin oranges', 'sesame dressing']),
          TemplateMeal(day: 'thursday', mealType: 'dinner', name: 'Grilled Salmon & Asparagus', calories: 420, proteinG: 38, carbsG: 15, fatG: 24, ingredients: ['salmon', 'asparagus', 'lemon', 'dill']),
          TemplateMeal(day: 'thursday', mealType: 'snack', name: 'Celery & PB', calories: 160, proteinG: 6, carbsG: 8, fatG: 12, ingredients: ['celery', 'peanut butter']),
          // Friday
          TemplateMeal(day: 'friday', mealType: 'breakfast', name: 'Smoothie Green', calories: 280, proteinG: 20, carbsG: 35, fatG: 6, ingredients: ['spinach', 'banana', 'protein powder', 'almond milk']),
          TemplateMeal(day: 'friday', mealType: 'lunch', name: 'Quinoa Buddha Bowl', calories: 420, proteinG: 18, carbsG: 52, fatG: 16, ingredients: ['quinoa', 'chickpeas', 'roasted veggies', 'tahini dressing']),
          TemplateMeal(day: 'friday', mealType: 'dinner', name: 'Turkey Meatballs & Zoodles', calories: 380, proteinG: 35, carbsG: 20, fatG: 18, ingredients: ['turkey meatballs', 'zucchini noodles', 'marinara sauce']),
          TemplateMeal(day: 'friday', mealType: 'snack', name: 'Mixed Berries', calories: 100, proteinG: 2, carbsG: 24, fatG: 1, ingredients: ['strawberries', 'blueberries', 'raspberries']),
          // Saturday
          TemplateMeal(day: 'saturday', mealType: 'breakfast', name: 'Veggie Frittata', calories: 300, proteinG: 22, carbsG: 12, fatG: 18, ingredients: ['eggs', 'bell peppers', 'onions', 'spinach', 'cheese']),
          TemplateMeal(day: 'saturday', mealType: 'lunch', name: 'Mediterranean Plate', calories: 400, proteinG: 20, carbsG: 35, fatG: 22, ingredients: ['hummus', 'falafel', 'pita', 'cucumber', 'tomatoes']),
          TemplateMeal(day: 'saturday', mealType: 'dinner', name: 'Grilled Chicken Breast', calories: 400, proteinG: 42, carbsG: 25, fatG: 14, ingredients: ['chicken breast', 'roasted brussels sprouts', 'quinoa']),
          TemplateMeal(day: 'saturday', mealType: 'snack', name: 'Rice Cakes & Cottage Cheese', calories: 150, proteinG: 12, carbsG: 18, fatG: 3, ingredients: ['rice cakes', 'low-fat cottage cheese']),
          // Sunday
          TemplateMeal(day: 'sunday', mealType: 'breakfast', name: 'Protein Pancakes', calories: 320, proteinG: 28, carbsG: 35, fatG: 8, ingredients: ['protein powder', 'oats', 'egg whites', 'banana']),
          TemplateMeal(day: 'sunday', mealType: 'lunch', name: 'Chicken Wrap', calories: 420, proteinG: 35, carbsG: 38, fatG: 14, ingredients: ['grilled chicken', 'whole wheat wrap', 'lettuce', 'tomato', 'light mayo']),
          TemplateMeal(day: 'sunday', mealType: 'dinner', name: 'Baked Tilapia', calories: 360, proteinG: 38, carbsG: 22, fatG: 12, ingredients: ['tilapia', 'roasted sweet potato', 'steamed broccoli']),
          TemplateMeal(day: 'sunday', mealType: 'snack', name: 'Edamame', calories: 150, proteinG: 12, carbsG: 12, fatG: 6, ingredients: ['edamame', 'sea salt']),
        ],
      ),
    ];
  }

  // ==================== MAINTAIN WEIGHT ====================
  List<MealPlanTemplateModel> _maintainWeight() {
    return [
      MealPlanTemplateModel(
        id: '',
        name: 'Balanced Maintenance',
        description: 'Well-balanced meals to maintain your current healthy weight',
        category: MealPlanCategory.maintainWeight,
        totalDays: 7,
        avgCalories: 2000,
        avgProteinG: 120,
        avgCarbsG: 220,
        avgFatG: 70,
        isActive: true,
        createdAt: DateTime.now(),
        meals: [
          // Monday
          TemplateMeal(day: 'monday', mealType: 'breakfast', name: 'Classic Oatmeal', calories: 400, proteinG: 15, carbsG: 60, fatG: 12, ingredients: ['oats', 'milk', 'banana', 'walnuts', 'honey']),
          TemplateMeal(day: 'monday', mealType: 'lunch', name: 'Chicken Grain Bowl', calories: 550, proteinG: 40, carbsG: 55, fatG: 18, ingredients: ['chicken', 'brown rice', 'black beans', 'corn', 'avocado']),
          TemplateMeal(day: 'monday', mealType: 'dinner', name: 'Pasta Primavera', calories: 580, proteinG: 22, carbsG: 75, fatG: 20, ingredients: ['whole wheat pasta', 'mixed vegetables', 'olive oil', 'parmesan']),
          TemplateMeal(day: 'monday', mealType: 'snack', name: 'Trail Mix', calories: 250, proteinG: 8, carbsG: 25, fatG: 15, ingredients: ['mixed nuts', 'dried fruit', 'dark chocolate chips']),
          // Tuesday
          TemplateMeal(day: 'tuesday', mealType: 'breakfast', name: 'Eggs & Toast', calories: 420, proteinG: 22, carbsG: 40, fatG: 20, ingredients: ['eggs', 'whole grain toast', 'butter', 'orange juice']),
          TemplateMeal(day: 'tuesday', mealType: 'lunch', name: 'Turkey Sandwich', calories: 520, proteinG: 35, carbsG: 50, fatG: 18, ingredients: ['turkey breast', 'whole grain bread', 'lettuce', 'tomato', 'mustard']),
          TemplateMeal(day: 'tuesday', mealType: 'dinner', name: 'Grilled Steak & Potatoes', calories: 620, proteinG: 45, carbsG: 50, fatG: 28, ingredients: ['ribeye steak', 'baked potato', 'sour cream', 'green beans']),
          TemplateMeal(day: 'tuesday', mealType: 'snack', name: 'Fruit & Cheese', calories: 220, proteinG: 10, carbsG: 25, fatG: 10, ingredients: ['apple', 'cheddar cheese']),
          // Wednesday
          TemplateMeal(day: 'wednesday', mealType: 'breakfast', name: 'Smoothie Bowl', calories: 380, proteinG: 18, carbsG: 55, fatG: 12, ingredients: ['frozen berries', 'banana', 'yogurt', 'granola']),
          TemplateMeal(day: 'wednesday', mealType: 'lunch', name: 'Salmon Salad', calories: 500, proteinG: 38, carbsG: 30, fatG: 28, ingredients: ['salmon', 'mixed greens', 'avocado', 'olive oil dressing']),
          TemplateMeal(day: 'wednesday', mealType: 'dinner', name: 'Chicken Stir Fry', calories: 580, proteinG: 42, carbsG: 55, fatG: 22, ingredients: ['chicken', 'rice', 'broccoli', 'carrots', 'teriyaki sauce']),
          TemplateMeal(day: 'wednesday', mealType: 'snack', name: 'Yogurt Parfait', calories: 280, proteinG: 15, carbsG: 38, fatG: 8, ingredients: ['greek yogurt', 'granola', 'honey']),
          // Thursday
          TemplateMeal(day: 'thursday', mealType: 'breakfast', name: 'Breakfast Sandwich', calories: 450, proteinG: 25, carbsG: 40, fatG: 22, ingredients: ['english muffin', 'egg', 'cheese', 'ham']),
          TemplateMeal(day: 'thursday', mealType: 'lunch', name: 'Veggie Wrap', calories: 480, proteinG: 18, carbsG: 55, fatG: 22, ingredients: ['whole wheat wrap', 'hummus', 'mixed veggies', 'feta']),
          TemplateMeal(day: 'thursday', mealType: 'dinner', name: 'Fish Tacos', calories: 600, proteinG: 35, carbsG: 60, fatG: 24, ingredients: ['white fish', 'corn tortillas', 'cabbage', 'lime crema']),
          TemplateMeal(day: 'thursday', mealType: 'snack', name: 'Banana & Peanut Butter', calories: 250, proteinG: 8, carbsG: 32, fatG: 12, ingredients: ['banana', 'peanut butter']),
          // Friday
          TemplateMeal(day: 'friday', mealType: 'breakfast', name: 'Avocado Toast Deluxe', calories: 420, proteinG: 18, carbsG: 38, fatG: 24, ingredients: ['sourdough', 'avocado', 'poached egg', 'tomatoes']),
          TemplateMeal(day: 'friday', mealType: 'lunch', name: 'Chicken Soup', calories: 450, proteinG: 35, carbsG: 40, fatG: 16, ingredients: ['chicken', 'noodles', 'vegetables', 'broth']),
          TemplateMeal(day: 'friday', mealType: 'dinner', name: 'Pizza Night', calories: 650, proteinG: 28, carbsG: 75, fatG: 28, ingredients: ['whole wheat crust', 'mozzarella', 'vegetables', 'tomato sauce']),
          TemplateMeal(day: 'friday', mealType: 'snack', name: 'Popcorn', calories: 200, proteinG: 4, carbsG: 35, fatG: 8, ingredients: ['popcorn', 'butter', 'salt']),
          // Saturday
          TemplateMeal(day: 'saturday', mealType: 'breakfast', name: 'Pancake Breakfast', calories: 500, proteinG: 15, carbsG: 70, fatG: 18, ingredients: ['pancakes', 'maple syrup', 'butter', 'bacon']),
          TemplateMeal(day: 'saturday', mealType: 'lunch', name: 'BLT Sandwich', calories: 480, proteinG: 20, carbsG: 45, fatG: 25, ingredients: ['bacon', 'lettuce', 'tomato', 'sourdough', 'mayo']),
          TemplateMeal(day: 'saturday', mealType: 'dinner', name: 'Spaghetti Bolognese', calories: 620, proteinG: 35, carbsG: 70, fatG: 22, ingredients: ['pasta', 'ground beef', 'tomato sauce', 'parmesan']),
          TemplateMeal(day: 'saturday', mealType: 'snack', name: 'Chips & Guacamole', calories: 280, proteinG: 4, carbsG: 30, fatG: 18, ingredients: ['tortilla chips', 'guacamole']),
          // Sunday
          TemplateMeal(day: 'sunday', mealType: 'breakfast', name: 'Brunch Eggs Benedict', calories: 550, proteinG: 28, carbsG: 35, fatG: 35, ingredients: ['english muffin', 'poached eggs', 'ham', 'hollandaise']),
          TemplateMeal(day: 'sunday', mealType: 'lunch', name: 'Grilled Cheese & Soup', calories: 520, proteinG: 20, carbsG: 55, fatG: 25, ingredients: ['sourdough', 'cheddar', 'tomato soup']),
          TemplateMeal(day: 'sunday', mealType: 'dinner', name: 'Roast Chicken', calories: 580, proteinG: 45, carbsG: 40, fatG: 28, ingredients: ['chicken', 'roasted vegetables', 'mashed potatoes']),
          TemplateMeal(day: 'sunday', mealType: 'snack', name: 'Dark Chocolate', calories: 180, proteinG: 3, carbsG: 20, fatG: 12, ingredients: ['dark chocolate']),
        ],
      ),
    ];
  }

  // ==================== KETO ====================
  List<MealPlanTemplateModel> _keto() {
    return [
      MealPlanTemplateModel(
        id: '',
        name: 'Strict Keto Plan',
        description: 'High fat, very low carb meals to maintain ketosis',
        category: MealPlanCategory.keto,
        totalDays: 7,
        avgCalories: 1800,
        avgProteinG: 100,
        avgCarbsG: 25,
        avgFatG: 145,
        isActive: true,
        createdAt: DateTime.now(),
        meals: [
          // Monday
          TemplateMeal(day: 'monday', mealType: 'breakfast', name: 'Bacon & Eggs', calories: 450, proteinG: 28, carbsG: 2, fatG: 38, ingredients: ['bacon', 'eggs', 'butter', 'avocado']),
          TemplateMeal(day: 'monday', mealType: 'lunch', name: 'Cobb Salad', calories: 520, proteinG: 35, carbsG: 8, fatG: 42, ingredients: ['chicken', 'bacon', 'eggs', 'avocado', 'blue cheese', 'ranch']),
          TemplateMeal(day: 'monday', mealType: 'dinner', name: 'Ribeye Steak & Butter', calories: 650, proteinG: 45, carbsG: 2, fatG: 52, ingredients: ['ribeye', 'butter', 'garlic', 'asparagus']),
          TemplateMeal(day: 'monday', mealType: 'snack', name: 'Cheese & Nuts', calories: 280, proteinG: 12, carbsG: 4, fatG: 25, ingredients: ['cheddar cheese', 'macadamia nuts']),
          // Tuesday
          TemplateMeal(day: 'tuesday', mealType: 'breakfast', name: 'Keto Omelette', calories: 480, proteinG: 30, carbsG: 4, fatG: 40, ingredients: ['eggs', 'cheese', 'mushrooms', 'spinach', 'butter']),
          TemplateMeal(day: 'tuesday', mealType: 'lunch', name: 'Tuna Salad Lettuce Cups', calories: 450, proteinG: 32, carbsG: 5, fatG: 35, ingredients: ['tuna', 'mayo', 'celery', 'lettuce cups', 'avocado']),
          TemplateMeal(day: 'tuesday', mealType: 'dinner', name: 'Salmon & Cream Sauce', calories: 580, proteinG: 40, carbsG: 4, fatG: 46, ingredients: ['salmon', 'heavy cream', 'dill', 'butter', 'spinach']),
          TemplateMeal(day: 'tuesday', mealType: 'snack', name: 'Pork Rinds & Guac', calories: 250, proteinG: 15, carbsG: 4, fatG: 20, ingredients: ['pork rinds', 'guacamole']),
          // Wednesday
          TemplateMeal(day: 'wednesday', mealType: 'breakfast', name: 'Bulletproof Coffee & Eggs', calories: 500, proteinG: 18, carbsG: 2, fatG: 48, ingredients: ['coffee', 'mct oil', 'butter', 'eggs']),
          TemplateMeal(day: 'wednesday', mealType: 'lunch', name: 'Chicken Caesar (No Croutons)', calories: 480, proteinG: 38, carbsG: 6, fatG: 36, ingredients: ['chicken', 'romaine', 'parmesan', 'caesar dressing']),
          TemplateMeal(day: 'wednesday', mealType: 'dinner', name: 'Pork Chops & Cauliflower', calories: 620, proteinG: 42, carbsG: 8, fatG: 48, ingredients: ['pork chops', 'cauliflower mash', 'butter', 'cheese']),
          TemplateMeal(day: 'wednesday', mealType: 'snack', name: 'Fat Bombs', calories: 220, proteinG: 4, carbsG: 2, fatG: 22, ingredients: ['coconut oil', 'cocoa', 'almond butter']),
          // Thursday
          TemplateMeal(day: 'thursday', mealType: 'breakfast', name: 'Sausage & Cheese', calories: 520, proteinG: 28, carbsG: 3, fatG: 45, ingredients: ['breakfast sausage', 'cheese', 'scrambled eggs']),
          TemplateMeal(day: 'thursday', mealType: 'lunch', name: 'Bunless Burger', calories: 550, proteinG: 40, carbsG: 5, fatG: 42, ingredients: ['beef patty', 'cheese', 'bacon', 'lettuce', 'mayo', 'pickle']),
          TemplateMeal(day: 'thursday', mealType: 'dinner', name: 'Garlic Butter Shrimp', calories: 500, proteinG: 35, carbsG: 4, fatG: 40, ingredients: ['shrimp', 'butter', 'garlic', 'zucchini noodles']),
          TemplateMeal(day: 'thursday', mealType: 'snack', name: 'Celery & Cream Cheese', calories: 180, proteinG: 4, carbsG: 4, fatG: 17, ingredients: ['celery', 'cream cheese']),
          // Friday
          TemplateMeal(day: 'friday', mealType: 'breakfast', name: 'Smoked Salmon Plate', calories: 450, proteinG: 30, carbsG: 3, fatG: 36, ingredients: ['smoked salmon', 'cream cheese', 'capers', 'cucumber']),
          TemplateMeal(day: 'friday', mealType: 'lunch', name: 'Chef Salad', calories: 480, proteinG: 35, carbsG: 8, fatG: 36, ingredients: ['ham', 'turkey', 'eggs', 'cheese', 'ranch dressing']),
          TemplateMeal(day: 'friday', mealType: 'dinner', name: 'Lamb Chops', calories: 600, proteinG: 40, carbsG: 4, fatG: 48, ingredients: ['lamb chops', 'rosemary', 'garlic', 'green beans', 'butter']),
          TemplateMeal(day: 'friday', mealType: 'snack', name: 'Pepperoni & Cheese', calories: 250, proteinG: 14, carbsG: 2, fatG: 22, ingredients: ['pepperoni', 'mozzarella']),
          // Saturday
          TemplateMeal(day: 'saturday', mealType: 'breakfast', name: 'Keto Pancakes', calories: 480, proteinG: 25, carbsG: 6, fatG: 40, ingredients: ['cream cheese', 'eggs', 'almond flour', 'butter', 'sugar-free syrup']),
          TemplateMeal(day: 'saturday', mealType: 'lunch', name: 'Pulled Pork Lettuce Wraps', calories: 520, proteinG: 38, carbsG: 5, fatG: 40, ingredients: ['pulled pork', 'lettuce', 'coleslaw (no sugar)', 'mayo']),
          TemplateMeal(day: 'saturday', mealType: 'dinner', name: 'Prime Rib', calories: 700, proteinG: 48, carbsG: 2, fatG: 58, ingredients: ['prime rib', 'horseradish cream', 'broccoli', 'butter']),
          TemplateMeal(day: 'saturday', mealType: 'snack', name: 'Olives & Cheese', calories: 200, proteinG: 6, carbsG: 3, fatG: 18, ingredients: ['olives', 'brie cheese']),
          // Sunday
          TemplateMeal(day: 'sunday', mealType: 'breakfast', name: 'Eggs Florentine (No Muffin)', calories: 450, proteinG: 28, carbsG: 4, fatG: 38, ingredients: ['poached eggs', 'hollandaise', 'spinach', 'ham']),
          TemplateMeal(day: 'sunday', mealType: 'lunch', name: 'Buffalo Wings', calories: 550, proteinG: 45, carbsG: 3, fatG: 40, ingredients: ['chicken wings', 'buffalo sauce', 'blue cheese dressing', 'celery']),
          TemplateMeal(day: 'sunday', mealType: 'dinner', name: 'Beef Short Ribs', calories: 680, proteinG: 42, carbsG: 5, fatG: 56, ingredients: ['short ribs', 'braising liquid', 'cauliflower mash']),
          TemplateMeal(day: 'sunday', mealType: 'snack', name: 'Keto Cheesecake Bite', calories: 220, proteinG: 5, carbsG: 4, fatG: 20, ingredients: ['cream cheese', 'erythritol', 'vanilla']),
        ],
      ),
    ];
  }

  // ==================== VEGETARIAN ====================
  List<MealPlanTemplateModel> _vegetarian() {
    return [
      MealPlanTemplateModel(
        id: '',
        name: 'Plant-Powered Plan',
        description: 'Nutritious vegetarian meals with complete proteins',
        category: MealPlanCategory.vegetarian,
        totalDays: 7,
        avgCalories: 1900,
        avgProteinG: 85,
        avgCarbsG: 240,
        avgFatG: 65,
        isActive: true,
        createdAt: DateTime.now(),
        meals: [
          // Monday
          TemplateMeal(day: 'monday', mealType: 'breakfast', name: 'Tofu Scramble', calories: 380, proteinG: 22, carbsG: 25, fatG: 22, ingredients: ['tofu', 'turmeric', 'nutritional yeast', 'vegetables', 'toast']),
          TemplateMeal(day: 'monday', mealType: 'lunch', name: 'Falafel Bowl', calories: 550, proteinG: 20, carbsG: 70, fatG: 22, ingredients: ['falafel', 'hummus', 'rice', 'cucumber', 'tomatoes', 'tahini']),
          TemplateMeal(day: 'monday', mealType: 'dinner', name: 'Vegetable Curry', calories: 520, proteinG: 18, carbsG: 65, fatG: 22, ingredients: ['chickpeas', 'coconut milk', 'vegetables', 'basmati rice', 'spices']),
          TemplateMeal(day: 'monday', mealType: 'snack', name: 'Hummus & Veggies', calories: 200, proteinG: 8, carbsG: 25, fatG: 8, ingredients: ['hummus', 'carrots', 'bell peppers', 'cucumber']),
          // Tuesday
          TemplateMeal(day: 'tuesday', mealType: 'breakfast', name: 'Chia Pudding', calories: 350, proteinG: 12, carbsG: 40, fatG: 16, ingredients: ['chia seeds', 'almond milk', 'maple syrup', 'berries', 'coconut']),
          TemplateMeal(day: 'tuesday', mealType: 'lunch', name: 'Caprese Panini', calories: 520, proteinG: 22, carbsG: 50, fatG: 26, ingredients: ['fresh mozzarella', 'tomatoes', 'basil', 'ciabatta', 'balsamic']),
          TemplateMeal(day: 'tuesday', mealType: 'dinner', name: 'Mushroom Risotto', calories: 580, proteinG: 16, carbsG: 75, fatG: 24, ingredients: ['arborio rice', 'mushrooms', 'parmesan', 'white wine', 'vegetable broth']),
          TemplateMeal(day: 'tuesday', mealType: 'snack', name: 'Greek Yogurt & Honey', calories: 250, proteinG: 18, carbsG: 30, fatG: 6, ingredients: ['greek yogurt', 'honey', 'walnuts']),
          // Wednesday
          TemplateMeal(day: 'wednesday', mealType: 'breakfast', name: 'Açaí Bowl', calories: 420, proteinG: 10, carbsG: 65, fatG: 14, ingredients: ['açaí', 'banana', 'granola', 'berries', 'almond butter']),
          TemplateMeal(day: 'wednesday', mealType: 'lunch', name: 'Veggie Burger', calories: 550, proteinG: 25, carbsG: 55, fatG: 26, ingredients: ['black bean patty', 'whole wheat bun', 'avocado', 'lettuce', 'tomato']),
          TemplateMeal(day: 'wednesday', mealType: 'dinner', name: 'Eggplant Parmesan', calories: 520, proteinG: 22, carbsG: 50, fatG: 28, ingredients: ['eggplant', 'marinara', 'mozzarella', 'parmesan', 'breadcrumbs']),
          TemplateMeal(day: 'wednesday', mealType: 'snack', name: 'Apple & Almond Butter', calories: 220, proteinG: 6, carbsG: 28, fatG: 12, ingredients: ['apple', 'almond butter']),
          // Thursday
          TemplateMeal(day: 'thursday', mealType: 'breakfast', name: 'Veggie Omelette', calories: 400, proteinG: 24, carbsG: 15, fatG: 28, ingredients: ['eggs', 'cheese', 'spinach', 'mushrooms', 'tomatoes']),
          TemplateMeal(day: 'thursday', mealType: 'lunch', name: 'Lentil Soup & Bread', calories: 480, proteinG: 22, carbsG: 70, fatG: 12, ingredients: ['lentils', 'carrots', 'celery', 'tomatoes', 'crusty bread']),
          TemplateMeal(day: 'thursday', mealType: 'dinner', name: 'Stuffed Bell Peppers', calories: 520, proteinG: 20, carbsG: 60, fatG: 22, ingredients: ['bell peppers', 'quinoa', 'black beans', 'corn', 'cheese']),
          TemplateMeal(day: 'thursday', mealType: 'snack', name: 'Edamame', calories: 180, proteinG: 16, carbsG: 14, fatG: 8, ingredients: ['edamame', 'sea salt']),
          // Friday
          TemplateMeal(day: 'friday', mealType: 'breakfast', name: 'Avocado Toast Deluxe', calories: 420, proteinG: 16, carbsG: 40, fatG: 24, ingredients: ['sourdough', 'avocado', 'poached egg', 'everything seasoning']),
          TemplateMeal(day: 'friday', mealType: 'lunch', name: 'Mediterranean Salad', calories: 450, proteinG: 15, carbsG: 45, fatG: 26, ingredients: ['mixed greens', 'feta', 'olives', 'chickpeas', 'olive oil dressing']),
          TemplateMeal(day: 'friday', mealType: 'dinner', name: 'Pad Thai (Tofu)', calories: 580, proteinG: 22, carbsG: 75, fatG: 22, ingredients: ['rice noodles', 'tofu', 'peanuts', 'bean sprouts', 'pad thai sauce']),
          TemplateMeal(day: 'friday', mealType: 'snack', name: 'Trail Mix', calories: 250, proteinG: 8, carbsG: 25, fatG: 15, ingredients: ['mixed nuts', 'dried fruit', 'dark chocolate']),
          // Saturday
          TemplateMeal(day: 'saturday', mealType: 'breakfast', name: 'French Toast', calories: 480, proteinG: 16, carbsG: 60, fatG: 20, ingredients: ['brioche', 'eggs', 'milk', 'cinnamon', 'maple syrup', 'berries']),
          TemplateMeal(day: 'saturday', mealType: 'lunch', name: 'Grilled Cheese & Tomato Soup', calories: 550, proteinG: 20, carbsG: 55, fatG: 28, ingredients: ['sourdough', 'cheddar', 'butter', 'tomato soup']),
          TemplateMeal(day: 'saturday', mealType: 'dinner', name: 'Veggie Pizza', calories: 620, proteinG: 24, carbsG: 75, fatG: 26, ingredients: ['pizza dough', 'mozzarella', 'bell peppers', 'mushrooms', 'olives']),
          TemplateMeal(day: 'saturday', mealType: 'snack', name: 'Cheese & Crackers', calories: 220, proteinG: 10, carbsG: 20, fatG: 12, ingredients: ['brie', 'whole wheat crackers', 'grapes']),
          // Sunday
          TemplateMeal(day: 'sunday', mealType: 'breakfast', name: 'Veggie Benedict', calories: 500, proteinG: 22, carbsG: 40, fatG: 30, ingredients: ['english muffin', 'poached eggs', 'spinach', 'hollandaise']),
          TemplateMeal(day: 'sunday', mealType: 'lunch', name: 'Quinoa Buddha Bowl', calories: 520, proteinG: 20, carbsG: 65, fatG: 22, ingredients: ['quinoa', 'roasted vegetables', 'chickpeas', 'tahini dressing']),
          TemplateMeal(day: 'sunday', mealType: 'dinner', name: 'Spinach Lasagna', calories: 580, proteinG: 28, carbsG: 55, fatG: 28, ingredients: ['lasagna noodles', 'ricotta', 'spinach', 'mozzarella', 'marinara']),
          TemplateMeal(day: 'sunday', mealType: 'snack', name: 'Dark Chocolate & Almonds', calories: 200, proteinG: 5, carbsG: 18, fatG: 14, ingredients: ['dark chocolate', 'almonds']),
        ],
      ),
    ];
  }

  // ==================== HEART HEALTHY ====================
  List<MealPlanTemplateModel> _heartHealthy() {
    return [
      MealPlanTemplateModel(
        id: '',
        name: 'Heart Smart Plan',
        description: 'Low sodium, healthy fats for cardiovascular health',
        category: MealPlanCategory.heartHealthy,
        totalDays: 7,
        avgCalories: 1800,
        avgProteinG: 95,
        avgCarbsG: 200,
        avgFatG: 60,
        isActive: true,
        createdAt: DateTime.now(),
        meals: [
          // Monday
          TemplateMeal(day: 'monday', mealType: 'breakfast', name: 'Oatmeal with Berries', calories: 350, proteinG: 12, carbsG: 55, fatG: 10, ingredients: ['steel-cut oats', 'blueberries', 'walnuts', 'cinnamon', 'honey']),
          TemplateMeal(day: 'monday', mealType: 'lunch', name: 'Mediterranean Salad', calories: 450, proteinG: 18, carbsG: 40, fatG: 26, ingredients: ['mixed greens', 'chickpeas', 'olives', 'feta', 'olive oil']),
          TemplateMeal(day: 'monday', mealType: 'dinner', name: 'Grilled Salmon', calories: 520, proteinG: 42, carbsG: 35, fatG: 24, ingredients: ['salmon', 'quinoa', 'steamed broccoli', 'lemon', 'dill']),
          TemplateMeal(day: 'monday', mealType: 'snack', name: 'Mixed Nuts', calories: 180, proteinG: 6, carbsG: 8, fatG: 16, ingredients: ['almonds', 'walnuts', 'pistachios']),
          // Tuesday
          TemplateMeal(day: 'tuesday', mealType: 'breakfast', name: 'Whole Grain Toast & Avocado', calories: 380, proteinG: 12, carbsG: 40, fatG: 20, ingredients: ['whole grain bread', 'avocado', 'tomatoes', 'olive oil']),
          TemplateMeal(day: 'tuesday', mealType: 'lunch', name: 'Lentil Vegetable Soup', calories: 400, proteinG: 20, carbsG: 55, fatG: 10, ingredients: ['lentils', 'carrots', 'celery', 'tomatoes', 'herbs']),
          TemplateMeal(day: 'tuesday', mealType: 'dinner', name: 'Baked Chicken Breast', calories: 480, proteinG: 45, carbsG: 35, fatG: 18, ingredients: ['chicken breast', 'sweet potato', 'green beans', 'herbs']),
          TemplateMeal(day: 'tuesday', mealType: 'snack', name: 'Apple Slices & Almond Butter', calories: 200, proteinG: 5, carbsG: 25, fatG: 10, ingredients: ['apple', 'natural almond butter']),
          // Wednesday
          TemplateMeal(day: 'wednesday', mealType: 'breakfast', name: 'Greek Yogurt Parfait', calories: 320, proteinG: 20, carbsG: 40, fatG: 10, ingredients: ['non-fat greek yogurt', 'berries', 'low-sugar granola', 'honey']),
          TemplateMeal(day: 'wednesday', mealType: 'lunch', name: 'Tuna Salad (Light Mayo)', calories: 420, proteinG: 35, carbsG: 30, fatG: 18, ingredients: ['tuna', 'light mayo', 'celery', 'whole wheat bread', 'lettuce']),
          TemplateMeal(day: 'wednesday', mealType: 'dinner', name: 'Grilled White Fish', calories: 450, proteinG: 40, carbsG: 40, fatG: 14, ingredients: ['cod', 'brown rice', 'roasted vegetables', 'lemon']),
          TemplateMeal(day: 'wednesday', mealType: 'snack', name: 'Carrot Sticks & Hummus', calories: 150, proteinG: 6, carbsG: 20, fatG: 6, ingredients: ['carrots', 'low-sodium hummus']),
          // Thursday
          TemplateMeal(day: 'thursday', mealType: 'breakfast', name: 'Egg White Omelette', calories: 300, proteinG: 25, carbsG: 20, fatG: 14, ingredients: ['egg whites', 'spinach', 'tomatoes', 'feta', 'whole wheat toast']),
          TemplateMeal(day: 'thursday', mealType: 'lunch', name: 'Quinoa Vegetable Bowl', calories: 450, proteinG: 16, carbsG: 60, fatG: 16, ingredients: ['quinoa', 'roasted vegetables', 'chickpeas', 'lemon tahini']),
          TemplateMeal(day: 'thursday', mealType: 'dinner', name: 'Turkey Breast', calories: 480, proteinG: 45, carbsG: 40, fatG: 16, ingredients: ['turkey breast', 'mashed cauliflower', 'steamed asparagus']),
          TemplateMeal(day: 'thursday', mealType: 'snack', name: 'Fresh Berries', calories: 100, proteinG: 2, carbsG: 24, fatG: 1, ingredients: ['strawberries', 'blueberries', 'raspberries']),
          // Friday
          TemplateMeal(day: 'friday', mealType: 'breakfast', name: 'Smoothie Bowl', calories: 350, proteinG: 15, carbsG: 50, fatG: 12, ingredients: ['banana', 'berries', 'spinach', 'almond milk', 'chia seeds']),
          TemplateMeal(day: 'friday', mealType: 'lunch', name: 'Grilled Chicken Salad', calories: 420, proteinG: 38, carbsG: 25, fatG: 20, ingredients: ['chicken breast', 'mixed greens', 'tomatoes', 'olive oil dressing']),
          TemplateMeal(day: 'friday', mealType: 'dinner', name: 'Mackerel & Vegetables', calories: 500, proteinG: 38, carbsG: 35, fatG: 24, ingredients: ['mackerel', 'roasted potatoes', 'green beans', 'olive oil']),
          TemplateMeal(day: 'friday', mealType: 'snack', name: 'Unsalted Edamame', calories: 150, proteinG: 12, carbsG: 12, fatG: 6, ingredients: ['edamame']),
          // Saturday
          TemplateMeal(day: 'saturday', mealType: 'breakfast', name: 'Whole Grain Pancakes', calories: 380, proteinG: 14, carbsG: 55, fatG: 12, ingredients: ['whole wheat flour', 'banana', 'egg whites', 'berries']),
          TemplateMeal(day: 'saturday', mealType: 'lunch', name: 'Vegetable Wrap', calories: 400, proteinG: 15, carbsG: 50, fatG: 18, ingredients: ['whole wheat tortilla', 'hummus', 'mixed vegetables', 'feta']),
          TemplateMeal(day: 'saturday', mealType: 'dinner', name: 'Lean Pork Tenderloin', calories: 480, proteinG: 42, carbsG: 40, fatG: 18, ingredients: ['pork tenderloin', 'roasted sweet potato', 'steamed kale']),
          TemplateMeal(day: 'saturday', mealType: 'snack', name: 'Orange & Dark Chocolate', calories: 180, proteinG: 3, carbsG: 28, fatG: 8, ingredients: ['orange', 'dark chocolate (70%+)']),
          // Sunday
          TemplateMeal(day: 'sunday', mealType: 'breakfast', name: 'Poached Eggs & Greens', calories: 320, proteinG: 20, carbsG: 25, fatG: 18, ingredients: ['poached eggs', 'sauteed spinach', 'whole wheat toast', 'olive oil']),
          TemplateMeal(day: 'sunday', mealType: 'lunch', name: 'Minestrone Soup', calories: 380, proteinG: 14, carbsG: 55, fatG: 12, ingredients: ['beans', 'pasta', 'vegetables', 'tomato broth', 'herbs']),
          TemplateMeal(day: 'sunday', mealType: 'dinner', name: 'Herb Roasted Chicken', calories: 500, proteinG: 45, carbsG: 35, fatG: 20, ingredients: ['chicken thighs', 'herbs', 'roasted vegetables', 'olive oil']),
          TemplateMeal(day: 'sunday', mealType: 'snack', name: 'Walnuts', calories: 180, proteinG: 4, carbsG: 4, fatG: 18, ingredients: ['walnuts']),
        ],
      ),
    ];
  }
}
