import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

part 'menu_item.g.dart';

@HiveType(typeId: 0)
enum MenuCategory {
  @HiveField(0) coffee,
  @HiveField(1) tea,
  @HiveField(2) hotChocolate,
  @HiveField(3) coldDrinks,
  @HiveField(4) alcohol,
  @HiveField(5) softDrinks,
  @HiveField(6) food,
  @HiveField(7) desserts,
}

@HiveType(typeId: 1)
class MenuItem extends HiveObject {
  @HiveField(0)
  final String id;
  @HiveField(1)
  String name;
  @HiveField(2)
  double price;
  @HiveField(3)
  final MenuCategory category;
  @HiveField(4)
  bool isAvailable;
  @HiveField(5)
  final String? description;

  MenuItem({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
    this.isAvailable = true,
    this.description,
  });
}

// Ovo će pomoći za prikaz na ekranu (svaka kategorija ima ime i ikonu)
extension MenuCategoryExtension on MenuCategory {
  String get displayName {
    switch (this) {
      case MenuCategory.coffee:
        return 'Kafe';
      case MenuCategory.tea:
        return 'Čajevi';
      case MenuCategory.hotChocolate:
        return 'Topli napici';
      case MenuCategory.coldDrinks:
        return 'Hladni napici';
      case MenuCategory.alcohol:
        return 'Alkohol';
      case MenuCategory.softDrinks:
        return 'Bezalkoholna pića';
      case MenuCategory.food:
        return 'Hrana';
      case MenuCategory.desserts:
        return 'Slatkiši';
    }
  }

  IconData get icon {
    switch (this) {
      case MenuCategory.coffee:
        return Icons.free_breakfast;
      case MenuCategory.tea:
        return Icons.local_cafe;
      case MenuCategory.hotChocolate:
        return Icons.emoji_food_beverage;
      case MenuCategory.coldDrinks:
        return Icons.local_drink;
      case MenuCategory.alcohol:
        return Icons.sports_bar;
      case MenuCategory.softDrinks:
        return Icons.wine_bar;
      case MenuCategory.food:
        return Icons.lunch_dining;
      case MenuCategory.desserts:
        return Icons.cake;
    }
  }
}