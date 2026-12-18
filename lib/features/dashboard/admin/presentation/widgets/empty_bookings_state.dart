import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/admin_design_tokens.dart';

/// Empty state card with subtle illustration when a section has no records.
class EmptySectionState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const EmptySectionState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      decoration: BoxDecoration(
        color: isDark ? AdminDesignTokens.darkCardColor : AdminDesignTokens.lightCardColor,
        borderRadius: BorderRadius.circular(AdminDesignTokens.radiusCard),
        border: Border.all(color: AdminDesignTokens.cardBorderColor(isDark)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AdminDesignTokens.primaryAccent.withValues(alpha: 0.1),
              border: Border.all(
                color: AdminDesignTokens.primaryAccent.withValues(alpha: 0.25),
              ),
            ),
            child: Icon(
              icon,
              size: 32,
              color: AdminDesignTokens.primaryAccent,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AdminDesignTokens.cardTitle(isDark),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: AdminDesignTokens.cardSubtitle(isDark),
          ),
        ],
      ),
    ).animate().fade(duration: 300.ms);
  }
}
