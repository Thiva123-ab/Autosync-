import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/models/job_model.dart';
import '../../../../core/presentation/widgets/staff_drawer.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../shared/job_repository.dart';
import 'inventory_page.dart';
import 'job_board_page.dart';
import 'theme/admin_design_tokens.dart';
import 'users_page.dart';
import 'widgets/booking_card.dart';
import 'widgets/custom_bottom_nav.dart';
import 'widgets/customer_card.dart';
import 'widgets/empty_bookings_state.dart';
import 'widgets/section_header.dart';
import 'widgets/skeleton_loaders.dart';
import 'widgets/stat_card.dart';

// ---------------------------------------------------------------------------
// Existing & Overview Providers (kept compatible with UsersPage & sub-pages)
// ---------------------------------------------------------------------------

final adminUsersCountProvider = StreamProvider.autoDispose<int>((ref) {
  return FirebaseFirestore.instance.collection('users').snapshots().map((s) => s.docs.length);
});

final adminActiveJobsCountProvider = StreamProvider.autoDispose<int>((ref) {
  return FirebaseFirestore.instance
      .collection('jobs')
      .where('status', isNotEqualTo: 'completed')
      .snapshots()
      .map((s) => s.docs.length);
});

final adminCompletedJobsCountProvider = StreamProvider.autoDispose<int>((ref) {
  return FirebaseFirestore.instance
      .collection('jobs')
      .where('status', isEqualTo: 'completed')
      .snapshots()
      .map((s) => s.docs.length);
});

final adminCompletedJobsListProvider = StreamProvider.autoDispose<List<JobModel>>((ref) {
  return FirebaseFirestore.instance
      .collection('jobs')
      .where('status', isEqualTo: 'completed')
      .snapshots()
      .map((s) => s.docs.map((d) => JobModel.fromMap(d.id, d.data())).toList());
});

final adminAllUsersListProvider = StreamProvider.autoDispose<List<Map<String, dynamic>>>((ref) {
  return FirebaseFirestore.instance
      .collection('users')
      .snapshots()
      .map((s) => s.docs.map((d) => {'id': d.id, ...d.data()}).toList());
});

final adminStaffListProvider = StreamProvider.autoDispose<List<Map<String, dynamic>>>((ref) {
  return FirebaseFirestore.instance
      .collection('users')
      .where('role', isEqualTo: 'mechanic')
      .snapshots()
      .map((s) => s.docs.map((d) => {'id': d.id, ...d.data()}).toList());
});

final adminCustomerListProvider = StreamProvider.autoDispose<List<Map<String, dynamic>>>((ref) {
  return FirebaseFirestore.instance
      .collection('users')
      .where('role', isEqualTo: 'customer')
      .snapshots()
      .map((s) => s.docs.map((d) => {'id': d.id, ...d.data()}).toList());
});

final adminRecentJobsProvider = StreamProvider.autoDispose<List<JobModel>>((ref) {
  return FirebaseFirestore.instance
      .collection('jobs')
      .orderBy('scheduledTime', descending: true)
      .limit(5)
      .snapshots()
      .map((s) => s.docs.map((d) => JobModel.fromMap(d.id, d.data())).toList());
});

final adminRecentCustomersProvider = StreamProvider.autoDispose<List<Map<String, dynamic>>>((ref) {
  return FirebaseFirestore.instance
      .collection('users')
      .where('role', isEqualTo: 'customer')
      .limit(8)
      .snapshots()
      .map((s) => s.docs.map((d) => {'id': d.id, ...d.data()}).toList());
});

/// Stream of all jobs for accurate summary counters and pending badge.
final adminAllJobsProvider = StreamProvider.autoDispose<List<JobModel>>((ref) {
  return FirebaseFirestore.instance
      .collection('jobs')
      .snapshots()
      .map((s) => s.docs.map((d) => JobModel.fromMap(d.id, d.data())).toList());
});

class AdminDashboard extends ConsumerStatefulWidget {
  final String title;
  const AdminDashboard({super.key, required this.title});

  @override
  ConsumerState<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends ConsumerState<AdminDashboard> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final allJobsAsync = ref.watch(adminAllJobsProvider);

    final pendingCount = allJobsAsync.maybeWhen(
      data: (jobs) => jobs.where((j) => j.status.toLowerCase() == 'pending').length,
      orElse: () => 0,
    );

