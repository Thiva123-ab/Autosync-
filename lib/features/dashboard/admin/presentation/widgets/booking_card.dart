import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../../core/models/job_model.dart';
import '../theme/admin_design_tokens.dart';
import 'status_chip.dart';

/// Booking card with service-aware icon, status-tinted left accent bar,
/// press scale micro-interaction, and swipe actions (right = In Progress, left = Cancel).
class BookingCard extends StatefulWidget {
  final JobModel job;
  final VoidCallback? onTap;
  final Future<void> Function(JobModel job)? onMarkInProgress;
  final Future<void> Function(JobModel job)? onCancelBooking;

  const BookingCard({
    super.key,
    required this.job,
    this.onTap,
    this.onMarkInProgress,
    this.onCancelBooking,
  });

  @override
  State<BookingCard> createState() => _BookingCardState();
}

class _BookingCardState extends State<BookingCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final statusColor = AdminDesignTokens.colorForStatus(widget.job.status);
    final serviceIcon = AdminDesignTokens.iconForService(widget.job.title);
    final formattedDate = DateFormat('MMM d, h:mm a').format(widget.job.scheduledTime);

    final cardContent = Semantics(
      label: '${widget.job.title}, ${widget.job.vehicleInfo}, $formattedDate, Status ${AdminDesignTokens.labelForStatus(widget.job.status)}',
      button: widget.onTap != null,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) => setState(() => _isPressed = false),
        onTapCancel: () => setState(() => _isPressed = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _isPressed ? 0.98 : 1.0,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOut,
          child: Container(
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
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AdminDesignTokens.radiusCard),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Thin left status accent bar
                    Container(
                      width: 4,
                      decoration: BoxDecoration(
                        color: statusColor,
                        boxShadow: [
                          BoxShadow(
                            color: statusColor.withValues(alpha: 0.4),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(AdminDesignTokens.spaceLg),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // Service-specific icon tile
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                color: statusColor.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(AdminDesignTokens.radiusIconTile),
                                border: Border.all(
                                  color: statusColor.withValues(alpha: 0.28),
                                ),
                              ),
                              child: Icon(
                                serviceIcon,
                                color: statusColor,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 14),
                            // Service title, vehicle, and date/time
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    widget.job.title.isEmpty ? 'General Service' : widget.job.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AdminDesignTokens.cardTitle(isDark),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    widget.job.vehicleInfo.isEmpty ? 'Vehicle not specified' : widget.job.vehicleInfo,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AdminDesignTokens.cardSubtitle(isDark),
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.calendar_today_rounded,
                                        size: 12,
                                        color: AdminDesignTokens.textMuted(isDark),
                                      ),
                                      const SizedBox(width: 5),
                                      Flexible(
                                        child: Text(
                                          formattedDate,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AdminDesignTokens.cardDate(isDark),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            // Status Chip
                            StatusChip(status: widget.job.status),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    // Wrap with Dismissible for swipe-to-update actions
    return Padding(
      padding: const EdgeInsets.only(bottom: AdminDesignTokens.spaceMd),
      child: Dismissible(
        key: ValueKey('booking_${widget.job.id}'),
        direction: (widget.onMarkInProgress != null || widget.onCancelBooking != null)
            ? DismissDirection.horizontal
            : DismissDirection.none,
        confirmDismiss: (direction) async {
          if (direction == DismissDirection.startToEnd && widget.onMarkInProgress != null) {
            await widget.onMarkInProgress!(widget.job);
          } else if (direction == DismissDirection.endToStart && widget.onCancelBooking != null) {
            await widget.onCancelBooking!(widget.job);
          }
          // Return false so Firestore stream handles the UI update without crashing Dismissible tree
          return false;
        },
        background: _buildSwipeActionBg(
          alignment: Alignment.centerLeft,
          color: AdminDesignTokens.statusInProgress,
          icon: Icons.play_circle_outline_rounded,
          label: 'Mark In Progress',
        ),
        secondaryBackground: _buildSwipeActionBg(
          alignment: Alignment.centerRight,
          color: AdminDesignTokens.statusCancelled,
          icon: Icons.cancel_outlined,
          label: 'Cancel',
        ),
        child: cardContent,
      ),
    );
  }

  Widget _buildSwipeActionBg({
    required Alignment alignment,
    required Color color,
    required IconData icon,
    required String label,
  }) {
    final isLeft = alignment == Alignment.centerLeft;
    return Container(
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(AdminDesignTokens.radiusCard),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: isLeft
            ? [
                Icon(icon, color: color, size: 22),
                const SizedBox(width: 8),
                Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 13)),
              ]
            : [
                Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 13)),
                const SizedBox(width: 8),
                Icon(icon, color: color, size: 22),
              ],
      ),
    );
  }
}
