import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../theme/theme_provider.dart';

class StaffDrawer extends ConsumerWidget {
  final String currentRole;
  final int? currentTabIndex;
  final ValueChanged<int>? onSelectTab;

  const StaffDrawer({
    super.key,
    required this.currentRole,
    this.currentTabIndex,
    this.onSelectTab,
  });

  Color _roleAccentColor(String role) {
    final lower = role.toLowerCase();
    if (lower.contains('admin')) return const Color(0xFF22D3EE);
    if (lower.contains('mechanic')) return const Color(0xFF10B981);
    if (lower.contains('advisor')) return const Color(0xFFF59E0B);
    return const Color(0xFF22D3EE);
  }

  IconData _roleIcon(String role) {
    final lower = role.toLowerCase();
    if (lower.contains('admin')) return Icons.admin_panel_settings_rounded;
    if (lower.contains('mechanic')) return Icons.engineering_rounded;
    if (lower.contains('advisor')) return Icons.support_agent_rounded;
    return Icons.person_rounded;
  }

  String _getDisplayName(User? user) {
    if (user?.displayName != null && user!.displayName!.trim().isNotEmpty) {
      return user.displayName!.trim();
    }
    final email = user?.email;
    if (email != null && email.contains('@')) {
      final raw = email.split('@').first;
      if (raw.isNotEmpty) {
        return raw[0].toUpperCase() + raw.substring(1);
      }
    }
    return currentRole;
  }

  String _getInitials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'A';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final user = FirebaseAuth.instance.currentUser;
    final email = user?.email ?? 'staff@autosync.com';
    final displayName = _getDisplayName(user);
    final initials = _getInitials(displayName);
    final roleLabel = currentRole.toUpperCase();
    final accentColor = _roleAccentColor(currentRole);

