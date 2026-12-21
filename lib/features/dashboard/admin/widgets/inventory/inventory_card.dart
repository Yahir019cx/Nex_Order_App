import 'package:nex_order_app/core/widgets/pos_components.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nex_order_app/core/models/inventory_model.dart';
import 'package:nex_order_app/core/theme/design_system.dart';
import 'package:nex_order_app/core/theme/app_text_styles.dart';

class InventoryCard extends StatelessWidget {
  final InventoryItem item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  const InventoryCard({
    super.key,
    required this.item,
    required this.onEdit,
    required this.onDelete,
    required this.onIncrement,
    required this.onDecrement,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return PosSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.category,
                      style: TextStyle(fontSize: 10, color: c.textMuted),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      item.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              PosActions(
                onEdit: onEdit,
                onDelete: () => _confirmDelete(context),
              ),
            ],
          ),
          const Spacer(),
          Row(
            children: [
              StatusChip(
                item.isLowStock ? 'Stock bajo' : 'Disponible',
                color: item.isLowStock ? c.warning : c.success,
              ),
              const Spacer(),
              Text(
                'Mín. ${item.lowStockThreshold}',
                style: TextStyle(fontSize: 10, color: c.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(color: c.border),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '${item.quantity}',
                        style: TextStyle(
                          fontFamily: 'Outfit',
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                          color: c.textPrimary,
                        ),
                      ),
                      TextSpan(
                        text: '  ${item.unit}',
                        style: TextStyle(fontSize: 11, color: c.textMuted),
                      ),
                    ],
                  ),
                ),
              ),
              IconButton.outlined(
                tooltip: 'Disminuir cantidad',
                onPressed: item.quantity > 0 ? onDecrement : null,
                icon: const Icon(LucideIcons.minus, size: 16),
              ),
              const SizedBox(width: 8),
              IconButton.outlined(
                tooltip: 'Aumentar cantidad',
                onPressed: onIncrement,
                icon: const Icon(LucideIcons.plus, size: 16),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog<void>(
      context: context,
      barrierColor: context.colors.scrim,
      builder: (_) => Dialog(
        backgroundColor: context.colors.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: AppMetrics.cardRadius,
        ),
        child: SizedBox(
          width: 520,
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: context.colors.danger.withValues(alpha: 0.10),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    LucideIcons.trash2,
                    size: 28,
                    color: context.colors.danger,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Eliminar artículo',
                  style: AppTextStyles.outfitHeading(
                    size: 20,
                    weight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  '¿Estás seguro de eliminar "${item.name}"? Esta acción no se puede deshacer.',
                  style: AppTextStyles.manropeBody(
                    size: 14,
                    color: context.colors.textMuted,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 28),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: TextButton.styleFrom(
                          backgroundColor: context.colors.inputFill,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 18),
                        ),
                        child: Text(
                          'Cancelar',
                          style: AppTextStyles.manropeButton(
                            size: 16,
                            color: context.colors.textMuted,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                          onDelete();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: context.colors.danger,
                          foregroundColor: context.colors.onAccent,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 18),
                        ),
                        child: Text(
                          'Eliminar',
                          style: AppTextStyles.manropeButton(size: 16),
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
    );
  }
}

// ── Subwidgets ────────────────────────────────────────────────────────────────
