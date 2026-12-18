import 'dart:ui';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/models/job_model.dart';
import '../../../core/presentation/widgets/theme_toggle_button.dart';
import '../../../core/routing/route_names.dart';
import '../../dashboard/shared/job_repository.dart';

final customerJobsProvider = StreamProvider.autoDispose<List<JobModel>>((ref) {
  final customerId = FirebaseAuth.instance.currentUser?.uid;
  if (customerId == null) return const Stream.empty();
  return ref.watch(jobRepositoryProvider).getCustomerJobs(customerId);
});

class CustomerHomePage extends ConsumerWidget {
  final String title;

  const CustomerHomePage({super.key, required this.title});

  String _getGreetingName() {
    final user = FirebaseAuth.instance.currentUser;
    if (user?.displayName != null && user!.displayName!.trim().isNotEmpty) {
      return user.displayName!.trim().split(' ').first;
    }
    final email = user?.email;
    if (email != null && email.contains('@')) {
      final raw = email.split('@').first;
      if (raw.isNotEmpty) {
        return raw[0].toUpperCase() + raw.substring(1);
      }
    }
    return 'Driver';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final jobsAsyncValue = ref.watch(customerJobsProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final userName = _getGreetingName();

    final bgColors = isDark
        ? const [Color(0xFF0A0E1A), Color(0xFF141B2D), Color(0xFF0F172A)]
        : const [Color(0xFFF4F7FC), Color(0xFFE9F0FA), Color(0xFFF8FAFF)];

    final appBarBg = isDark
        ? const Color(0xFF0A0E1A).withValues(alpha: 0.78)
        : Colors.white.withValues(alpha: 0.85);

    final primaryText = isDark ? Colors.white : const Color(0xFF161C2C);
    final secondaryText = isDark ? Colors.grey.shade400 : const Color(0xFF5A657D);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(64),
        child: ClipRRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
            child: AppBar(
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF0072FF), Color(0xFF00C6FF)],
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.directions_car_filled_rounded, color: Colors.white, size: 18),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      title,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                        color: primaryText,
                      ),
                    ),
                  ),
                ],
              ),
              backgroundColor: appBarBg,
              elevation: 0,
              scrolledUnderElevation: 0,
              actions: [
                const ThemeToggleButton().animate().fade(delay: 100.ms),
                const SizedBox(width: 6),
                IconButton(
                  tooltip: 'AI Service Assistant',
                  icon: Icon(Icons.chat_bubble_outline_rounded, color: theme.colorScheme.primary),
                  onPressed: () => context.pushNamed(RouteNames.chatbot),
                ).animate().scale(delay: 180.ms, duration: 350.ms, curve: Curves.easeOutBack),
                IconButton(
                  tooltip: 'Sign Out',
                  icon: Icon(Icons.logout_rounded, color: secondaryText),
                  onPressed: () async {
                    await FirebaseAuth.instance.signOut();
                  },
                ),
                const SizedBox(width: 4),
              ],
            ),
          ),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: bgColors,
          ),
        ),
        child: SafeArea(
          child: jobsAsyncValue.when(
            data: (jobs) {
              final activeCount = jobs.where((j) => j.status != 'completed').length;
              final inProgressCount = jobs.where((j) => j.status == 'in_progress').length;
              final completedCount = jobs.where((j) => j.status == 'completed').length;

              return ListView(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 100),
                children: [
                  _buildHeroBanner(
                    context: context,
                    userName: userName,
                    activeCount: activeCount,
                    inProgressCount: inProgressCount,
                    isDark: isDark,
                  ).animate().fade(duration: 400.ms).slideY(begin: 0.08, curve: Curves.easeOutQuad),
                  const SizedBox(height: 18),
                  _buildQuickActions(context, isDark, primaryText, secondaryText)
                      .animate()
                      .fade(delay: 100.ms, duration: 400.ms)
                      .slideY(begin: 0.08, curve: Curves.easeOutQuad),
                  const SizedBox(height: 22),
                  _buildPopularServicesSection(context, isDark, primaryText, secondaryText)
                      .animate()
                      .fade(delay: 180.ms, duration: 400.ms),
                  const SizedBox(height: 22),
                  if (jobs.isNotEmpty) ...[
                    _buildStatsRow(
                      total: jobs.length,
                      active: activeCount,
                      completed: completedCount,
                      isDark: isDark,
                      primaryText: primaryText,
                      secondaryText: secondaryText,
                    ).animate().fade(delay: 220.ms, duration: 400.ms),
                    const SizedBox(height: 20),
                  ],
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Your Services',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: primaryText,
                        ),
                      ),
                      if (jobs.isNotEmpty)
                        Text(
                          '${jobs.length} ${jobs.length == 1 ? 'booking' : 'bookings'}',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: secondaryText,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (jobs.isEmpty)
                    _buildEmptyStateCard(context, isDark, primaryText, secondaryText)
                  else
                    ...List.generate(
                      jobs.length,
                      (index) => _buildServiceCard(
                        context: context,
                        job: jobs[index],
                        index: index,
                        isDark: isDark,
                        primaryText: primaryText,
                        secondaryText: secondaryText,
                      ),
                    ),
                ],
              );
            },
            loading: () => const Center(
              child: CircularProgressIndicator(color: Color(0xFF00C6FF)),
            ),
            error: (error, stack) => Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.redAccent.withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    'Error loading services: $error',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.pushNamed(RouteNames.booking),
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text(
          'Book Service',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: Colors.white,
            letterSpacing: 0.4,
          ),
        ),
        backgroundColor: const Color(0xFF0072FF),
        elevation: 6,
      ).animate().slideY(begin: 1.0, curve: Curves.easeOutBack, duration: 550.ms),
    );
  }

  Widget _buildHeroBanner({
    required BuildContext context,
    required String userName,
    required int activeCount,
    required int inProgressCount,
    required bool isDark,
  }) {
    final subtitleText = activeCount == 0
        ? 'Your vehicle is all caught up. Ready for your next checkup?'
        : inProgressCount > 0
            ? '$inProgressCount service${inProgressCount > 1 ? 's' : ''} currently in progress at the garage.'
            : 'You have $activeCount upcoming service${activeCount > 1 ? 's' : ''} scheduled.';

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF005BEA), Color(0xFF00C6FB)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0072FF).withValues(alpha: isDark ? 0.35 : 0.25),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            Positioned(
              right: -28,
              top: -28,
              child: Container(
                width: 130,
                height: 130,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.12),
                ),
              ),
            ),
            Positioned(
              right: 24,
              bottom: -36,
              child: Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.verified_rounded, color: Colors.white, size: 14),
                        SizedBox(width: 5),
                        Text(
                          'AUTOSYNC CARE',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Hello, $userName!',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitleText,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 13.5,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton.icon(
                    onPressed: () => context.pushNamed(RouteNames.booking),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF005BEA),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.calendar_month_rounded, size: 18),
                    label: const Text(
                      'Schedule Service',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions(
    BuildContext context,
    bool isDark,
    Color primaryText,
    Color secondaryText,
  ) {
    return Row(
      children: [
        Expanded(
          child: _buildActionCard(
            icon: Icons.build_circle_rounded,
            iconColor: const Color(0xFF0072FF),
            title: 'Book Service',
            subtitle: 'Pick date & time',
            isDark: isDark,
            primaryText: primaryText,
            secondaryText: secondaryText,
            onTap: () => context.pushNamed(RouteNames.booking),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildActionCard(
            icon: Icons.smart_toy_rounded,
            iconColor: const Color(0xFF00BFA5),
            title: 'AI Assistant',
            subtitle: 'Vehicle help 24/7',
            isDark: isDark,
            primaryText: primaryText,
            secondaryText: secondaryText,
            onTap: () => context.pushNamed(RouteNames.chatbot),
          ),
        ),
      ],
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool isDark,
    required Color primaryText,
    required Color secondaryText,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: isDark ? Colors.white.withValues(alpha: 0.06) : Colors.white,
            border: Border.all(
              color: isDark ? Colors.white.withValues(alpha: 0.1) : const Color(0xFFE2E8F0),
            ),
            boxShadow: isDark
                ? null
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: primaryText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: secondaryText,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPopularServicesSection(
    BuildContext context,
    bool isDark,
    Color primaryText,
    Color secondaryText,
  ) {
    final services = [
      (Icons.oil_barrel_rounded, 'Oil Change', const Color(0xFFFF9100)),
      (Icons.tire_repair_rounded, 'Tyre Care', const Color(0xFF00C6FF)),
      (Icons.speed_rounded, 'Diagnostics', const Color(0xFF7C4DFF)),
      (Icons.car_repair_rounded, 'Full Service', const Color(0xFF00E676)),
      (Icons.local_car_wash_rounded, 'Wash & Clean', const Color(0xFF29B6F6)),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Services',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: primaryText,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 92,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: services.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final (icon, label, color) = services[index];
              return Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => context.pushNamed(RouteNames.booking),
                  borderRadius: BorderRadius.circular(16),
                  child: Ink(
                    width: 96,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white,
                      border: Border.all(
                        color: isDark ? Colors.white.withValues(alpha: 0.1) : const Color(0xFFE2E8F0),
                      ),
                      boxShadow: isDark
                          ? null
                          : [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.03),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.14),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(icon, color: color, size: 20),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          label,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: primaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildStatsRow({
    required int total,
    required int active,
    required int completed,
    required bool isDark,
    required Color primaryText,
    required Color secondaryText,
  }) {
    return Row(
      children: [
        Expanded(
          child: _buildStatChip(
            label: 'Total',
            value: '$total',
            color: const Color(0xFF0072FF),
            isDark: isDark,
            primaryText: primaryText,
            secondaryText: secondaryText,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildStatChip(
            label: 'Active',
            value: '$active',
            color: const Color(0xFFFF9100),
            isDark: isDark,
            primaryText: primaryText,
            secondaryText: secondaryText,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildStatChip(
            label: 'Completed',
            value: '$completed',
            color: const Color(0xFF00C853),
            isDark: isDark,
            primaryText: primaryText,
            secondaryText: secondaryText,
          ),
        ),
      ],
    );
  }

  Widget _buildStatChip({
    required String label,
    required String value,
    required Color color,
    required bool isDark,
    required Color primaryText,
    required Color secondaryText,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white,
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.09) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: secondaryText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyStateCard(
    BuildContext context,
    bool isDark,
    Color primaryText,
    Color secondaryText,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white,
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.1) : const Color(0xFFE2E8F0),
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF0072FF).withValues(alpha: 0.16),
                  const Color(0xFF00C6FF).withValues(alpha: 0.16),
                ],
              ),
            ),
            child: const Icon(
              Icons.directions_car_outlined,
              size: 52,
              color: Color(0xFF0072FF),
            ),
          ).animate().fade(duration: 500.ms).scale(curve: Curves.easeOutBack),
          const SizedBox(height: 18),
          Text(
            'No upcoming services',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: primaryText,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Your vehicle is all caught up! Book a maintenance check whenever you need.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              height: 1.4,
              color: secondaryText,
            ),
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: () => context.pushNamed(RouteNames.booking),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF0072FF),
              side: const BorderSide(color: Color(0xFF0072FF)),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
            label: const Text(
              'Book Your First Service',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    ).animate().fade(delay: 240.ms, duration: 400.ms);
  }

  Widget _buildServiceCard({
    required BuildContext context,
    required JobModel job,
    required int index,
    required bool isDark,
    required Color primaryText,
    required Color secondaryText,
  }) {
    final (statusColor, statusLabel, statusIcon) = _statusStyle(job.status);
    final formattedDate = DateFormat('MMM dd, yyyy • hh:mm a').format(job.scheduledTime);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: isDark ? Colors.white.withValues(alpha: 0.06) : Colors.white,
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.1) : const Color(0xFFE2E8F0),
        ),
        boxShadow: isDark
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => _showJobDetailsSheet(context, job, isDark, primaryText, secondaryText),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(statusIcon, color: statusColor, size: 24),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            job.title,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 16.5,
                              color: primaryText,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              Icon(Icons.directions_car_rounded, size: 14, color: secondaryText),
                              const SizedBox(width: 5),
                              Expanded(
                                child: Text(
                                  job.vehicleInfo,
                                  style: TextStyle(color: secondaryText, fontSize: 13.5),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: statusColor.withValues(alpha: 0.35)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(shape: BoxShape.circle, color: statusColor),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            statusLabel,
                            style: TextStyle(
                              color: statusColor,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Divider(
                  height: 1,
                  color: isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xFFEDF2F7),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.schedule_rounded, size: 15, color: secondaryText),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        formattedDate,
                        style: TextStyle(color: secondaryText, fontSize: 12.5),
                      ),
                    ),
                    if (job.quoteAmount != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0072FF).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'Quote: \$${job.quoteAmount!.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: Color(0xFF0072FF),
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ).animate().fade(duration: 380.ms, delay: (index * 80).ms).slideY(begin: 0.08, curve: Curves.easeOutQuad);
  }

  (Color, String, IconData) _statusStyle(String status) {
    switch (status) {
      case 'completed':
        return (const Color(0xFF00C853), 'COMPLETED', Icons.check_circle_rounded);
      case 'in_progress':
        return (const Color(0xFFFF9100), 'IN PROGRESS', Icons.timelapse_rounded);
      default:
        return (const Color(0xFF0072FF), 'PENDING', Icons.build_circle_outlined);
    }
  }

  void _showJobDetailsSheet(
    BuildContext context,
    JobModel job,
    bool isDark,
    Color primaryText,
    Color secondaryText,
  ) {
    final (statusColor, statusLabel, statusIcon) = _statusStyle(job.status);
    final formattedDate = DateFormat('EEEE, MMM dd, yyyy • hh:mm a').format(job.scheduledTime);

    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? const Color(0xFF141B2D) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 14, 22, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: secondaryText.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(statusIcon, color: statusColor, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        job.title,
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: primaryText),
                      ),
                      Text(
                        statusLabel,
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: statusColor),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            _detailRow(Icons.directions_car_rounded, 'Vehicle', job.vehicleInfo, primaryText, secondaryText),
            const SizedBox(height: 10),
            _detailRow(Icons.schedule_rounded, 'Scheduled', formattedDate, primaryText, secondaryText),
            if (job.description != null && job.description!.trim().isNotEmpty) ...[
              const SizedBox(height: 10),
              _detailRow(Icons.notes_rounded, 'Description', job.description!, primaryText, secondaryText),
            ],
            if (job.mechanicNotes != null && job.mechanicNotes!.trim().isNotEmpty) ...[
              const SizedBox(height: 10),
              _detailRow(Icons.engineering_rounded, 'Mechanic Notes', job.mechanicNotes!, primaryText, secondaryText),
            ],
            if (job.quoteAmount != null) ...[
              const SizedBox(height: 10),
              _detailRow(
                Icons.receipt_long_rounded,
                'Estimated Quote',
                '\$${job.quoteAmount!.toStringAsFixed(2)} (${job.customerApproved ? 'Approved' : 'Pending Approval'})',
                primaryText,
                secondaryText,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _detailRow(
    IconData icon,
    String label,
    String value,
    Color primaryText,
    Color secondaryText,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: const Color(0xFF0072FF)),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(fontSize: 11.5, color: secondaryText)),
              const SizedBox(height: 2),
              Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: primaryText)),
            ],
          ),
        ),
      ],
    );
  }
}
