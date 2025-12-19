import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/food_entry_model.dart';
import '../../../shared/presentation/providers/user_provider.dart';
import '../providers/nutrition_provider.dart';
import '../providers/plate_provider.dart';

class PlateScreen extends ConsumerStatefulWidget {
  const PlateScreen({super.key});

  @override
  ConsumerState<PlateScreen> createState() => _PlateScreenState();
}

class _PlateScreenState extends ConsumerState<PlateScreen> {
  bool _isLoading = false;

  Future<void> _confirmMeal() async {
    final plate = ref.read(plateProvider);
    if (plate.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Your plate is empty!')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final userId = ref.read(currentUserIdProvider);
      if (userId == null) throw Exception('User not logged in');

      final now = DateTime.now();

      // Create food entries for each item in the plate
      for (final item in plate.items) {
        // Convert meal type string to MealType enum
        MealType mealType;
        switch (plate.mealType.toLowerCase()) {
          case 'breakfast':
            mealType = MealType.breakfast;
            break;
          case 'lunch':
            mealType = MealType.lunch;
            break;
          case 'dinner':
            mealType = MealType.dinner;
            break;
          default:
            mealType = MealType.snack;
        }

        final foodEntry = FoodEntryModel(
          id: '',
          userId: userId,
          name: item.name,
          calories: item.totalCalories,
          proteinG: item.totalProtein,
          carbsG: item.totalCarbs,
          fatG: item.totalFat,
          servingSize: item.servingSize * item.quantity,
          servingUnit: item.servingUnit,
          mealType: mealType,
          loggedAt: now,
          createdAt: now,
        );

        await ref.read(nutritionStateProvider.notifier).addFoodEntry(foodEntry);
      }

      // Clear the plate
      ref.read(plateProvider.notifier).clear();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${plate.mealType} logged successfully!'),
            backgroundColor: const Color(0xFF22C55E),
          ),
        );
        context.go('/home');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final plate = ref.watch(plateProvider);

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.grey.shade50,
        foregroundColor: Colors.black87,
        iconTheme: const IconThemeData(color: Colors.black87),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => context.pop(),
        ),
        title: Row(
          children: [
            const Text('Your Plate', style: TextStyle(color: Colors.black)),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFF22C55E),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                plate.mealType,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        actions: [
          if (plate.isNotEmpty)
            TextButton(
              onPressed: () {
                ref.read(plateProvider.notifier).clear();
              },
              child: const Text(
                'Clear All',
                style: TextStyle(color: Colors.red),
              ),
            ),
        ],
      ),
      body: plate.isEmpty
          ? _buildEmptyPlate()
          : Column(
              children: [
                // Nutrition Summary Card
                _buildNutritionSummary(plate),

                // Items List
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: plate.items.length,
                    itemBuilder: (context, index) {
                      final item = plate.items[index];
                      return _buildPlateItemCard(item);
                    },
                  ),
                ),
              ],
            ),
      bottomNavigationBar: plate.isNotEmpty
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _confirmMeal,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF22C55E),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          'Confirm ${plate.mealType} (${plate.itemCount} items)',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildEmptyPlate() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.restaurant_outlined,
            size: 80,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            'Your plate is empty',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add some food to get started',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade500,
            ),
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: () => context.pop(),
            icon: const Icon(Icons.add),
            label: const Text('Add Food'),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF22C55E),
              side: const BorderSide(color: Color(0xFF22C55E)),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNutritionSummary(PlateState plate) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Meal Summary',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade800,
                ),
              ),
              Text(
                '${plate.totalCalories.toInt()} kcal',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF22C55E),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildMacroChip('Protein', plate.totalProtein, Colors.orange),
              const SizedBox(width: 8),
              _buildMacroChip('Carbs', plate.totalCarbs, Colors.blue),
              const SizedBox(width: 8),
              _buildMacroChip('Fat', plate.totalFat, Colors.purple),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMacroChip(String label, double value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text(
              '${value.toInt()}g',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: color.withOpacity(0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlateItemCard(PlateItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Food Icon
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFF22C55E).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.restaurant,
              color: Color(0xFF22C55E),
            ),
          ),
          const SizedBox(width: 12),

          // Food Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade800,
                  ),
                ),
                if (item.brand != null)
                  Text(
                    item.brand!,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                Text(
                  '${item.totalCalories.toInt()} kcal • ${(item.servingSize * item.quantity).toInt()}${item.servingUnit}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),

          // Quantity Controls
          Row(
            children: [
              IconButton(
                onPressed: () {
                  ref
                      .read(plateProvider.notifier)
                      .updateQuantity(item.id, item.quantity - 0.5);
                },
                icon: const Icon(Icons.remove_circle_outline),
                iconSize: 24,
                color: Colors.grey.shade600,
              ),
              Text(
                item.quantity % 1 == 0
                    ? item.quantity.toInt().toString()
                    : item.quantity.toStringAsFixed(1),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade800,
                ),
              ),
              IconButton(
                onPressed: () {
                  ref
                      .read(plateProvider.notifier)
                      .updateQuantity(item.id, item.quantity + 0.5);
                },
                icon: const Icon(Icons.add_circle_outline),
                iconSize: 24,
                color: const Color(0xFF22C55E),
              ),
            ],
          ),

          // Delete Button
          IconButton(
            onPressed: () {
              ref.read(plateProvider.notifier).removeItem(item.id);
            },
            icon: const Icon(Icons.delete_outline),
            color: Colors.red.shade400,
          ),
        ],
      ),
    );
  }
}
