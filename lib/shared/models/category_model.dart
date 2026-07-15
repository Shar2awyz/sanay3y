import 'package:flutter/material.dart';

/// Client-side data model representing a service category.
class CategoryModel {
  final String id;
  final String name;
  final String slug;
  final String? iconUrl;
  final bool isActive;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.slug,
    this.iconUrl,
    this.isActive = true,
  });

  /// Decodes a category object from database JSON format.
  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: (json['id'] ?? '') as String,
      name: (json['name'] ?? '') as String,
      slug: (json['slug'] ?? '') as String,
      iconUrl: json['icon_url'] as String?,
      isActive: (json['is_active'] ?? true) as bool,
    );
  }

  /// Encodes a category object back to JSON format.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'slug': slug,
      'icon_url': iconUrl,
      'is_active': isActive,
    };
  }

  /// Maps the category slug or name to a custom [IconData].
  IconData get iconData {
    final lowerSlug = slug.toLowerCase();
    if (lowerSlug.contains('plumbing') || name.contains('سباكة')) {
      return Icons.plumbing_rounded;
    }
    if (lowerSlug.contains('electric') || name.contains('كهرباء')) {
      return Icons.bolt_rounded;
    }
    if (lowerSlug.contains('carpent') || name.contains('نجارة')) {
      return Icons.construction_rounded;
    }
    if (lowerSlug.contains('paint') || name.contains('دهان')) {
      return Icons.format_paint_rounded;
    }
    if (lowerSlug.contains('plaster') || name.contains('محار')) {
      return Icons.landscape_rounded;
    }
    if (lowerSlug.contains('ac') || lowerSlug.contains('air') || name.contains('تكييف')) {
      return Icons.ac_unit_rounded;
    }
    if (lowerSlug.contains('gypsum') || name.contains('جبس')) {
      return Icons.layers_rounded;
    }
    if (lowerSlug.contains('ceramic') || name.contains('سيراميك')) {
      return Icons.grid_on_rounded;
    }
    if (lowerSlug.contains('alumetal') || name.contains('ألوميتال')) {
      return Icons.window_rounded;
    }
    if (lowerSlug.contains('camera') || name.contains('كامير')) {
      return Icons.videocam_rounded;
    }
    return Icons.build_rounded;
  }

  /// Maps the category slug or name to a custom brand [Color].
  Color get iconColor {
    final lowerSlug = slug.toLowerCase();
    if (lowerSlug.contains('plumbing') || name.contains('سباكة')) {
      return const Color(0xFF3B82F6); // Blue
    }
    if (lowerSlug.contains('electric') || name.contains('كهرباء')) {
      return const Color(0xFFF59E0B); // Amber
    }
    if (lowerSlug.contains('carpent') || name.contains('نجارة')) {
      return const Color(0xFF10B981); // Emerald
    }
    if (lowerSlug.contains('paint') || name.contains('دهان')) {
      return const Color(0xFFEC4899); // Pink
    }
    if (lowerSlug.contains('plaster') || name.contains('محار')) {
      return const Color(0xFF8B5CF6); // Purple
    }
    if (lowerSlug.contains('ac') || lowerSlug.contains('air') || name.contains('تكييف')) {
      return const Color(0xFF06B6D4); // Cyan
    }
    if (lowerSlug.contains('gypsum') || name.contains('جبس')) {
      return const Color(0xFFEF4444); // Red
    }
    if (lowerSlug.contains('ceramic') || name.contains('سيراميك')) {
      return const Color(0xFF10B981); // Emerald
    }
    if (lowerSlug.contains('alumetal') || name.contains('ألوميتال')) {
      return const Color(0xFFF59E0B); // Amber
    }
    if (lowerSlug.contains('camera') || name.contains('كامير')) {
      return const Color(0xFF3B82F6); // Blue
    }
    return const Color(0xFF64748B); // Slate
  }

  /// Returns a background color derived from the icon color.
  Color get backgroundColor => iconColor.withOpacity(0.08);
}
