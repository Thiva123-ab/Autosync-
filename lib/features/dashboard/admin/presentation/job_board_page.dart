import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/models/job_model.dart';
import '../../shared/job_repository.dart';
import 'theme/admin_design_tokens.dart';
import 'widgets/empty_bookings_state.dart';
import 'widgets/section_header.dart';
import 'widgets/skeleton_loaders.dart';
import 'widgets/status_chip.dart';

final adminAllActiveJobsProvider = StreamProvider.autoDispose<List<JobModel>>((ref) {
  return ref.watch(jobRepositoryProvider).getAllActiveJobs();
});

class JobBoardPage extends ConsumerWidget {
  const JobBoardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final jobsAsyncValue = ref.watch(adminAllActiveJobsProvider);
    final usersAsyncValue = ref.watch(usersByIdProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return RefreshIndicator(
      color: AdminDesignTokens.primaryAccent,
      backgroundColor: isDark ? AdminDesignTokens.darkCardColor : Colors.white,
      onRefresh: () async {
        ref.invalidate(adminAllActiveJobsProvider);
        ref.invalidate(usersByIdProvider);
        await Future<void>.delayed(const Duration(milliseconds: 400));
      },
      child: jobsAsyncValue.when(
        data: (jobs) {
          return usersAsyncValue.when(
            data: (usersById) {
              if (jobs.isEmpty) {
                return ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(
                    AdminDesignTokens.spaceLg,
                    AdminDesignTokens.spaceXl,
                    AdminDesignTokens.spaceLg,
                    110,
                  ),
                  children: const [
                    EmptySectionState(
                      icon: Icons.assignment_turned_in_rounded,
                      title: 'No active jobs',
                      subtitle: 'All service jobs are currently completed.',
                    ),
                  ],
                );
              }

              final pendingJobs = jobs.where((j) => j.status.toLowerCase() == 'pending').toList();
              final inProgressJobs = jobs.where((j) => j.status.toLowerCase() == 'in_progress').toList();

              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  AdminDesignTokens.spaceLg,
                  AdminDesignTokens.spaceMd,
                  AdminDesignTokens.spaceLg,
                  110,
                ),
                children: [
                  if (pendingJobs.isNotEmpty) ...[
                    SectionHeader(
                      title: 'Queued Jobs (${pendingJobs.length})',
                      icon: Icons.schedule_rounded,
                    ).animate().fade(duration: 250.ms),
                    const SizedBox(height: AdminDesignTokens.spaceMd),
                    ...pendingJobs.asMap().entries.map(
                          (entry) => _buildAdminJobCard(
                            context,
                            ref,
                            entry.value,
                            entry.key,
                            AdminDesignTokens.statusPending,
                            isDark,
                            usersById,
                          ),
                        ),
                    const SizedBox(height: AdminDesignTokens.spaceXl),
                  ],
                  if (inProgressJobs.isNotEmpty) ...[
                    SectionHeader(
                      title: 'In Progress (${inProgressJobs.length})',
                      icon: Icons.autorenew_rounded,
                    ).animate().fade(duration: 250.ms),
                    const SizedBox(height: AdminDesignTokens.spaceMd),
                    ...inProgressJobs.asMap().entries.map(
                          (entry) => _buildAdminJobCard(
                            context,
                            ref,
                            entry.value,
                            entry.key,
                            AdminDesignTokens.statusInProgress,
                            isDark,
                            usersById,
                          ),
                        ),
                  ],
                ],
              );
            },
            loading: () => ListView(
              padding: const EdgeInsets.all(AdminDesignTokens.spaceLg),
              children: List.generate(4, (_) => const BookingCardSkeleton()),
            ),
            error: (error, _) => Center(
              child: Text(
                'Error: $error',
                style: const TextStyle(color: AdminDesignTokens.statusCancelled),
              ),
            ),
          );
        },
        loading: () => ListView(
          padding: const EdgeInsets.all(AdminDesignTokens.spaceLg),
          children: List.generate(4, (_) => const BookingCardSkeleton()),
        ),
        error: (error, _) => Center(
          child: Text(
            'Error: $error',
            style: const TextStyle(color: AdminDesignTokens.statusCancelled),
          ),
        ),
      ),
    );
  }

  Widget _buildAdminJobCard(
    BuildContext context,
    WidgetRef ref,
    JobModel job,
    int index,
    Color statusColor,
    bool isDark,
    Map<String, Map<String, dynamic>> usersById,
  ) {
    final assignedId = job.assignedMechanicId?.trim() ?? '';
    final assignedUser = assignedId.isEmpty ? null : usersById[assignedId];
    final hasMechanic = assignedUser != null;
    final assignedName = JobRepository.displayNameForUser(assignedUser);
    final assignmentLabel = hasMechanic
        ? assignedName
        : (assignedId.isNotEmpty ? 'Mechanic not in database' : 'Unassigned');
    final assignmentColor = hasMechanic
        ? AdminDesignTokens.statusCompleted
        : (assignedId.isNotEmpty
            ? AdminDesignTokens.statusCancelled
            : AdminDesignTokens.statusInProgress);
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
              // Left status accent bar
              Container(width: 4, color: statusColor),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(AdminDesignTokens.spaceLg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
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
                            child: Icon(serviceIcon, color: statusColor, size: 20),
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
                          'Notes: ${job.description}',
                          style: AdminDesignTokens.cardSubtitle(isDark).copyWith(
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      Divider(
                        height: 1,
                        color: AdminDesignTokens.cardBorderColor(isDark),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  hasMechanic ? Icons.engineering_rounded : Icons.person_add_alt_1_rounded,
                                  size: 16,
                                  color: assignmentColor,
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    assignmentLabel,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: assignmentColor,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            height: 36,
                            child: ElevatedButton.icon(
                              onPressed: () => _showAssignMechanicDialog(context, ref, job),
                              icon: Icon(
                                hasMechanic ? Icons.swap_horiz_rounded : Icons.person_add_rounded,
                                size: 15,
                              ),
                              label: Text(
                                hasMechanic ? 'REASSIGN' : 'ASSIGN',
                                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: hasMechanic
                                    ? const Color(0xFF10B981)
                                    : const Color(0xFF6366F1),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                padding: const EdgeInsets.symmetric(horizontal: 14),
                              ),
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
    ).animate().fade(delay: (index * 50).ms, duration: 320.ms).slideY(begin: 0.08, end: 0);
  }

  Future<void> _showAssignMechanicDialog(BuildContext context, WidgetRef ref, JobModel job) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final mechanics = await ref.read(jobRepositoryProvider).getAvailableMechanics();
      if (!context.mounted) return;
      Navigator.pop(context); // Close loading

      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: isDark ? AdminDesignTokens.darkCardColor : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('Assign Mechanic', style: AdminDesignTokens.sectionTitle(isDark)),
          content: mechanics.isEmpty
              ? Text(
                  'No mechanics found in the system.',
                  style: AdminDesignTokens.cardSubtitle(isDark),
                )
              : SizedBox(
                  width: double.maxFinite,
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: mechanics.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final m = mechanics[index];
                      final name = JobRepository.displayNameForUser(m);
                      final email = (m['email'] ?? '').toString();
                      return ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: AdminDesignTokens.cardBorderColor(isDark)),
                        ),
                        leading: CircleAvatar(
                          backgroundColor: AdminDesignTokens.statusCompleted.withValues(alpha: 0.16),
                          child: const Icon(Icons.engineering_rounded, color: AdminDesignTokens.statusCompleted),
                        ),
                        title: Text(name, style: AdminDesignTokens.cardTitle(isDark).copyWith(fontSize: 15)),
                        subtitle: Text(email, style: AdminDesignTokens.cardDate(isDark)),
                        onTap: () async {
                          try {
                            await ref.read(jobRepositoryProvider).assignMechanicToJob(
                                  job.id,
                                  (m['id'] ?? '').toString(),
                                );
                            if (!ctx.mounted) return;
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Assigned to $name'),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          } catch (e) {
                            if (!ctx.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('$e'.replaceAll('Exception: ', '')),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          }
                        },
                      );
                    },
                  ),
                ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('CANCEL', style: TextStyle(color: Colors.grey)),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }
}
