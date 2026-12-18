import 'package:flutter/material.dart';
import '../theme/admin_design_tokens.dart';

/// Compact summary stat card for the top overview row.
class StatCard extends StatefulWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color accentColor;
  final VoidCallback? onTap;

  const StatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.accentColor,
    this.onTap,
  });

  @override
  State<StatCard> createState() => _StatCardState();
}

class _StatCardState extends State<StatCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Semantics(
      label: '${widget.label}: ${widget.value}',
      button: widget.onTap != null,
      child: GestureDetector(
        onTapDown: widget.onTap != null ? (_) => setState(() => _isPressed = true) : null,
        onTapUp: widget.onTap != null ? (_) => setState(() => _isPressed = false) : null,
        onTapCancel: widget.onTap != null ? () => setState(() => _isPressed = false) : null,
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _isPressed ? 0.98 : 1.0,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOut,
          child: Container(
            width: 146,
            padding: const EdgeInsets.all(AdminDesignTokens.spaceLg),
            decoration: BoxDecoration(
              color: isDark ? AdminDesignTokens.darkCardColor : AdminDesignTokens.lightCardColor,
              borderRadius: BorderRadius.circular(AdminDesignTokens.radiusCard),
              border: Border.all(
                color: AdminDesignTokens.cardBorderColor(isDark),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: AdminDesignTokens.cardShadowColor(isDark),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: widget.accentColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: widget.accentColor.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Icon(
                        widget.icon,
                        size: 16,
                        color: widget.accentColor,
                      ),
                    ),
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: widget.accentColor.withValues(alpha: 0.7),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AdminDesignTokens.spaceMd),
                Text(
                  widget.value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AdminDesignTokens.statNumber(isDark),
                ),
                const SizedBox(height: AdminDesignTokens.spaceXs),
                Text(
                  widget.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AdminDesignTokens.statLabel(isDark),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
