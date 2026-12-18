import 'package:flutter/material.dart';
import '../theme/admin_design_tokens.dart';

/// Pill-shaped status badge with a leading colored dot and human-friendly label.
class StatusChip extends StatelessWidget {
  final String status;

  const StatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final color = AdminDesignTokens.colorForStatus(status);
    final label = AdminDesignTokens.labelForStatus(status);

    return Semantics(
      label: 'Status: $label',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(AdminDesignTokens.radiusPill),
          border: Border.all(color: color.withValues(alpha: 0.4), width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              label.toUpperCase(),
              style: AdminDesignTokens.statusChipText(color),
            ),
          ],
        ),
      ),
    );
  }
}
