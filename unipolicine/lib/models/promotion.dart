import 'package:flutter/material.dart';
import '../utils/format.dart';

class Promotion {
  final int id;
  final String title;
  final String description;
  final String code;
  final String label;
  final Color color;

  const Promotion({
    required this.id,
    required this.title,
    required this.description,
    required this.code,
    required this.label,
    required this.color,
  });

  factory Promotion.fromJson(Map<String, dynamic> j) => Promotion(
        id: j['id'] as int,
        title: j['title'] as String,
        description: (j['description'] ?? '') as String,
        code: (j['code'] ?? '') as String,
        label: (j['label'] ?? '') as String,
        color: hexToColor(j['color'] as String?),
      );
}
