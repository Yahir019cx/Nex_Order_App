import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nex_order_app/core/models/table_model.dart';
import 'package:nex_order_app/core/theme/design_system.dart';
import 'package:nex_order_app/core/widgets/pos_components.dart';

Color tableStateColor(BuildContext context, TableStatus status) =>
    switch (status) {
      TableStatus.available => context.colors.success,
      TableStatus.occupied => context.colors.info,
      TableStatus.billRequested => context.colors.warning,
    };

class TableCard extends StatelessWidget {
  const TableCard({
    super.key,
    required this.table,
    this.onTap,
    this.isSelected = false,
  });
  final TableModel table;
  final VoidCallback? onTap;
  final bool isSelected;
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final status = tableStateColor(context, table.status);
    return Material(
      color: isSelected ? c.selected : c.surface,
      borderRadius: AppMetrics.cardRadius,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppMetrics.cardRadius,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: AppMetrics.cardRadius,
            border: Border.all(color: isSelected ? c.accent : c.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      table.name,
                      style: TextStyle(
                        fontFamily: 'Outfit',
                        fontSize: 19,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                  Icon(LucideIcons.chevronRight, size: 16, color: c.textHint),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: status.withValues(alpha: .09),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(LucideIcons.armchair, size: 20, color: status),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '${table.capacity} personas',
                    style: TextStyle(fontSize: 12, color: c.textMuted),
                  ),
                ],
              ),
              const Spacer(),
              StatusChip(table.status.label, color: status),
            ],
          ),
        ),
      ),
    );
  }
}
