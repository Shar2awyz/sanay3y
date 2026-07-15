import 'package:flutter/material.dart';
import 'app_colors.dart';

/// The Light Theme color scheme implementation for Sanay3e.
class LightColors extends AppColors {
  const LightColors() : super(
    primary: const Color(0xFF1E3A8A),      // Deep Tech Blue
    secondary: const Color(0xFF0D9488),    // Teal Accent
    success: const Color(0xFF10B981),      // Emerald Green
    warning: const Color(0xFFF59E0B),      // Amber Yellow
    error: const Color(0xFFEF4444),        // Soft Coral Red
    info: const Color(0xFF3B82F6),         // Light Sky Blue
    surface: const Color(0xFFFFFFFF),      // Pure White
    background: const Color(0xFFF8FAFC),   // Slate 50 Cool Light Grey
    card: const Color(0xFFFFFFFF),         // Card White
    divider: const Color(0xFFE2E8F0),      // Slate 200 Border/Divider
    textPrimary: const Color(0xFF0F172A),  // Slate 900 Charcoal Text
    textSecondary: const Color(0xFF475569),// Slate 600 Muted Text
    hint: const Color(0xFF94A3B8),         // Slate 400 Hint Text
    disabled: const Color(0xFFCBD5E1),     // Slate 300 Disabled
  );
}
