import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/food_entry_model.dart';
import '../providers/nutrition_provider.dart';

class MealHistoryCard extends ConsumerWidget {
  final String mealType;
  final List<FoodEntryModel> foods;
  final VoidCallback? onAddFood;

  const MealHistoryCard({
    super.key,
    required this.mealType,
    required this.foods,
    this.onAddFood,
  });

  IconData _getMealIcon() {
    switch (mealType.toLowerCase()) {
      case 'breakfast':
        return Icons.free_breakfast_rounded;
      case 'lunch':
        return Icons.lunch_dining_rounded;
      case 'dinner':
        return Icons.dinner_dining_rounded;
      case 'snacks':
      case 'snack':
        return Icons.cookie_rounded;
      default:
        return Icons.restaurant_rounded;
    }
  }

  Color _getMealColor() {
    switch (mealType.toLowerCase()) {
      case 'breakfast':
        return Colors.orange;
      case 'lunch':
        return const Color(0xFF22C55E);
      case 'dinner':
        return Colors.indigo;
      case 'snacks':
      case 'snack':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  double get totalCalories =>
      foods.fold(0, (sum, food) => sum + food.calories);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = _getMealColor();
    final icon = _getMealIcon();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          childrenPadding: EdgeInsets.zero,
          leading: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          title: Text(
            mealType,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade800,
            ),
          ),
          subtitle: Row(
            children: [
              Text(
                '${foods.length} ${foods.length == 1 ? 'item' : 'items'}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade700,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 4,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade400,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${totalCalories.toInt()} kcal',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (onAddFood != null)
                IconButton(
                  icon: Icon(Icons.add_circle_outline, color: color),
                  onPressed: onAddFood,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              const SizedBox(width: 8),
              const Icon(Icons.keyboard_arrow_down_rounded),
            ],
          ),
          children: [
            if (foods.isEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'No foods logged for $mealType yet',
                  style: TextStyle(
                    color: Colors.grey.shade500,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: foods.length,
                separatorBuilder: (context, index) => Divider(
                  height: 1,
                  color: Colors.grey.shade100,
                  indent: 16,
                  endIndent: 16,
                ),
                itemBuilder: (context, index) {
                  final food = foods[index];
                  return _FoodEntryItem(
                    food: food,
                    onDelete: () async {
                      // Show confirmation dialog
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Delete Food'),
                          content: Text(
                              'Remove "${food.name}" from ${food.mealType.displayName}?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(context, true),
                              style: TextButton.styleFrom(
                                  foregroundColor: Colors.red),
                              child: const Text('Delete'),
                            ),
                          ],
                        ),
                      );

                      if (confirm == true) {
                        await ref
                            .read(nutritionStateProvider.notifier)
                            .deleteFoodEntry(food.id, food.loggedAt);
                      }
                    },
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _FoodEntryItem extends StatelessWidget {
  final FoodEntryModel food;
  final VoidCallback onDelete;

  const _FoodEntryItem({
    required this.food,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(food.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        color: Colors.red.shade50,
        child: Icon(Icons.delete_outline, color: Colors.red.shade400),
      ),
      confirmDismiss: (direction) async {
        return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Delete Food'),
            content: Text('Remove "${food.name}" from ${food.mealType.displayName}?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                child: const Text('Delete'),
              ),
            ],
          ),
        );
      },
      onDismissed: (direction) => onDelete(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    food.name,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${food.servingSize.toInt()}${food.servingUnit} • P: ${food.proteinG.toInt()}g • C: ${food.carbsG.toInt()}g • F: ${food.fatG.toInt()}g',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '${food.calories.toInt()} kcal',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: onDelete,
              child: Icon(
                Icons.close,
                size: 18,
                color: Colors.grey.shade400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Widget that shows all meals for today with expandable sections
class TodaysMealsSection extends ConsumerWidget {
  final Function(String mealType)? onAddFood;

  const TodaysMealsSection({super.key, this.onAddFood});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupedEntries = ref.watch(groupedFoodEntriesProvider);

    // Get total count
    int totalItems = 0;
    groupedEntries.forEach((_, list) => totalItems += list.length);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Today's Meals",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '$totalItems items logged',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              MealHistoryCard(
                mealType: 'Breakfast',
                foods: groupedEntries[MealType.breakfast] ?? [],
                onAddFood: onAddFood != null ? () => onAddFood!('Breakfast') : null,
              ),
              MealHistoryCard(
                mealType: 'Lunch',
                foods: groupedEntries[MealType.lunch] ?? [],
                onAddFood: onAddFood != null ? () => onAddFood!('Lunch') : null,
              ),
              MealHistoryCard(
                mealType: 'Dinner',
                foods: groupedEntries[MealType.dinner] ?? [],
                onAddFood: onAddFood != null ? () => onAddFood!('Dinner') : null,
              ),
              MealHistoryCard(
                mealType: 'Snacks',
                foods: groupedEntries[MealType.snack] ?? [],
                onAddFood: onAddFood != null ? () => onAddFood!('Snacks') : null,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
