import 'package:flutter/material.dart';

class MenuItem {
  final String id;
   String name;
  double price;
  final MenuCategory category;
  bool isAvailable;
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

enum MenuCategory {
  coffee,
  tea,
  hotChocolate,
  coldDrinks,
  alcohol,
  softDrinks,
  food,
  desserts,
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