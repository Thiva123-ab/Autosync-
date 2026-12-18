import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/admin_design_tokens.dart';

/// Shimmer skeleton loaders for Admin Dashboard sections while streams are loading.
class BookingCardSkeleton extends StatelessWidget {
  const BookingCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDark ? AdminDesignTokens.darkCardColor : Colors.white;
    final blockColor = isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.06);

    return Container(
      margin: const EdgeInsets.only(bottom: AdminDesignTokens.spaceMd),
      padding: const EdgeInsets.all(AdminDesignTokens.spaceLg),
      decoration: BoxDecoration(
        color: baseColor,
        borderRadius: BorderRadius.circular(AdminDesignTokens.radiusCard),
        border: Border.all(color: AdminDesignTokens.cardBorderColor(isDark)),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: blockColor,
              borderRadius: BorderRadius.circular(AdminDesignTokens.radiusIconTile),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 14,
                  width: 140,
                  decoration: BoxDecoration(color: blockColor, borderRadius: BorderRadius.circular(6)),
                ),
                const SizedBox(height: 8),
                Container(
                  height: 11,
                  width: 100,
                  decoration: BoxDecoration(color: blockColor, borderRadius: BorderRadius.circular(6)),
                ),
                const SizedBox(height: 8),
                Container(
                  height: 10,
                  width: 80,
                  decoration: BoxDecoration(color: blockColor, borderRadius: BorderRadius.circular(6)),
                ),
              ],
            ),
          ),
          Container(
            height: 24,
            width: 72,
            decoration: BoxDecoration(
              color: blockColor,
              borderRadius: BorderRadius.circular(AdminDesignTokens.radiusPill),
            ),
          ),
        ],
      ),
    )
        .animate(onPlay: (controller) => controller.repeat())
        .shimmer(duration: 1200.ms, color: isDark ? Colors.white10 : Colors.black12);
  }
}

class CustomerCardSkeleton extends StatelessWidget {
  const CustomerCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDark ? AdminDesignTokens.darkCardColor : Colors.white;
    final blockColor = isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.06);

    return Container(
      width: 152,
      margin: const EdgeInsets.only(right: AdminDesignTokens.spaceMd),
      padding: const EdgeInsets.all(AdminDesignTokens.spaceLg),
      decoration: BoxDecoration(
        color: baseColor,
        borderRadius: BorderRadius.circular(AdminDesignTokens.radiusCard),
        border: Border.all(color: AdminDesignTokens.cardBorderColor(isDark)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(color: blockColor, shape: BoxShape.circle),
          ),
          const SizedBox(height: 12),
          Container(
            height: 13,
            width: 90,
            decoration: BoxDecoration(color: blockColor, borderRadius: BorderRadius.circular(6)),
          ),
          const SizedBox(height: 6),
          Container(
            height: 10,
            width: 70,
            decoration: BoxDecoration(color: blockColor, borderRadius: BorderRadius.circular(6)),
          ),
        ],
      ),
    )
        .animate(onPlay: (controller) => controller.repeat())
        .shimmer(duration: 1200.ms, color: isDark ? Colors.white10 : Colors.black12);
  }
}
