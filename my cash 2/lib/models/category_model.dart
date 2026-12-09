import 'package:flutter/material.dart';

class CategoryModel {
  final String id;
  final String name;
  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final bool isExpense;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    this.isExpense = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'iconCode': icon.codePoint,
      'iconColor': iconColor.value,
      'bgColor': bgColor.value,
      'isExpense': isExpense,
    };
  }

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      icon: IconData(map['iconCode'] ?? Icons.category.codePoint, fontFamily: 'MaterialIcons'),
      iconColor: Color(map['iconColor'] ?? 0xFF0F5944),
      bgColor: Color(map['bgColor'] ?? 0xFFE2F1EC),
      isExpense: map['isExpense'] ?? true,
    );
  }
}

