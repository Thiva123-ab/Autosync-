import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/admin_design_tokens.dart';

/// Horizontal customer card displaying circular initials avatar, name, and phone or joined date.
class CustomerCard extends StatefulWidget {
  final Map<String, dynamic> customer;
  final VoidCallback? onTap;

  const CustomerCard({
    super.key,
    required this.customer,
    this.onTap,
  });

  @override
  State<CustomerCard> createState() => _CustomerCardState();
}

class _CustomerCardState extends State<CustomerCard> {
  bool _isPressed = false;

  String _getInitials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  String _getSubtitleText() {
    final phone = widget.customer['phone']?.toString().trim();
    if (phone != null && phone.isNotEmpty) {
      return phone;
    }
    final createdAt = widget.customer['createdAt'];
    if (createdAt is Timestamp) {
      return 'Joined ${DateFormat('MMM d').format(createdAt.toDate())}';
    }
    final email = widget.customer['email']?.toString().trim();
    if (email != null && email.isNotEmpty) {
      return email;
    }
    return 'Customer';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final name = (widget.customer['name'] ?? widget.customer['email']?.toString().split('@').first ?? 'Customer').toString();
    final initials = _getInitials(name);
    final subtitle = _getSubtitleText();

    return Semantics(
      label: 'Customer $name, $subtitle',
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
            width: 152,
            margin: const EdgeInsets.only(right: AdminDesignTokens.spaceMd),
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
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AdminDesignTokens.primaryAccent.withValues(alpha: 0.25),
                        AdminDesignTokens.secondaryAccent.withValues(alpha: 0.25),
                      ],
                    ),
                    border: Border.all(
                      color: AdminDesignTokens.primaryAccent.withValues(alpha: 0.5),
                      width: 1.5,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    initials,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: isDark ? AdminDesignTokens.primaryAccent : AdminDesignTokens.secondaryAccent,
                    ),
                  ),
                ),
                const SizedBox(height: AdminDesignTokens.spaceMd),
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AdminDesignTokens.cardTitle(isDark).copyWith(fontSize: 14.5),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AdminDesignTokens.cardDate(isDark),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
