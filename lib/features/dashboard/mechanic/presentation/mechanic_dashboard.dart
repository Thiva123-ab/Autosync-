import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/models/job_model.dart';
import '../../../../core/presentation/widgets/staff_drawer.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../admin/presentation/theme/admin_design_tokens.dart';
import '../../admin/presentation/widgets/empty_bookings_state.dart';
import '../../admin/presentation/widgets/section_header.dart';
import '../../admin/presentation/widgets/skeleton_loaders.dart';
import '../../admin/presentation/widgets/stat_card.dart';
import '../../admin/presentation/widgets/status_chip.dart';
import '../../shared/job_repository.dart';

final mechanicJobsProvider = StreamProvider.autoDispose<List<JobModel>>((ref) {
  final mechanicId = ref.watch(authStateProvider).value?.uid;
  if (mechanicId == null) return Stream.value([]);
  return ref.watch(jobRepositoryProvider).getAssignedJobs(mechanicId);
});

class MechanicDashboard extends ConsumerStatefulWidget {
  final String title;

  const MechanicDashboard({super.key, required this.title});

  @override
  ConsumerState<MechanicDashboard> createState() => _MechanicDashboardState();
}

class _MechanicDashboardState extends ConsumerState<MechanicDashboard> {
  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    final jobsAsyncValue = ref.watch(mechanicJobsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(64),
        child: ClipRRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: AppBar(
              title: Text(
                widget.title,
                style: AdminDesignTokens.sectionTitle(isDark).copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              backgroundColor: isDark
                  ? AdminDesignTokens.darkBackgroundGradient.first.withValues(alpha: 0.72)
                  : Colors.white.withValues(alpha: 0.8),
              elevation: 0,
              scrolledUnderElevation: 0,
              iconTheme: IconThemeData(color: AdminDesignTokens.textPrimary(isDark)),
              actions: [
                Semantics(
                  button: true,
                  label: isDark ? 'Switch to light theme' : 'Switch to dark theme',
                  child: IconButton(
                    constraints: const BoxConstraints(
                      minWidth: AdminDesignTokens.minTouchTarget,
                      minHeight: AdminDesignTokens.minTouchTarget,
                    ),
                    tooltip: isDark ? 'Light Mode' : 'Dark Mode',
                    onPressed: () => ref.read(themeProvider.notifier).toggleTheme(),
                    icon: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      transitionBuilder: (child, anim) => RotationTransition(
                        turns: anim,
                        child: FadeTransition(opacity: anim, child: child),
                      ),
                      child: Icon(
                        isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                        key: ValueKey(isDark),
                        color: isDark ? const Color(0xFFFBBF24) : const Color(0xFF4F46E5),
                        size: 22,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
              ],
            ),
          ),
        ),
      ),
      drawer: const StaffDrawer(currentRole: 'Mechanic'),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? AdminDesignTokens.darkBackgroundGradient
                : AdminDesignTokens.lightBackgroundGradient,
          ),
        ),
        child: SafeArea(
          child: RefreshIndicator(
            color: AdminDesignTokens.primaryAccent,
            backgroundColor: isDark ? AdminDesignTokens.darkCardColor : Colors.white,
            onRefresh: () async {
              ref.invalidate(mechanicJobsProvider);
              await Future<void>.delayed(const Duration(milliseconds: 450));
            },
            child: jobsAsyncValue.when(
              data: (jobs) {
                final activeJobs = jobs.where((j) => j.status.toLowerCase() != 'completed').toList();
                final pendingCount = activeJobs.where((j) => j.status.toLowerCase() == 'pending').length;
                final inProgressCount = activeJobs.where((j) => j.status.toLowerCase() == 'in_progress').length;
                final partsRequestedCount = activeJobs.fold<int>(0, (sum, j) => sum + j.requestedParts.length);

                final filteredJobs = activeJobs.where((j) {
                  if (_filter == 'Pending') return j.status.toLowerCase() == 'pending';
                  if (_filter == 'In Progress') return j.status.toLowerCase() == 'in_progress';
                  return true;
                }).toList();

                return ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(
                    AdminDesignTokens.spaceLg,
                    AdminDesignTokens.spaceMd,
                    AdminDesignTokens.spaceLg,
                    AdminDesignTokens.spaceXl,
                  ),
                  children: [
                    // 1. Summary Stats Row
                    _buildSummaryStatsRow(
                      totalActive: activeJobs.length,
                      pendingCount: pendingCount,
                      inProgressCount: inProgressCount,
                      partsCount: partsRequestedCount,
                    ),

                    const SizedBox(height: AdminDesignTokens.spaceXl),

                    // 2. Section Header + Filter Bar
                    SectionHeader(
                      title: 'Assigned Jobs (${activeJobs.length})',
                      icon: Icons.engineering_rounded,
                    ).animate().fade(duration: 280.ms),
                    const SizedBox(height: AdminDesignTokens.spaceMd),
                    _buildFilterBar(isDark, activeJobs.length, pendingCount, inProgressCount),
                    const SizedBox(height: AdminDesignTokens.spaceMd),

                    // 3. Jobs List or Empty State
                    if (filteredJobs.isEmpty)
                      EmptySectionState(
                        icon: Icons.check_circle_outline_rounded,
                        title: activeJobs.isEmpty
                            ? 'No assigned jobs currently'
                            : 'No $_filter jobs',
                        subtitle: activeJobs.isEmpty
                            ? 'When an admin or advisor assigns a vehicle to you, it will appear here.'
                            : 'Switch filters above to view other assigned jobs.',
                      )
                    else
                      ...filteredJobs.asMap().entries.map(
                            (entry) => JobCard(job: entry.value, index: entry.key),
                          ),
                  ],
                );
              },
              loading: () => ListView(
                padding: const EdgeInsets.all(AdminDesignTokens.spaceLg),
                children: List.generate(4, (_) => const BookingCardSkeleton()),
              ),
              error: (error, _) => ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AdminDesignTokens.spaceLg),
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AdminDesignTokens.statusCancelled.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(AdminDesignTokens.radiusCard),
                      border: Border.all(
                        color: AdminDesignTokens.statusCancelled.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Text(
                      'Error loading jobs: $error',
                      style: const TextStyle(color: AdminDesignTokens.statusCancelled),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryStatsRow({
    required int totalActive,
    required int pendingCount,
    required int inProgressCount,
    required int partsCount,
  }) {
    final stats = [
      (
        label: 'Assigned',
        value: '$totalActive',
        icon: Icons.assignment_rounded,
        color: AdminDesignTokens.secondaryAccent,
        filter: 'All',
      ),
      (
        label: 'Pending',
        value: '$pendingCount',
        icon: Icons.schedule_rounded,
        color: AdminDesignTokens.statusPending,
        filter: 'Pending',
      ),
      (
        label: 'In Progress',
        value: '$inProgressCount',
        icon: Icons.autorenew_rounded,
        color: AdminDesignTokens.statusInProgress,
        filter: 'In Progress',
      ),
      (
        label: 'Parts Req.',
        value: '$partsCount',
        icon: Icons.inventory_2_outlined,
        color: const Color(0xFFE040FB),
        filter: 'All',
      ),
    ];

    return SizedBox(
      height: 136,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: stats.length,
        separatorBuilder: (_, _) => const SizedBox(width: AdminDesignTokens.spaceMd),
        itemBuilder: (context, index) {
          final item = stats[index];
          return StatCard(
            label: item.label,
            value: item.value,
            icon: item.icon,
            accentColor: item.color,
            onTap: () => setState(() => _filter = item.filter),
          )
              .animate()
              .fade(delay: (index * 50).ms, duration: 300.ms)
              .slideY(begin: 0.08, end: 0);
        },
      ),
    );
  }

  Widget _buildFilterBar(bool isDark, int allCount, int pendingCount, int inProgressCount) {
    final filters = [
      (key: 'All', label: 'All ($allCount)', color: AdminDesignTokens.primaryAccent),
      (key: 'Pending', label: 'Pending ($pendingCount)', color: AdminDesignTokens.statusPending),
      (key: 'In Progress', label: 'Active ($inProgressCount)', color: AdminDesignTokens.statusInProgress),
    ];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? AdminDesignTokens.darkCardColor : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AdminDesignTokens.cardBorderColor(isDark)),
      ),
      child: Row(
        children: filters.map((f) {
          final isSelected = _filter == f.key;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _filter = f.key),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? f.color : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Text(
                  f.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: isSelected
                        ? const Color(0xFF0B1120)
                        : AdminDesignTokens.textSecondary(isDark),
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class JobCard extends ConsumerWidget {
  final JobModel job;
  final int index;

  const JobCard({super.key, required this.job, required this.index});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isInProgress = job.status.toLowerCase() == 'in_progress';
    final statusColor = AdminDesignTokens.colorForStatus(job.status);
    final serviceIcon = AdminDesignTokens.iconForService(job.title);
    final formattedDate = DateFormat('MMM d, h:mm a').format(job.scheduledTime);

    return Container(
      margin: const EdgeInsets.only(bottom: AdminDesignTokens.spaceMd),
      decoration: BoxDecoration(
        color: isDark ? AdminDesignTokens.darkCardColor : AdminDesignTokens.lightCardColor,
        borderRadius: BorderRadius.circular(AdminDesignTokens.radiusCard),
        border: Border.all(color: AdminDesignTokens.cardBorderColor(isDark)),
        boxShadow: [
          BoxShadow(
            color: AdminDesignTokens.cardShadowColor(isDark),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AdminDesignTokens.radiusCard),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 4, color: statusColor),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(AdminDesignTokens.spaceLg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header: Service Icon, Vehicle & Title, StatusChip
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(AdminDesignTokens.radiusIconTile),
                              border: Border.all(color: statusColor.withValues(alpha: 0.28)),
                            ),
                            child: Icon(serviceIcon, color: statusColor, size: 22),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  job.title.isEmpty ? 'General Service' : job.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AdminDesignTokens.cardTitle(isDark),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  job.vehicleInfo.isEmpty ? 'Vehicle not specified' : job.vehicleInfo,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AdminDesignTokens.cardSubtitle(isDark),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          StatusChip(status: job.status),
                        ],
                      ),

                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today_rounded,
                            size: 12,
                            color: AdminDesignTokens.textMuted(isDark),
                          ),
                          const SizedBox(width: 5),
                          Text(formattedDate, style: AdminDesignTokens.cardDate(isDark)),
                        ],
                      ),

                      if (job.description != null && job.description!.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          job.description!,
                          style: AdminDesignTokens.cardSubtitle(isDark),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],

                      if (job.requestedParts.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: job.requestedParts
                              .map(
                                (part) => Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE040FB).withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: const Color(0xFFE040FB).withValues(alpha: 0.3),
                                    ),
                                  ),
                                  child: Text(
                                    part,
                                    style: const TextStyle(
                                      color: Color(0xFFE040FB),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ],

                      const SizedBox(height: 14),
                      Divider(height: 1, color: AdminDesignTokens.cardBorderColor(isDark)),
                      const SizedBox(height: 10),

                      // Action Buttons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildActionButton(
                            icon: isInProgress ? Icons.pause_circle_outline_rounded : Icons.play_circle_outline_rounded,
                            label: isInProgress ? 'Pause' : 'Start',
                            color: AdminDesignTokens.statusPending,
                            isDark: isDark,
                            onPressed: () {
                              ref.read(jobRepositoryProvider).updateJobStatus(
                                    job.id,
                                    isInProgress ? 'pending' : 'in_progress',
                                  );
                            },
                          ),
                          _buildActionButton(
                            icon: Icons.note_add_outlined,
                            label: 'Notes',
                            color: AdminDesignTokens.statusInProgress,
                            isDark: isDark,
                            onPressed: () => _showNotesDialog(context, ref, job, isDark),
                          ),
                          _buildActionButton(
                            icon: Icons.inventory_2_outlined,
                            label: 'Parts',
                            color: const Color(0xFFE040FB),
                            isDark: isDark,
                            onPressed: () => _showPartsDialog(context, ref, job, isDark),
                          ),
                          if (isInProgress)
                            _buildActionButton(
                              icon: Icons.check_circle_outline_rounded,
                              label: 'Finish',
                              color: AdminDesignTokens.statusCompleted,
                              isDark: isDark,
                              onPressed: () {
                                ref.read(jobRepositoryProvider).updateJobStatus(job.id, 'completed');
                              },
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
    ).animate().fade(delay: (index * 60).ms, duration: 320.ms).slideY(begin: 0.08, end: 0);
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required bool isDark,
    required VoidCallback onPressed,
  }) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(12),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: AdminDesignTokens.minTouchTarget,
          minHeight: AdminDesignTokens.minTouchTarget,
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withValues(alpha: 0.25)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(height: 3),
              Text(
                label,
                style: TextStyle(
                  color: AdminDesignTokens.textPrimary(isDark),
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showNotesDialog(BuildContext context, WidgetRef ref, JobModel job, bool isDark) {
    final noteCtrl = TextEditingController(text: job.mechanicNotes ?? '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? AdminDesignTokens.darkCardColor : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Add Inspection Note',
          style: AdminDesignTokens.sectionTitle(isDark).copyWith(fontSize: 18),
        ),
        content: TextField(
          controller: noteCtrl,
          maxLines: 4,
          style: TextStyle(color: AdminDesignTokens.textPrimary(isDark)),
          decoration: InputDecoration(
            hintText: 'Type technical notes or document pre-existing damage...',
            hintStyle: TextStyle(color: AdminDesignTokens.textMuted(isDark)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AdminDesignTokens.cardBorderColor(isDark)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AdminDesignTokens.statusInProgress),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('CANCEL', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              if (noteCtrl.text.isNotEmpty) {
                await ref.read(jobRepositoryProvider).updateMechanicNotes(job.id, noteCtrl.text.trim());
                if (ctx.mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(
                      content: Text('Notes saved to database!'),
                      backgroundColor: AdminDesignTokens.statusCompleted,
                    ),
                  );
                }
              }
            },
            icon: const Icon(Icons.save_rounded, size: 18),
            label: const Text('SAVE'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AdminDesignTokens.statusInProgress,
              foregroundColor: const Color(0xFF0B1120),
            ),
          ),
        ],
      ),
    );
  }

  void _showPartsDialog(BuildContext context, WidgetRef ref, JobModel job, bool isDark) {
    final partCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? AdminDesignTokens.darkCardColor : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Request Parts',
          style: AdminDesignTokens.sectionTitle(isDark).copyWith(fontSize: 18),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'A notification will be sent to the Admin/Inventory room to prepare parts for this vehicle.',
              style: AdminDesignTokens.cardSubtitle(isDark),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: partCtrl,
              style: TextStyle(color: AdminDesignTokens.textPrimary(isDark)),
              decoration: InputDecoration(
                hintText: 'e.g. Brake Pads',
                hintStyle: TextStyle(color: AdminDesignTokens.textMuted(isDark)),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AdminDesignTokens.cardBorderColor(isDark)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFE040FB)),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('CANCEL', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () async {
              if (partCtrl.text.isNotEmpty) {
                await ref.read(jobRepositoryProvider).requestJobParts(
                      job.id,
                      job.requestedParts,
                      partCtrl.text.trim(),
                    );
                if (ctx.mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(
                      content: Text('Part requested from inventory!'),
                      backgroundColor: Color(0xFF9333EA),
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE040FB),
              foregroundColor: Colors.white,
            ),
            child: const Text('REQUEST'),
          ),
        ],
      ),
    );
  }
}
