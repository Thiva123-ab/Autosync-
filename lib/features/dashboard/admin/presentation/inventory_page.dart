import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/models/inventory_item_model.dart';
import '../../shared/inventory_repository.dart';
import 'theme/admin_design_tokens.dart';
import 'widgets/empty_bookings_state.dart';
import 'widgets/section_header.dart';
import 'widgets/skeleton_loaders.dart';

final inventoryListProvider = StreamProvider.autoDispose<List<InventoryItemModel>>((ref) {
  return ref.watch(inventoryRepositoryProvider).getInventoryStream();
});

enum _StockTier { low, medium, high }

class InventoryPage extends ConsumerStatefulWidget {
  const InventoryPage({super.key});

  @override
  ConsumerState<InventoryPage> createState() => _InventoryPageState();
}

class _InventoryPageState extends ConsumerState<InventoryPage> {
  String _filter = 'All';

  _StockTier _tierForQuantity(int quantity) {
    if (quantity < 20) return _StockTier.low;
    if (quantity < 40) return _StockTier.medium;
    return _StockTier.high;
  }

  Color _colorForTier(_StockTier tier) {
    switch (tier) {
      case _StockTier.low:
        return AdminDesignTokens.statusCancelled; // Red (< 20)
      case _StockTier.medium:
        return AdminDesignTokens.statusInProgress; // Amber (20 - 39)
      case _StockTier.high:
        return AdminDesignTokens.statusCompleted; // Emerald (40+)
    }
  }

  String _labelForTier(_StockTier tier) {
    switch (tier) {
      case _StockTier.low:
        return 'LOW STOCK';
      case _StockTier.medium:
        return 'MEDIUM';
      case _StockTier.high:
        return 'HIGH';
    }
  }

