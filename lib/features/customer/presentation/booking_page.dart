import 'dart:ui';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/models/job_model.dart';
import '../../../core/presentation/widgets/theme_toggle_button.dart';
import '../../dashboard/shared/job_repository.dart';

class BookingPage extends ConsumerStatefulWidget {
  const BookingPage({super.key});

  @override
  ConsumerState<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends ConsumerState<BookingPage> {
  final _formKey = GlobalKey<FormState>();
  final _vehicleController = TextEditingController();
  String? _selectedService;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  bool _isLoading = false;

  static const List<Map<String, dynamic>> _services = [
    {'name': 'Oil Change', 'icon': Icons.water_drop_outlined},
    {'name': 'Tyre Punch/Replacement', 'icon': Icons.tire_repair_rounded},
    {'name': 'Engine Diagnostics', 'icon': Icons.engineering_rounded},
    {'name': 'Brake Pad Replacement', 'icon': Icons.album_outlined},
    {'name': 'Full Service', 'icon': Icons.verified_rounded},
    {'name': 'Washing & Cleaning', 'icon': Icons.local_car_wash_rounded},
    {'name': 'Other', 'icon': Icons.build_circle_outlined},
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final bgColors = isDark
        ? const [Color(0xFF0A0E1A), Color(0xFF141B2D), Color(0xFF0F172A)]
        : const [Color(0xFFF4F7FC), Color(0xFFE9F0FA), Color(0xFFF8FAFF)];

    final appBarBg = isDark
        ? const Color(0xFF0A0E1A).withValues(alpha: 0.78)
        : Colors.white.withValues(alpha: 0.85);

    final cardBg = isDark
        ? Colors.white.withValues(alpha: 0.05)
        : Colors.white.withValues(alpha: 0.9);

    final cardBorder = isDark
        ? Colors.white.withValues(alpha: 0.1)
        : Colors.black.withValues(alpha: 0.06);

    final primaryText = isDark ? Colors.white : const Color(0xFF161C2C);
    final secondaryText = isDark ? Colors.grey.shade400 : const Color(0xFF5A657D);
    final accentColor = theme.colorScheme.primary;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(64),
        child: ClipRRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
            child: AppBar(
              leading: IconButton(
                icon: Icon(Icons.arrow_back_ios_new_rounded, color: primaryText, size: 20),
                onPressed: () {
                  if (context.canPop()) {
                    context.pop();
                  }
                },
              ),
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
                    child: const Icon(Icons.calendar_month_rounded, color: Colors.white, size: 18),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Book a Service',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                      color: primaryText,
                    ),
                  ),
                ],
              ),
              backgroundColor: appBarBg,
              elevation: 0,
              scrolledUnderElevation: 0,
              actions: const [
                ThemeToggleButton(),
                SizedBox(width: 8),
              ],
            ),
          ),
        ),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: bgColors,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Header Banner
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(22),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: isDark
                                ? [
                                    const Color(0xFF0072FF).withValues(alpha: 0.22),
                                    const Color(0xFF00C6FF).withValues(alpha: 0.08),
                                  ]
                                : [
                                    const Color(0xFF0072FF).withValues(alpha: 0.12),
                                    const Color(0xFF00C6FF).withValues(alpha: 0.05),
                                  ],
                          ),
                          border: Border.all(
                            color: accentColor.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: accentColor.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Icon(Icons.car_repair_rounded, color: accentColor, size: 30),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Schedule Your Visit',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      color: primaryText,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Choose your vehicle, service type, and preferred time slot.',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: secondaryText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ).animate().fade(duration: 350.ms).slideY(begin: 0.1),

                      const SizedBox(height: 20),

                      // Main Form Card
                      Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: cardBorder),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.05),
                              blurRadius: 24,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildSectionLabel('VEHICLE DETAILS', secondaryText),
                            const SizedBox(height: 10),
                            TextFormField(
                              controller: _vehicleController,
                              style: TextStyle(color: primaryText, fontWeight: FontWeight.w500),
                              decoration: _inputDecoration(
                                label: 'Vehicle Make & Model',
                                hint: 'e.g., Toyota Corolla 2020',
                                icon: Icons.directions_car_rounded,
                                isDark: isDark,
                                accentColor: accentColor,
                                primaryText: primaryText,
                                secondaryText: secondaryText,
                              ),
                              validator: (val) => val == null || val.trim().isEmpty ? 'Please enter your vehicle' : null,
                            ),

                            const SizedBox(height: 22),
                            _buildSectionLabel('SERVICE TYPE', secondaryText),
                            const SizedBox(height: 10),
                            DropdownButtonFormField<String>(
                              initialValue: _selectedService,
                              isExpanded: true,
                              borderRadius: BorderRadius.circular(16),
                              icon: Icon(Icons.keyboard_arrow_down_rounded, color: secondaryText),
                              dropdownColor: isDark ? const Color(0xFF1A2236) : Colors.white,
                              style: TextStyle(color: primaryText, fontSize: 15, fontWeight: FontWeight.w500),
                              decoration: _inputDecoration(
                                label: 'Select Service',
                                hint: 'Choose a service',
                                icon: Icons.build_rounded,
                                isDark: isDark,
                                accentColor: accentColor,
                                primaryText: primaryText,
                                secondaryText: secondaryText,
                              ),
                              items: _services.map((service) {
                                final name = service['name'] as String;
                                final icon = service['icon'] as IconData;
                                return DropdownMenuItem<String>(
                                  value: name,
                                  child: Row(
                                    children: [
                                      Icon(icon, size: 18, color: accentColor),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          name,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: primaryText,
                                            fontSize: 15,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                              onChanged: (val) {
                                setState(() {
                                  _selectedService = val;
                                });
                              },
                              validator: (val) => val == null || val.isEmpty ? 'Please select a service' : null,
                            ),

                            const SizedBox(height: 22),
                            _buildSectionLabel('APPOINTMENT DATE & TIME', secondaryText),
                            const SizedBox(height: 10),

                            Row(
                              children: [
                                Expanded(
                                  child: _PickerTile(
                                    icon: Icons.calendar_today_rounded,
                                    label: 'Date',
                                    value: _selectedDate == null
                                        ? 'Select Date'
                                        : DateFormat('MMM dd, yyyy').format(_selectedDate!),
                                    isSelected: _selectedDate != null,
                                    isDark: isDark,
                                    accentColor: accentColor,
                                    primaryText: primaryText,
                                    secondaryText: secondaryText,
                                    onTap: _pickDate,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _PickerTile(
                                    icon: Icons.access_time_rounded,
                                    label: 'Time',
                                    value: _selectedTime == null
                                        ? 'Select Time'
                                        : _selectedTime!.format(context),
                                    isSelected: _selectedTime != null,
                                    isDark: isDark,
                                    accentColor: accentColor,
                                    primaryText: primaryText,
                                    secondaryText: secondaryText,
                                    onTap: _pickTime,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 28),

                            // Confirm Booking Button
                            Container(
                              height: 54,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                gradient: _isLoading
                                    ? null
                                    : const LinearGradient(
                                        colors: [Color(0xFF0072FF), Color(0xFF00C6FF)],
                                      ),
                                color: _isLoading ? accentColor.withValues(alpha: 0.5) : null,
                                boxShadow: _isLoading
                                    ? []
                                    : [
                                        BoxShadow(
                                          color: const Color(0xFF0072FF).withValues(alpha: 0.35),
                                          blurRadius: 16,
                                          offset: const Offset(0, 6),
                                        ),
                                      ],
                              ),
                              child: ElevatedButton(
                                onPressed: _isLoading ? null : _submitBooking,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                child: _isLoading
                                    ? const SizedBox(
                                        height: 22,
                                        width: 22,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2.5,
                                        ),
                                      )
                                    : const Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(Icons.check_circle_outline_rounded, size: 20),
                                          SizedBox(width: 8),
                                          Text(
                                            'Confirm Booking',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: 0.5,
                                            ),
                                          ),
                                        ],
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ).animate().fade(delay: 120.ms, duration: 400.ms).slideY(begin: 0.08),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String text, Color color) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.2,
        color: color,
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    required String hint,
    required IconData icon,
    required bool isDark,
    required Color accentColor,
    required Color primaryText,
    required Color secondaryText,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: TextStyle(color: secondaryText, fontSize: 14),
      hintStyle: TextStyle(color: secondaryText.withValues(alpha: 0.6), fontSize: 14),
      prefixIcon: Icon(icon, color: accentColor, size: 22),
      filled: true,
      fillColor: isDark
          ? Colors.white.withValues(alpha: 0.04)
          : const Color(0xFFF4F7FC),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color: isDark
              ? Colors.white.withValues(alpha: 0.1)
              : Colors.black.withValues(alpha: 0.08),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: accentColor, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Colors.redAccent.withValues(alpha: 0.6)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
      ),
    );
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) setState(() => _selectedDate = date);
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? const TimeOfDay(hour: 9, minute: 0),
    );
    if (time != null) setState(() => _selectedTime = time);
  }

  Future<void> _submitBooking() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedDate == null || _selectedTime == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select both date and time')),
        );
        return;
      }

      setState(() => _isLoading = true);

      try {
        final customerId = FirebaseAuth.instance.currentUser?.uid;
        if (customerId == null) throw Exception('Not logged in');

        final scheduledTime = DateTime(
          _selectedDate!.year,
          _selectedDate!.month,
          _selectedDate!.day,
          _selectedTime!.hour,
          _selectedTime!.minute,
        );

        final job = JobModel(
          id: '',
          vehicleInfo: _vehicleController.text.trim(),
          title: _selectedService ?? 'Other',
          status: 'pending',
          scheduledTime: scheduledTime,
        );

        await ref.read(jobRepositoryProvider).createJob(job, customerId);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Booking created successfully!')),
          );
          context.pop();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e')),
          );
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _vehicleController.dispose();
    super.dispose();
  }
}

class _PickerTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isSelected;
  final bool isDark;
  final Color accentColor;
  final Color primaryText;
  final Color secondaryText;
  final VoidCallback onTap;

  const _PickerTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.isSelected,
    required this.isDark,
    required this.accentColor,
    required this.primaryText,
    required this.secondaryText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected
              ? accentColor.withValues(alpha: isDark ? 0.12 : 0.08)
              : (isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF4F7FC)),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? accentColor.withValues(alpha: 0.6)
                : (isDark ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.08)),
            width: isSelected ? 1.4 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: accentColor, size: 18),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 11,
                      color: secondaryText,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected ? primaryText : secondaryText,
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
}
