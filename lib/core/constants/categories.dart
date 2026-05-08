import 'package:flutter/material.dart';

// Each category has a name, icon, and color
class CategoryModel {
  final String name;
  final IconData icon;
  final Color color;

  const CategoryModel({
    required this.name,
    required this.icon,
    required this.color,
  });
}

// All expense and income categories
class AppCategories {
  static const List<CategoryModel> expense = [
    CategoryModel(
      name: 'Food',
      icon: Icons.restaurant,
      color: Color(0xFFF59E0B),
    ),
    CategoryModel(
      name: 'Transport',
      icon: Icons.directions_car,
      color: Color(0xFF3B82F6),
    ),
    CategoryModel(
      name: 'Shopping',
      icon: Icons.shopping_bag,
      color: Color(0xFFEC4899),
    ),
    CategoryModel(
      name: 'Health',
      icon: Icons.medical_services,
      color: Color(0xFF10B981),
    ),
    CategoryModel(
      name: 'Entertainment',
      icon: Icons.movie,
      color: Color(0xFF8B5CF6),
    ),
    CategoryModel(
      name: 'Bills',
      icon: Icons.receipt_long,
      color: Color(0xFFEF4444),
    ),
    CategoryModel(
      name: 'Education',
      icon: Icons.school,
      color: Color(0xFF06B6D4),
    ),
    CategoryModel(
      name: 'Other',
      icon: Icons.category,
      color: Color(0xFF6B7280),
    ),
  ];

  static const List<CategoryModel> income = [
    CategoryModel(
      name: 'Salary',
      icon: Icons.account_balance_wallet,
      color: Color(0xFF1D9E75),
    ),
    CategoryModel(
      name: 'Freelance',
      icon: Icons.laptop_mac,
      color: Color(0xFF185FA5),
    ),
    CategoryModel(
      name: 'Investment',
      icon: Icons.trending_up,
      color: Color(0xFF8B5CF6),
    ),
    CategoryModel(
      name: 'Gift',
      icon: Icons.card_giftcard,
      color: Color(0xFFEC4899),
    ),
    CategoryModel(
      name: 'Other',
      icon: Icons.add_circle_outline,
      color: Color(0xFF6B7280),
    ),
  ];

  // Get color for a category name
  static Color getColor(String name) {
    final all = [...expense, ...income];
    return all
        .firstWhere(
          (c) => c.name == name,
          orElse: () => const CategoryModel(
            name: 'Other',
            icon: Icons.category,
            color: Color(0xFF6B7280),
          ),
        )
        .color;
  }

  // Get icon for a category name
  static IconData getIcon(String name) {
    final all = [...expense, ...income];
    return all
        .firstWhere(
          (c) => c.name == name,
          orElse: () => const CategoryModel(
            name: 'Other',
            icon: Icons.category,
            color: Color(0xFF6B7280),
          ),
        )
        .icon;
  }
}
