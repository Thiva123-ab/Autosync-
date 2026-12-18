import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../shared/job_repository.dart';
import '../../../../core/models/job_model.dart';
import 'theme/admin_design_tokens.dart';
import 'widgets/empty_bookings_state.dart';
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
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return jobsAsyncValue.when(
      data: (jobs) {
        if (jobs.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(AdminDesignTokens.spaceLg),
            child: Center(
              child: EmptySectionState(
                icon: Icons.assignment_turned_in_rounded,
                title: 'No active jobs',
                subtitle: 'All service jobs are currently completed.',
              ),
            ),
          );
        }

        // Group jobs by status
        final pendingJobs = jobs.where((j) => j.status == 'pending').toList();
        final inProgressJobs = jobs.where((j) => j.status == 'in_progress').toList();

        return ListView(
          padding: const EdgeInsets.fromLTRB(
            AdminDesignTokens.spaceLg,
            AdminDesignTokens.spaceMd,
            AdminDesignTokens.spaceLg,
            110,
          ),
          children: [
            if (pendingJobs.isNotEmpty) ...[
              Text('Queued Jobs', style: AdminDesignTokens.sectionTitle(isDark)),
              const SizedBox(height: AdminDesignTokens.spaceMd),
              ...pendingJobs.map((job) => _buildAdminJobCard(context, ref, job, AdminDesignTokens.statusPending, isDark, theme)),
              const SizedBox(height: AdminDesignTokens.spaceXl),
            ],
            if (inProgressJobs.isNotEmpty) ...[
              Text('In Progress', style: AdminDesignTokens.sectionTitle(isDark)),
              const SizedBox(height: AdminDesignTokens.spaceMd),
              ...inProgressJobs.map((job) => _buildAdminJobCard(context, ref, job, AdminDesignTokens.statusInProgress, isDark, theme)),
            ],
          ],
        );
      },
      loading: () => ListView(
        padding: const EdgeInsets.all(AdminDesignTokens.spaceLg),
        children: List.generate(4, (_) => const BookingCardSkeleton()),
      ),
      error: (error, stack) => Center(child: Text('Error: $error', style: const TextStyle(color: AdminDesignTokens.statusCancelled))),
    );
  }

  Widget _buildAdminJobCard(BuildContext context, WidgetRef ref, JobModel job, Color statusColor, bool isDark, ThemeData theme) {
    final hasMechanic = job.assignedMechanicId != null && job.assignedMechanicId!.isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(bottom: AdminDesignTokens.spaceMd),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AdminDesignTokens.radiusCard),
        border: Border.all(color: AdminDesignTokens.cardBorderColor(isDark)),
        color: isDark ? AdminDesignTokens.darkCardColor : AdminDesignTokens.lightCardColor,
        boxShadow: [BoxShadow(color: AdminDesignTokens.cardShadowColor(isDark), blurRadius: 14, offset: const Offset(0, 6))],
      ),
      child: Padding(
        padding: const EdgeInsets.all(AdminDesignTokens.spaceLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(job.title, style: AdminDesignTokens.cardTitle(isDark)),
                ),
                const SizedBox(width: 8),
                StatusChip(status: job.status),
              ],
            ),
            const SizedBox(height: 6),
            Text(job.vehicleInfo, style: AdminDesignTokens.cardSubtitle(isDark)),
                if (job.description != null && job.description!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text('Notes: ${job.description}', style: TextStyle(color: isDark ? Colors.grey.shade400 : Colors.grey.shade600, fontSize: 13, fontStyle: FontStyle.italic)),
                ],
                const SizedBox(height: 16),
                Divider(color: isDark ? Colors.white12 : Colors.black12),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(hasMechanic ? Icons.engineering : Icons.person_add_alt_1, size: 16, color: hasMechanic ? Colors.greenAccent : Colors.redAccent),
                        const SizedBox(width: 8),
                        Text(
                          hasMechanic ? 'Mechanic Assigned' : 'Unassigned',
                          style: TextStyle(color: hasMechanic ? Colors.greenAccent : Colors.redAccent, fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    ElevatedButton(
                      onPressed: () => _showAssignMechanicDialog(context, ref, job),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00C6FF),
                        foregroundColor: Colors.black87,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      ),
                      child: const Text('ASSIGN', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                    )
                  ],
                ),
              ],
            ),
          ),
    ).animate().fade().slideY(begin: 0.1);
  }

  void _showAssignMechanicDialog(BuildContext context, WidgetRef ref, JobModel job) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final mechanics = await ref.read(jobRepositoryProvider).getAvailableMechanics();
      Navigator.pop(context); // Close loading dialog

      if (mechanics.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No mechanics found!')));
        return;
      }

      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: Theme.of(context).colorScheme.surface,
          title: Text('Assign Mechanic', style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: mechanics.length,
              itemBuilder: (ctx, idx) {
                final mechanic = mechanics[idx];
                final isCurrentlyAssigned = mechanic['id'] == job.assignedMechanicId;
                
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: isCurrentlyAssigned ? Colors.green : Colors.blueGrey,
                    child: const Icon(Icons.engineering, color: Colors.white),
                  ),
                  title: Text(mechanic['email'] ?? 'Unknown', style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
                  subtitle: Text(isCurrentlyAssigned ? 'Currently Assigned' : 'Available', style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                  trailing: isCurrentlyAssigned ? const Icon(Icons.check, color: Colors.green) : null,
                  onTap: () async {
                    Navigator.pop(ctx);
                    await ref.read(jobRepositoryProvider).assignMechanicToJob(job.id, mechanic['id']);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Assigned to ${mechanic['email']}')));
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
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }
}
