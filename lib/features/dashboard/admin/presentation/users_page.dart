import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'admin_dashboard.dart';
import 'theme/admin_design_tokens.dart';
import 'widgets/empty_bookings_state.dart';
import 'widgets/section_header.dart';
import 'widgets/skeleton_loaders.dart';

class UsersPage extends ConsumerStatefulWidget {
  const UsersPage({super.key});

  @override
  ConsumerState<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends ConsumerState<UsersPage> {
  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final usersAsync = ref.watch(adminAllUsersListProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 104),
        child: FloatingActionButton.extended(
          onPressed: () => _showAddUserDialog(context, isDark),
          backgroundColor: AdminDesignTokens.primaryAccent,
          foregroundColor: const Color(0xFF0B1120),
          icon: const Icon(Icons.person_add_rounded),
          label: const Text('Add User', style: TextStyle(fontWeight: FontWeight.w700)),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AdminDesignTokens.spaceMd),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AdminDesignTokens.spaceLg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(
                  title: 'User Management',
                  icon: Icons.people_alt_rounded,
                ),
                const SizedBox(height: 4),
                Text(
                  'Manage roles and permissions for all users',
                  style: AdminDesignTokens.cardSubtitle(isDark),
                ),
              ],
            ),
          ),
          const SizedBox(height: AdminDesignTokens.spaceLg),
          _buildSegmentedControl(isDark),
          const SizedBox(height: AdminDesignTokens.spaceMd),
          Expanded(
            child: RefreshIndicator(
              color: AdminDesignTokens.primaryAccent,
              backgroundColor: isDark ? AdminDesignTokens.darkCardColor : Colors.white,
              onRefresh: () async {
                ref.invalidate(adminAllUsersListProvider);
                await Future<void>.delayed(const Duration(milliseconds: 400));
              },
              child: usersAsync.when(
                data: (users) {
                  final filtered = users.where((u) {
                    if (_filter == 'All') return true;
                    final role = u['role']?.toString().toLowerCase() ?? 'customer';
                    if (_filter == 'Mechanics') return role == 'mechanic';
                    if (_filter == 'Admins') return role == 'admin';
                    return role == 'customer';
                  }).toList();

                  if (filtered.isEmpty) {
                    return ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(AdminDesignTokens.spaceLg),
                      children: [
                        EmptySectionState(
                          icon: Icons.person_search_rounded,
                          title: 'No $_filter found',
                          subtitle: 'Tap "Add User" below to create a new account.',
                        ),
                      ],
                    );
                  }

                  return ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(
                      AdminDesignTokens.spaceLg,
                      4,
                      AdminDesignTokens.spaceLg,
                      140,
                    ),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) => _buildUserCard(filtered[index], index, isDark),
                  );
                },
                loading: () => ListView(
                  padding: const EdgeInsets.all(AdminDesignTokens.spaceLg),
                  children: List.generate(4, (_) => const BookingCardSkeleton()),
                ),
                error: (err, _) => Center(
                  child: Text(
                    'Error: $err',
                    style: const TextStyle(color: AdminDesignTokens.statusCancelled),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserCard(Map<String, dynamic> user, int index, bool isDark) {
    final name = (user['name'] ?? user['email']?.toString().split('@').first ?? 'Unknown User').toString();
    final email = (user['email'] ?? 'No Email').toString();
    final roleRaw = (user['role'] ?? 'customer').toString().toLowerCase();
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';

    IconData roleIcon;
    Color roleColor;
    String roleLabel;
    if (roleRaw == 'admin') {
      roleIcon = Icons.admin_panel_settings_rounded;
      roleColor = const Color(0xFFF43F5E);
      roleLabel = 'ADMIN';
    } else if (roleRaw == 'mechanic') {
      roleIcon = Icons.engineering_rounded;
      roleColor = AdminDesignTokens.statusCompleted;
      roleLabel = 'MECHANIC';
    } else if (roleRaw == 'service_advisor') {
      roleIcon = Icons.support_agent_rounded;
      roleColor = AdminDesignTokens.statusInProgress;
      roleLabel = 'ADVISOR';
    } else {
      roleIcon = Icons.person_rounded;
      roleColor = AdminDesignTokens.statusPending;
      roleLabel = 'CUSTOMER';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: AdminDesignTokens.spaceMd),
      decoration: BoxDecoration(
        color: isDark ? AdminDesignTokens.darkCardColor : AdminDesignTokens.lightCardColor,
        borderRadius: BorderRadius.circular(AdminDesignTokens.radiusCard),
        border: Border.all(color: AdminDesignTokens.cardBorderColor(isDark)),
        boxShadow: [
          BoxShadow(
            color: AdminDesignTokens.cardShadowColor(isDark),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AdminDesignTokens.radiusCard),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 4, color: roleColor),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AdminDesignTokens.spaceLg,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: roleColor.withValues(alpha: 0.16),
                        child: Text(
                          initial,
                          style: TextStyle(
                            color: roleColor,
                            fontWeight: FontWeight.w700,
                            fontSize: 18,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AdminDesignTokens.cardTitle(isDark),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              email,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AdminDesignTokens.cardDate(isDark),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                        decoration: BoxDecoration(
                          color: roleColor.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(AdminDesignTokens.radiusPill),
                          border: Border.all(color: roleColor.withValues(alpha: 0.35)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(roleIcon, size: 12, color: roleColor),
                            const SizedBox(width: 4),
                            Text(roleLabel, style: AdminDesignTokens.statusChipText(roleColor)),
                          ],
                        ),
                      ),
                      PopupMenuButton<String>(
                        icon: Icon(
                          Icons.more_vert_rounded,
                          color: AdminDesignTokens.textSecondary(isDark),
                        ),
                        color: isDark ? AdminDesignTokens.darkCardColor : Colors.white,
                        onSelected: (value) {
                          if (value == 'edit') {
                            _showEditUserDialog(context, user, isDark);
                          } else if (value == 'delete') {
                            _deleteUser(user['id']);
                          } else {
                            _changeUserRole(user['id'], value);
                          }
                        },
                        itemBuilder: (_) => [
                          const PopupMenuItem(
                            value: 'edit',
                            child: Row(
                              children: [
                                Icon(Icons.edit_outlined, size: 18),
                                SizedBox(width: 8),
                                Text('Edit Details'),
                              ],
                            ),
                          ),
                          const PopupMenuDivider(),
                          if (roleRaw != 'admin')
                            const PopupMenuItem(value: 'admin', child: Text('Make Admin')),
                          if (roleRaw != 'mechanic')
                            const PopupMenuItem(value: 'mechanic', child: Text('Make Mechanic')),
                          if (roleRaw != 'customer')
                            const PopupMenuItem(value: 'customer', child: Text('Make Customer')),
                          const PopupMenuDivider(),
                          const PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                Icon(Icons.delete_outline_rounded, color: AdminDesignTokens.statusCancelled, size: 18),
                                SizedBox(width: 8),
                                Text('Delete User', style: TextStyle(color: AdminDesignTokens.statusCancelled)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ).animate().fade(delay: (index * 45).ms, duration: 300.ms).slideY(begin: 0.08, end: 0);
  }

  Future<void> _changeUserRole(String userId, String newRole) async {
    try {
      await FirebaseFirestore.instance.collection('users').doc(userId).update({'role': newRole});
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error updating role: $e')));
      }
    }
  }

  Widget _buildSegmentedControl(bool isDark) {
    final activeColor = isDark ? AdminDesignTokens.primaryAccent : AdminDesignTokens.secondaryAccent;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AdminDesignTokens.spaceLg),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: isDark ? AdminDesignTokens.darkCardColor : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AdminDesignTokens.cardBorderColor(isDark)),
        ),
        child: Row(
          children: ['All', 'Customers', 'Mechanics', 'Admins'].map((f) {
            final isSelected = _filter == f;
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _filter = f),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: isSelected ? activeColor : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    f,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: isSelected
                          ? (isDark ? const Color(0xFF0B1120) : Colors.white)
                          : AdminDesignTokens.textSecondary(isDark),
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, bool isDark) {
    return TextField(
      controller: controller,
      style: TextStyle(color: AdminDesignTokens.textPrimary(isDark)),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: AdminDesignTokens.textSecondary(isDark)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AdminDesignTokens.cardBorderColor(isDark)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AdminDesignTokens.primaryAccent),
        ),
      ),
    );
  }

  void _showAddUserDialog(BuildContext context, bool isDark) {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    String selectedRole = 'customer';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (dialogCtx, setDialogState) => AlertDialog(
          backgroundColor: isDark ? AdminDesignTokens.darkCardColor : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('Add User', style: AdminDesignTokens.sectionTitle(isDark)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildTextField(nameCtrl, 'Full Name', isDark),
                const SizedBox(height: 12),
                _buildTextField(emailCtrl, 'Email Address', isDark),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: selectedRole,
                  dropdownColor: isDark ? AdminDesignTokens.darkCardColor : Colors.white,
                  style: TextStyle(color: AdminDesignTokens.textPrimary(isDark)),
                  decoration: InputDecoration(
                    labelText: 'Role',
                    labelStyle: TextStyle(color: AdminDesignTokens.textSecondary(isDark)),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: AdminDesignTokens.cardBorderColor(isDark)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AdminDesignTokens.primaryAccent),
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'customer', child: Text('Customer')),
                    DropdownMenuItem(value: 'mechanic', child: Text('Mechanic')),
                    DropdownMenuItem(value: 'admin', child: Text('Admin')),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      setDialogState(() => selectedRole = val);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('CANCEL', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () async {
                if (nameCtrl.text.isEmpty || emailCtrl.text.isEmpty) return;
                try {
                  await FirebaseFirestore.instance.collection('users').add({
                    'name': nameCtrl.text.trim(),
                    'email': emailCtrl.text.trim().toLowerCase(),
                    'role': selectedRole,
                    'createdAt': FieldValue.serverTimestamp(),
                  });
                  if (!ctx.mounted) return;
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('User created successfully')),
                  );
                } catch (e) {
                  if (!ctx.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AdminDesignTokens.primaryAccent,
                foregroundColor: const Color(0xFF0B1120),
              ),
              child: const Text('ADD'),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditUserDialog(BuildContext context, Map<String, dynamic> user, bool isDark) {
    final nameCtrl = TextEditingController(text: (user['name'] ?? '').toString());
    final emailCtrl = TextEditingController(text: (user['email'] ?? '').toString());
    String selectedRole = (user['role']?.toString().toLowerCase() ?? 'customer');
    if (!['admin', 'mechanic', 'customer'].contains(selectedRole)) selectedRole = 'customer';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (dialogCtx, setDialogState) => AlertDialog(
          backgroundColor: isDark ? AdminDesignTokens.darkCardColor : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('Edit User', style: AdminDesignTokens.sectionTitle(isDark)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildTextField(nameCtrl, 'Full Name', isDark),
                const SizedBox(height: 12),
                _buildTextField(emailCtrl, 'Email Address', isDark),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: selectedRole,
                  dropdownColor: isDark ? AdminDesignTokens.darkCardColor : Colors.white,
                  style: TextStyle(color: AdminDesignTokens.textPrimary(isDark)),
                  decoration: InputDecoration(
                    labelText: 'Role',
                    labelStyle: TextStyle(color: AdminDesignTokens.textSecondary(isDark)),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: AdminDesignTokens.cardBorderColor(isDark)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AdminDesignTokens.primaryAccent),
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'customer', child: Text('Customer')),
                    DropdownMenuItem(value: 'mechanic', child: Text('Mechanic')),
                    DropdownMenuItem(value: 'admin', child: Text('Admin')),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      setDialogState(() => selectedRole = val);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('CANCEL', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () async {
                if (nameCtrl.text.isEmpty || emailCtrl.text.isEmpty) return;
                try {
                  await FirebaseFirestore.instance.collection('users').doc(user['id']).update({
                    'name': nameCtrl.text.trim(),
                    'email': emailCtrl.text.trim().toLowerCase(),
                    'role': selectedRole,
                  });
                  if (!ctx.mounted) return;
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('User updated successfully')),
                  );
                } catch (e) {
                  if (!ctx.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AdminDesignTokens.primaryAccent,
                foregroundColor: const Color(0xFF0B1120),
              ),
              child: const Text('SAVE'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteUser(String userId) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? AdminDesignTokens.darkCardColor : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Delete User?', style: AdminDesignTokens.sectionTitle(isDark)),
        content: Text(
          'Are you sure you want to remove this user from the database? This cannot be undone.',
          style: AdminDesignTokens.cardSubtitle(isDark),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('CANCEL', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AdminDesignTokens.statusCancelled,
              foregroundColor: Colors.white,
            ),
            child: const Text('DELETE'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await FirebaseFirestore.instance.collection('users').doc(userId).delete();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('User deleted')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error deleting user: $e')));
        }
      }
    }
  }
}