  IconData _iconForTier(_StockTier tier) {
    switch (tier) {
      case _StockTier.low:
        return Icons.warning_amber_rounded;
      case _StockTier.medium:
        return Icons.inventory_2_outlined;
      case _StockTier.high:
        return Icons.check_circle_outline_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final inventoryAsync = ref.watch(inventoryListProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 108),
        child: FloatingActionButton.extended(
          onPressed: () => _showAddItemDialog(context, isDark),
          backgroundColor: AdminDesignTokens.primaryAccent,
          foregroundColor: const Color(0xFF0B1120),
          icon: const Icon(Icons.add_box_rounded),
          label: const Text('Add Part', style: TextStyle(fontWeight: FontWeight.w700)),
        ),
      ),
      body: inventoryAsync.when(
        data: (items) {
          final lowCount = items.where((i) => _tierForQuantity(i.quantity) == _StockTier.low).length;
          final mediumCount = items.where((i) => _tierForQuantity(i.quantity) == _StockTier.medium).length;
          final highCount = items.where((i) => _tierForQuantity(i.quantity) == _StockTier.high).length;

          final filtered = items.where((item) {
            final tier = _tierForQuantity(item.quantity);
            if (_filter == 'Low') return tier == _StockTier.low;
            if (_filter == 'Medium') return tier == _StockTier.medium;
            if (_filter == 'High') return tier == _StockTier.high;
            return true;
          }).toList();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AdminDesignTokens.spaceMd),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AdminDesignTokens.spaceLg),
                child: Row(
                  children: [
                    const Expanded(
                      child: SectionHeader(
                        title: 'Parts Inventory',
                        icon: Icons.inventory_2_rounded,
                      ),
                    ),
                    if (lowCount > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: AdminDesignTokens.statusCancelled.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(AdminDesignTokens.radiusPill),
                          border: Border.all(
                            color: AdminDesignTokens.statusCancelled.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Text(
                          '$lowCount LOW (<20)',
                          style: AdminDesignTokens.statusChipText(AdminDesignTokens.statusCancelled),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AdminDesignTokens.spaceMd),
              _buildFilterBar(
                isDark: isDark,
                allCount: items.length,
                lowCount: lowCount,
                mediumCount: mediumCount,
                highCount: highCount,
              ),
              const SizedBox(height: AdminDesignTokens.spaceMd),
              Expanded(
                child: RefreshIndicator(
                  color: AdminDesignTokens.primaryAccent,
                  backgroundColor: isDark ? AdminDesignTokens.darkCardColor : Colors.white,
                  onRefresh: () async {
                    ref.invalidate(inventoryListProvider);
                    await Future<void>.delayed(const Duration(milliseconds: 400));
                  },
                  child: filtered.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(
                            AdminDesignTokens.spaceLg,
                            AdminDesignTokens.spaceXl,
                            AdminDesignTokens.spaceLg,
                            140,
                          ),
                          children: [
                            EmptySectionState(
                              icon: Icons.inventory_2_outlined,
                              title: _filter == 'All'
                                  ? 'Inventory is empty'
                                  : 'No $_filter stock parts',
                              subtitle: _filter == 'All'
                                  ? 'Tap "Add Part" below to track spare parts & stock.'
                                  : 'No parts currently match the $_filter stock filter.',
                            ),
                          ],
                        )
                      : ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(
                            AdminDesignTokens.spaceLg,
                            4,
                            AdminDesignTokens.spaceLg,
                            160,
                          ),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) => _buildInventoryCard(
                            context,
                            filtered[index],
                            index,
                            isDark,
                          ),
                        ),
                ),
              ),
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
      ),
    );
  }

  Widget _buildFilterBar({
    required bool isDark,
    required int allCount,
    required int lowCount,
    required int mediumCount,
    required int highCount,
  }) {
    final filters = [
      (key: 'All', label: 'All ($allCount)', color: AdminDesignTokens.primaryAccent),
      (key: 'Low', label: 'Low ($lowCount)', color: AdminDesignTokens.statusCancelled),
      (key: 'Medium', label: 'Med ($mediumCount)', color: AdminDesignTokens.statusInProgress),
      (key: 'High', label: 'High ($highCount)', color: AdminDesignTokens.statusCompleted),
    ];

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
                      fontSize: 12,
                      color: isSelected
                          ? (f.key == 'All' && isDark ? const Color(0xFF0B1120) : Colors.white)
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

  Widget _buildInventoryCard(
    BuildContext context,
    InventoryItemModel item,
    int index,
    bool isDark,
  ) {
    final tier = _tierForQuantity(item.quantity);
    final statusColor = _colorForTier(tier);
    final statusLabel = _labelForTier(tier);
    final isLow = tier == _StockTier.low;

    final badge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AdminDesignTokens.radiusPill),
        border: Border.all(color: statusColor.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            statusLabel,
            style: AdminDesignTokens.statusChipText(statusColor),
          ),
        ],
      ),
    );

    return Container(
      margin: const EdgeInsets.only(bottom: AdminDesignTokens.spaceMd),
      decoration: BoxDecoration(
        color: isDark ? AdminDesignTokens.darkCardColor : AdminDesignTokens.lightCardColor,
        borderRadius: BorderRadius.circular(AdminDesignTokens.radiusCard),
        border: Border.all(
          color: isLow
              ? AdminDesignTokens.statusCancelled.withValues(alpha: 0.45)
              : AdminDesignTokens.cardBorderColor(isDark),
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
              Container(width: 4, color: statusColor),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(AdminDesignTokens.spaceLg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(AdminDesignTokens.radiusIconTile),
                              border: Border.all(color: statusColor.withValues(alpha: 0.3)),
                            ),
                            child: Icon(
                              _iconForTier(tier),
                              color: statusColor,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AdminDesignTokens.cardTitle(isDark),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Supplier: ${item.supplierInfo.isEmpty ? 'N/A' : item.supplierInfo}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AdminDesignTokens.cardSubtitle(isDark),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          isLow
                              ? badge
                                  .animate(onPlay: (controller) => controller.repeat(reverse: true))
                                  .fade(begin: 0.7, end: 1.0, duration: 900.ms)
                              : badge,
                        ],
                      ),
                      const SizedBox(height: 14),
                      Divider(height: 1, color: AdminDesignTokens.cardBorderColor(isDark)),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'IN STOCK (LOW < 20)',
                                style: AdminDesignTokens.cardDate(isDark).copyWith(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.6,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${item.quantity}',
                                style: AdminDesignTokens.statNumber(isDark).copyWith(
                                  color: statusColor,
                                  fontSize: 26,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              _buildQtyButton(
                                icon: Icons.remove_rounded,
                                color: AdminDesignTokens.statusInProgress,
                                onPressed: () {
                                  if (item.quantity > 0) {
                                    ref
                                        .read(inventoryRepositoryProvider)
                                        .updateQuantity(item.id, item.quantity - 1);
                                  }
                                },
                              ),
                              const SizedBox(width: 10),
                              _buildQtyButton(
                                icon: Icons.add_rounded,
                                color: AdminDesignTokens.primaryAccent,
                                onPressed: () {
                                  ref
                                      .read(inventoryRepositoryProvider)
                                      .updateQuantity(item.id, item.quantity + 1);
                                },
                              ),
                            ],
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

  Widget _buildQtyButton({
    required IconData icon,
    required Color color,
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
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.14),
            border: Border.all(color: color.withValues(alpha: 0.35)),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 22),
        ),
      ),
    );
  }

  void _showAddItemDialog(BuildContext context, bool isDark) {
    final nameCtrl = TextEditingController();
    final qtyCtrl = TextEditingController(text: '0');
    final thresholdCtrl = TextEditingController(text: '20');
    final supplierCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? AdminDesignTokens.darkCardColor : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Add Inventory Item', style: AdminDesignTokens.sectionTitle(isDark)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildTextField(nameCtrl, 'Part Name (e.g. Brake Pads)', isDark: isDark),
              const SizedBox(height: 12),
              _buildTextField(qtyCtrl, 'Initial Quantity', isNumber: true, isDark: isDark),
              const SizedBox(height: 12),
              _buildTextField(thresholdCtrl, 'Low Stock Alert Threshold', isNumber: true, isDark: isDark),
              const SizedBox(height: 12),
              _buildTextField(supplierCtrl, 'Supplier Info', isDark: isDark),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('CANCEL', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              final item = InventoryItemModel(
                id: '',
                name: nameCtrl.text.trim(),
                quantity: int.tryParse(qtyCtrl.text) ?? 0,
                minThreshold: int.tryParse(thresholdCtrl.text) ?? 20,
                supplierInfo: supplierCtrl.text.trim(),
              );
              if (item.name.isNotEmpty) {
                ref.read(inventoryRepositoryProvider).addInventoryItem(item);
                Navigator.pop(ctx);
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
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label, {
    bool isNumber = false,
    required bool isDark,
  }) {
    return TextField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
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
}