    final drawerBg = isDark ? const Color(0xFF0B1120) : const Color(0xFFF8FAFC);
    final cardBg = isDark ? const Color(0xFF151D2E) : Colors.white;
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.06);
    final textPrimary = isDark ? const Color(0xFFF9FAFB) : const Color(0xFF111827);
    final textSecondary = isDark ? const Color(0xFF9CA3AF) : const Color(0xFF4B5563);

    return Drawer(
      backgroundColor: drawerBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(24)),
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Profile Header Card
            Container(
              margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderColor),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: isDark
                      ? [
                          accentColor.withValues(alpha: 0.14),
                          const Color(0xFF151D2E),
                        ]
                      : [
                          accentColor.withValues(alpha: 0.12),
                          Colors.white,
                        ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.05),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: accentColor.withValues(alpha: 0.16),
                      border: Border.all(
                        color: accentColor.withValues(alpha: 0.5),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: accentColor.withValues(alpha: 0.2),
                          blurRadius: 12,
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      initials,
                      style: GoogleFonts.outfit(
                        color: accentColor,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: accentColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: accentColor.withValues(alpha: 0.35)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(_roleIcon(currentRole), size: 11, color: accentColor),
                              const SizedBox(width: 4),
                              Text(
                                roleLabel,
                                style: GoogleFonts.outfit(
                                  color: accentColor,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.outfit(
                            color: textPrimary,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          email,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.outfit(
                            color: textSecondary,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Navigation Section
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _buildSectionLabel('WORKSPACE', textSecondary),
                  const SizedBox(height: 6),

                  if (onSelectTab != null) ...[
                    _buildDrawerItem(
                      icon: Icons.dashboard_rounded,
                      title: 'Overview',
                      isActive: currentTabIndex == 0,
                      accentColor: accentColor,
                      textPrimary: textPrimary,
                      textSecondary: textSecondary,
                      onTap: () {
                        Navigator.pop(context);
                        onSelectTab!(0);
                      },
                    ),
                    _buildDrawerItem(
                      icon: Icons.assignment_rounded,
                      title: 'Jobs Board',
                      isActive: currentTabIndex == 1,
                      accentColor: accentColor,
                      textPrimary: textPrimary,
                      textSecondary: textSecondary,
                      onTap: () {
                        Navigator.pop(context);
                        onSelectTab!(1);
                      },
                    ),
                    _buildDrawerItem(
                      icon: Icons.people_alt_rounded,
                      title: 'User Management',
                      isActive: currentTabIndex == 2,
                      accentColor: accentColor,
                      textPrimary: textPrimary,
                      textSecondary: textSecondary,
                      onTap: () {
                        Navigator.pop(context);
                        onSelectTab!(2);
                      },
                    ),
                    _buildDrawerItem(
                      icon: Icons.inventory_2_rounded,
                      title: 'Parts Inventory',
                      isActive: currentTabIndex == 3,
                      accentColor: accentColor,
                      textPrimary: textPrimary,
                      textSecondary: textSecondary,
                      onTap: () {
                        Navigator.pop(context);
                        onSelectTab!(3);
                      },
                    ),
                  ] else
                    _buildDrawerItem(
                      icon: Icons.dashboard_rounded,
                      title: 'Dashboard',
                      isActive: true,
                      accentColor: accentColor,
                      textPrimary: textPrimary,
                      textSecondary: textSecondary,
                      onTap: () => Navigator.pop(context),
                    ),

                  const SizedBox(height: 20),
                  _buildSectionLabel('PREFERENCES', textSecondary),
                  const SizedBox(height: 6),

                  _buildDrawerItem(
                    icon: isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                    title: isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
                    isActive: false,
                    accentColor: isDark ? const Color(0xFFFBBF24) : const Color(0xFF4F46E5),
                    iconOverrideColor: isDark ? const Color(0xFFFBBF24) : const Color(0xFF4F46E5),
                    textPrimary: textPrimary,
                    textSecondary: textSecondary,
                    onTap: () {
                      ref.read(themeProvider.notifier).toggleTheme();
                    },
                  ),
                ],
              ),
            ),

            // Footer: Version + Logout
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Divider(color: borderColor, height: 1),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                children: [
                  _buildDrawerItem(
                    icon: Icons.logout_rounded,
                    title: 'Logout',
                    isActive: false,
                    isLogout: true,
                    accentColor: const Color(0xFFEF4444),
                    iconOverrideColor: const Color(0xFFEF4444),
                    textPrimary: const Color(0xFFEF4444),
                    textSecondary: textSecondary,
                    onTap: () async {
                      Navigator.pop(context);
                      await FirebaseAuth.instance.signOut();
                    },
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: Color(0xFF10B981),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'AutoSync • v1.0.0',
                        style: GoogleFonts.outfit(
                          color: textSecondary,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String label, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Text(
        label,
        style: GoogleFonts.outfit(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required bool isActive,
    required Color accentColor,
    required Color textPrimary,
    required Color textSecondary,
    required VoidCallback onTap,
    Color? iconOverrideColor,
    bool isLogout = false,
  }) {
    final effectiveIconColor =
        iconOverrideColor ?? (isActive ? accentColor : textSecondary);
    final effectiveTextColor =
        isLogout ? const Color(0xFFEF4444) : (isActive ? textPrimary : textSecondary);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            decoration: BoxDecoration(
              color: isLogout
                  ? const Color(0xFFEF4444).withValues(alpha: 0.1)
                  : (isActive ? accentColor.withValues(alpha: 0.14) : Colors.transparent),
              borderRadius: BorderRadius.circular(14),
              border: isLogout
                  ? Border.all(color: const Color(0xFFEF4444).withValues(alpha: 0.28))
                  : (isActive
                      ? Border.all(color: accentColor.withValues(alpha: 0.3))
                      : null),
            ),
            child: Row(
              children: [
                Icon(icon, color: effectiveIconColor, size: 22),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    title,
                    style: GoogleFonts.outfit(
                      color: effectiveTextColor,
                      fontSize: 15,
                      fontWeight: (isActive || isLogout) ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ),
                if (isActive)
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: accentColor,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
