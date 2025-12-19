import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Represents an item in the plate (cart) before confirming
class PlateItem {
  final String id;
  final String name;
  final double calories;
  final double protein;
  final double carbs;
  final double fat;
  final double servingSize;
  final String servingUnit;
  final double quantity;
  final String? brand;
  final String? barcode;

  const PlateItem({
    required this.id,
    required this.name,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.servingSize,
    required this.servingUnit,
    this.quantity = 1.0,
    this.brand,
    this.barcode,
  });

  double get totalCalories => calories * quantity;
  double get totalProtein => protein * quantity;
  double get totalCarbs => carbs * quantity;
  double get totalFat => fat * quantity;

  PlateItem copyWith({
    String? id,
    String? name,
    double? calories,
    double? protein,
    double? carbs,
    double? fat,
    double? servingSize,
    String? servingUnit,
    double? quantity,
    String? brand,
    String? barcode,
  }) {
    return PlateItem(
      id: id ?? this.id,
      name: name ?? this.name,
      calories: calories ?? this.calories,
      protein: protein ?? this.protein,
      carbs: carbs ?? this.carbs,
      fat: fat ?? this.fat,
      servingSize: servingSize ?? this.servingSize,
      servingUnit: servingUnit ?? this.servingUnit,
      quantity: quantity ?? this.quantity,
      brand: brand ?? this.brand,
      barcode: barcode ?? this.barcode,
    );
  }
}

/// State for the plate
class PlateState {
  final List<PlateItem> items;
  final String mealType;

  const PlateState({
    this.items = const [],
    this.mealType = 'Lunch',
  });

  int get itemCount => items.length;
  bool get isEmpty => items.isEmpty;
  bool get isNotEmpty => items.isNotEmpty;

  double get totalCalories =>
      items.fold(0, (sum, item) => sum + item.totalCalories);
  double get totalProtein =>
      items.fold(0, (sum, item) => sum + item.totalProtein);
  double get totalCarbs => items.fold(0, (sum, item) => sum + item.totalCarbs);
  double get totalFat => items.fold(0, (sum, item) => sum + item.totalFat);

  PlateState copyWith({
    List<PlateItem>? items,
    String? mealType,
  }) {
    return PlateState(
      items: items ?? this.items,
      mealType: mealType ?? this.mealType,
    );
  }
}

/// Notifier to manage the plate state
class PlateNotifier extends StateNotifier<PlateState> {
  PlateNotifier() : super(const PlateState());

  /// Set the meal type (Breakfast, Lunch, Dinner, Snacks)
  void setMealType(String mealType) {
    state = state.copyWith(mealType: mealType);
  }

  /// Add an item to the plate
  void addItem(PlateItem item) {
    // Check if item already exists (by name), if so increase quantity
    final existingIndex = state.items.indexWhere((i) => i.name == item.name);
    if (existingIndex != -1) {
      final existingItem = state.items[existingIndex];
      final updatedItem =
          existingItem.copyWith(quantity: existingItem.quantity + item.quantity);
      final updatedItems = [...state.items];
      updatedItems[existingIndex] = updatedItem;
      state = state.copyWith(items: updatedItems);
    } else {
      state = state.copyWith(items: [...state.items, item]);
    }
  }

  /// Remove an item from the plate
  void removeItem(String itemId) {
    state = state.copyWith(
      items: state.items.where((item) => item.id != itemId).toList(),
    );
  }

  /// Update item quantity
  void updateQuantity(String itemId, double quantity) {
    if (quantity <= 0) {
      removeItem(itemId);
      return;
    }
    final updatedItems = state.items.map((item) {
      if (item.id == itemId) {
        return item.copyWith(quantity: quantity);
      }
      return item;
    }).toList();
    state = state.copyWith(items: updatedItems);
  }

  /// Clear all items from the plate
  void clear() {
    state = const PlateState();
  }

  /// Reset plate after confirming
  void reset() {
    state = PlateState(mealType: state.mealType);
  }
}

/// Provider for the plate state
final plateProvider = StateNotifierProvider<PlateNotifier, PlateState>((ref) {
  return PlateNotifier();
});