    Widget currentBody;
    switch (_currentIndex) {
      case 0:
        currentBody = _buildOverview(ref, isDark, allJobsAsync);
        break;
      case 1:
        currentBody = const JobBoardPage();
        break;
      case 2:
        currentBody = const UsersPage();
        break;
      case 3:
        currentBody = const InventoryPage();
        break;
      default:
        currentBody = _buildOverview(ref, isDark, allJobsAsync);
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      extendBody: true,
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
                // Notification bell with red dot when there are pending bookings
                Semantics(
                  button: true,
                  label: pendingCount > 0
                      ? 'Notifications, $pendingCount pending bookings'
                      : 'Notifications',
                  child: IconButton(
                    constraints: const BoxConstraints(
                      minWidth: AdminDesignTokens.minTouchTarget,
                      minHeight: AdminDesignTokens.minTouchTarget,
                    ),
                    tooltip: 'Notifications',
                    onPressed: () => _showNotificationsSheet(context, isDark, pendingCount),
                    icon: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Icon(
                          Icons.notifications_none_rounded,
                          color: AdminDesignTokens.textPrimary(isDark),
                          size: 24,
                        ),
                        if (pendingCount > 0)
                          Positioned(
                            right: 1,
                            top: 1,
                            child: Container(
                              width: 9,
                              height: 9,
                              decoration: BoxDecoration(
                                color: AdminDesignTokens.statusCancelled,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isDark
                                      ? AdminDesignTokens.darkBackgroundGradient.first
                                      : Colors.white,
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                // Clean icon switch for theme toggle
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
      drawer: StaffDrawer(
        currentRole: 'Admin',
        currentTabIndex: _currentIndex,
        onSelectTab: (index) => setState(() => _currentIndex = index),
      ),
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
          bottom: false,
          child: currentBody,
        ),
      ),
      bottomNavigationBar: CustomBottomNav(
        currentIndex: _currentIndex,
        pendingJobsCount: pendingCount,
        onTap: (index) => setState(() => _currentIndex = index),
      ),
    );
  }

  Widget _buildOverview(
    WidgetRef ref,
    bool isDark,
    AsyncValue<List<JobModel>> allJobsAsync,
  ) {
    final recentJobs = ref.watch(adminRecentJobsProvider);
    final recentCustomers = ref.watch(adminRecentCustomersProvider);

    return RefreshIndicator(
      color: AdminDesignTokens.primaryAccent,
      backgroundColor: isDark ? AdminDesignTokens.darkCardColor : Colors.white,
      onRefresh: () async {
        ref.invalidate(adminAllJobsProvider);
        ref.invalidate(adminRecentJobsProvider);
        ref.invalidate(adminRecentCustomersProvider);
        await Future<void>.delayed(const Duration(milliseconds: 500));
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AdminDesignTokens.spaceLg,
          AdminDesignTokens.spaceMd,
          AdminDesignTokens.spaceLg,
          110, // Clear floating bottom navigation bar
        ),
        children: [
          // 1. Summary Stats Row
          _buildSummaryStatsRow(allJobsAsync, isDark),

          const SizedBox(height: AdminDesignTokens.spaceXl),

          // 2. Recent Bookings Section
          SectionHeader(
            title: 'Recent Bookings',
            icon: Icons.history_rounded,
            onViewAll: () => setState(() => _currentIndex = 1),
          ).animate().fade(duration: 300.ms),
          const SizedBox(height: AdminDesignTokens.spaceMd),

          recentJobs.when(
            data: (jobs) {
              if (jobs.isEmpty) {
                return const EmptySectionState(
                  icon: Icons.event_available_rounded,
                  title: 'No recent bookings',
                  subtitle: 'New customer service bookings will appear here.',
                );
              }
              return Column(
                children: jobs.asMap().entries.map((entry) {
                  final index = entry.key;
                  final job = entry.value;
                  return BookingCard(
                    job: job,
                    onTap: () => setState(() => _currentIndex = 1),
                    onMarkInProgress: (target) => _updateBookingStatus(
                      target,
                      'in_progress',
                      'Marked "${target.title}" as In Progress',
                    ),
                    onCancelBooking: (target) => _updateBookingStatus(
                      target,
                      'cancelled',
                      'Cancelled "${target.title}"',
                    ),
                  )
                      .animate()
                      .fade(delay: (index * 60).ms, duration: 350.ms)
                      .slideY(begin: 0.08, end: 0, curve: Curves.easeOut);
                }).toList(),
              );
            },
            loading: () => Column(
              children: List.generate(3, (_) => const BookingCardSkeleton()),
            ),
            error: (err, _) => Text(
              'Error loading bookings: $err',
              style: const TextStyle(color: AdminDesignTokens.statusCancelled),
            ),
          ),

          const SizedBox(height: AdminDesignTokens.spaceXl),

          // 3. New Customers Section
          SectionHeader(
            title: 'New Customers',
            icon: Icons.person_add_alt_1_rounded,
            onViewAll: () => setState(() => _currentIndex = 2),
          ).animate().fade(delay: 150.ms, duration: 300.ms),
          const SizedBox(height: AdminDesignTokens.spaceMd),

          recentCustomers.when(
            data: (customers) {
              if (customers.isEmpty) {
                return const EmptySectionState(
                  icon: Icons.people_outline_rounded,
                  title: 'No new customers yet',
                  subtitle: 'Registered customers will appear here.',
                );
              }
              return SizedBox(
                height: 154,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: customers.length,
                  itemBuilder: (context, index) {
                    return CustomerCard(
                      customer: customers[index],
                      onTap: () => setState(() => _currentIndex = 2),
                    )
                        .animate()
                        .fade(delay: (index * 60).ms, duration: 350.ms)
                        .slideX(begin: 0.08, end: 0, curve: Curves.easeOut);
                  },
                ),
              );
            },
            loading: () => SizedBox(
              height: 154,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: List.generate(3, (_) => const CustomerCardSkeleton()),
              ),
            ),
            error: (err, _) => Text(
              'Error loading customers: $err',
              style: const TextStyle(color: AdminDesignTokens.statusCancelled),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryStatsRow(AsyncValue<List<JobModel>> allJobsAsync, bool isDark) {
    final now = DateTime.now();

    final totalCount = allJobsAsync.when(
      data: (jobs) => jobs.length.toString(),
      loading: () => '—',
      error: (_, _) => '!',
    );

    final pendingCount = allJobsAsync.when(
      data: (jobs) => jobs.where((j) => j.status.toLowerCase() == 'pending').length.toString(),
      loading: () => '—',
      error: (_, _) => '!',
    );

    final inProgressCount = allJobsAsync.when(
      data: (jobs) => jobs.where((j) => j.status.toLowerCase() == 'in_progress').length.toString(),
      loading: () => '—',
      error: (_, _) => '!',
    );

    final completedTodayCount = allJobsAsync.when(
      data: (jobs) => jobs
          .where((j) =>
              j.status.toLowerCase() == 'completed' &&
              j.scheduledTime.year == now.year &&
              j.scheduledTime.month == now.month &&
              j.scheduledTime.day == now.day)
          .length
          .toString(),
      loading: () => '—',
      error: (_, _) => '!',
    );

    final stats = [
      (
        label: 'Total Bookings',
        value: totalCount,
        icon: Icons.calendar_month_rounded,
        color: AdminDesignTokens.secondaryAccent,
      ),
      (
        label: 'Pending',
        value: pendingCount,
        icon: Icons.schedule_rounded,
        color: AdminDesignTokens.statusPending,
      ),
      (
        label: 'In Progress',
        value: inProgressCount,
        icon: Icons.autorenew_rounded,
        color: AdminDesignTokens.statusInProgress,
      ),
      (
        label: 'Completed Today',
        value: completedTodayCount,
        icon: Icons.check_circle_outline_rounded,
        color: AdminDesignTokens.statusCompleted,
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
            onTap: () => setState(() => _currentIndex = 1),
          )
              .animate()
              .fade(delay: (index * 50).ms, duration: 300.ms)
              .slideY(begin: 0.08, end: 0);
        },
      ),
    );
  }

  Future<void> _updateBookingStatus(JobModel job, String newStatus, String successMessage) async {
    try {
      await ref.read(jobRepositoryProvider).updateJobStatus(job.id, newStatus);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(successMessage),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update booking: $e'),
            backgroundColor: AdminDesignTokens.statusCancelled,
          ),
        );
      }
    }
  }

  void _showNotificationsSheet(BuildContext context, bool isDark, int pendingCount) {
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AdminDesignTokens.darkCardColor : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Notifications', style: AdminDesignTokens.sectionTitle(isDark)),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundColor: AdminDesignTokens.statusPending.withValues(alpha: 0.15),
                child: const Icon(Icons.assignment_late_outlined, color: AdminDesignTokens.statusPending),
              ),
              title: Text(
                pendingCount > 0
                    ? '$pendingCount pending booking${pendingCount == 1 ? '' : 's'} awaiting action'
                    : 'All caught up!',
                style: AdminDesignTokens.cardTitle(isDark).copyWith(fontSize: 15),
              ),
              subtitle: Text(
                pendingCount > 0
                    ? 'Tap to open the Jobs board and assign mechanics.'
                    : 'No pending bookings require immediate attention.',
                style: AdminDesignTokens.cardSubtitle(isDark),
              ),
              onTap: () {
                Navigator.pop(ctx);
                if (pendingCount > 0) setState(() => _currentIndex = 1);
              },
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
