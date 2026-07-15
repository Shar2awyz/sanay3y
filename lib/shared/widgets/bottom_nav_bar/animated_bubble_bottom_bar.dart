import 'package:flutter/material.dart';
import '../../../core/theme/app_theme_extensions.dart';

/// A premium custom bottom navigation bar featuring a smooth "bubble" sliding highlight.
///
/// Designed to respect RTL layouts dynamically using directional positioning,
/// and responds to light/dark themes via [AppColors].
class AnimatedBubbleBottomBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const AnimatedBubbleBottomBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textStyles = context.textStyles;

    // Navigation items definition
    final List<Map<String, dynamic>> items = [
      {
        'icon': Icons.home_outlined,
        'activeIcon': Icons.home,
        'label': 'الرئيسية',
      },
      {
        'icon': Icons.assignment_outlined,
        'activeIcon': Icons.assignment,
        'label': 'فعالياتي',
      },
      {
        'icon': Icons.grid_view_outlined,
        'activeIcon': Icons.grid_view,
        'label': 'التصنيفات',
      },
      {
        'icon': Icons.chat_bubble_outline,
        'activeIcon': Icons.chat_bubble,
        'label': 'الرسائل',
      },
      {
        'icon': Icons.person_outline,
        'activeIcon': Icons.person,
        'label': 'حسابي',
      },
    ];

    return Container(
      height: 80,
      decoration: BoxDecoration(
        color: colors.card,
        boxShadow: [
          BoxShadow(
            color: colors.textPrimary.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
        border: Border(
          top: BorderSide(color: colors.divider, width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final totalWidth = constraints.maxWidth;
            final itemWidth = totalWidth / items.length;
            final bubbleWidth = itemWidth * 0.85;
            final bubbleHeight = 62.0;
            final sidePadding = (itemWidth - bubbleWidth) / 2;

            return Stack(
              children: [
                // Animated Bubble Background
                AnimatedPositionedDirectional(
                  start: currentIndex * itemWidth + sidePadding,
                  top: 9, // Centered vertically in the 80dp height
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeOutBack, // Elastic rebound feel
                  width: bubbleWidth,
                  height: bubbleHeight,
                  child: Container(
                    decoration: BoxDecoration(
                      color: colors.warning.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),

                // Row of Icons and Labels
                Row(
                  children: List.generate(items.length, (index) {
                    final item = items[index];
                    final isActive = index == currentIndex;

                    return Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onTap(index),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              transform: isActive
                                  ? (Matrix4.identity()..translate(0.0, -2.0))
                                  : Matrix4.identity(),
                              child: Icon(
                                isActive ? item['activeIcon'] : item['icon'],
                                color: isActive
                                    ? colors.warning
                                    : colors.textSecondary.withOpacity(0.8),
                                size: isActive ? 26 : 24,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item['label'],
                              style: textStyles.labelMedium.copyWith(
                                fontSize: 11,
                                fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                                color: isActive
                                    ? colors.warning
                                    : colors.textSecondary.withOpacity(0.8),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
