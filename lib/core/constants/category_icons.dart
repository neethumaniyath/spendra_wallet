import 'package:flutter/material.dart';

/// Maps stored icon keys to const IconData.
/// Storing keys (not codePoints) in the DB keeps `flutter build`
/// icon tree-shaking working in release mode.
abstract class CategoryIcons {
  static const Map<String, IconData> map = {
    'food': Icons.restaurant,
    'transport': Icons.directions_bus,
    'shopping': Icons.shopping_bag,
    'bills': Icons.receipt_long,
    'health': Icons.medical_services,
    'entertainment': Icons.movie,
    'education': Icons.school,
    'other': Icons.category,
  };

  static IconData resolve(String key) => map[key] ?? Icons.category;
}
