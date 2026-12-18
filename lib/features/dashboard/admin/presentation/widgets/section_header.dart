import 'package:flutter/material.dart';
import '../theme/admin_design_tokens.dart';

/// Section header with leading icon, semibold title, and optional "View all" action.
class SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback? onViewAll;

  const SectionHeader({
    super.key,
    required this.title,
    required this.icon,
    this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: AdminDesignTokens.primaryAccent.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: AdminDesignTokens.primaryAccent,
            size: 18,
          ),
        ),
        const SizedBox(width: AdminDesignTokens.spaceSm),
        Expanded(
          child: Text(
            title,
            style: AdminDesignTokens.sectionTitle(isDark),
          ),
        ),
        if (onViewAll != null)
          Semantics(
            button: true,
            label: 'View all $title',
            child: InkWell(
              onTap: onViewAll,
              borderRadius: BorderRadius.circular(8),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AdminDesignTokens.minTouchTarget,
                  minWidth: AdminDesignTokens.minTouchTarget,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'View all',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? AdminDesignTokens.primaryAccent
                              : AdminDesignTokens.secondaryAccent,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: isDark
                            ? AdminDesignTokens.primaryAccent
                            : AdminDesignTokens.secondaryAccent,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
