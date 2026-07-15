import 'package:flutter/material.dart';
import 'app_colors.dart';

/// The Dark Theme color scheme implementation for Sanay3e.
///
/// Avoids pure black, opting for Slate-900 and Slate-800 for high-quality Material 3 surfaces.
class DarkColors extends AppColors {
  const DarkColors() : super(
    primary: const Color(0xFF60A5FA),      // High-Contrast Bright Blue
    secondary: const Color(0xFF2DD4BF),    // High-Contrast Teal Accent
    success: const Color(0xFF34D399),      // Vibrant Emerald Green
    warning: const Color(0xFFFBBF24),      // Vibrant Amber Yellow
    error: const Color(0xFFF87171),        // Soft Bright Red
    info: const Color(0xFF60A5FA),         // Sky Blue
    surface: const Color(0xFF1E293B),      // Slate 800 Surface Card
    background: const Color(0xFF0F172A),   // Slate 900 Background
    card: const Color(0xFF1D293B),         // Deep Slate Card (subtle elevation)
    divider: const Color(0xFF334155),      // Slate 700 Borders/Dividers
    textPrimary: const Color(0xFFF8FAFC),  // Slate 50 Off-white Text
    textSecondary: const Color(0xFF94A3B8),// Slate 400 Muted Grey Text
    hint: const Color(0xFF64748B),         // Slate 500 Hint Text
    disabled: const Color(0xFF475569),     // Slate 600 Muted Disabled Text
  );
}
