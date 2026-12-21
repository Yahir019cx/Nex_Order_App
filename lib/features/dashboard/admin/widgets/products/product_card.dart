import 'package:nex_order_app/core/widgets/pos_components.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nex_order_app/core/models/product_model.dart';
import 'package:nex_order_app/core/theme/design_system.dart';
import 'package:nex_order_app/core/theme/app_text_styles.dart';

class ProductCard extends StatelessWidget {
  final ProductModel product;
  final VoidCallback onEdit;
  final VoidCallback onTogglePause;
  final VoidCallback onDelete;

  const ProductCard({
    super.key,
    required this.product,
    required this.onEdit,
    required this.onTogglePause,
    required this.onDelete,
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
                      product.category,
                      style: TextStyle(fontSize: 10, color: c.textMuted),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      product.name,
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
                onToggle: () => _confirmPause(context),
                isActive: product.isActive,
              ),
            ],
          ),
          if (product.description.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              product.description,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11, color: c.textMuted),
            ),
          ],
          const Spacer(),
          Row(
            children: [
              Text(
                '\$${product.price.toStringAsFixed(2)}',
                style: TextStyle(
                  fontFamily: 'Outfit',
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: c.textPrimary,
                ),
              ),
              const Spacer(),
              StatusChip(
                product.isActive ? 'Activo' : 'Pausado',
                color: product.isActive ? c.success : c.textMuted,
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _confirmPause(BuildContext context) {
    final action = product.isActive ? 'pausar' : 'reactivar';
    _showConfirm(
      context: context,
      icon: product.isActive ? LucideIcons.pauseCircle : LucideIcons.playCircle,
      iconColor: context.colors.warning,
      title: product.isActive ? 'Pausar producto' : 'Reactivar producto',
      message:
          '¿Deseas $action "${product.name}"? ${product.isActive ? 'No aparecerá disponible para agregar a órdenes.' : 'Volverá a estar disponible.'}',
      confirmLabel: product.isActive ? 'Pausar' : 'Reactivar',
      confirmColor: context.colors.warning,
      onConfirm: onTogglePause,
    );
  }

  void _confirmDelete(BuildContext context) {
    _showConfirm(
      context: context,
      icon: LucideIcons.trash2,
      iconColor: context.colors.danger,
      title: 'Eliminar producto',
      message:
          '¿Estás seguro de eliminar "${product.name}"? Esta acción no se puede deshacer.',
      confirmLabel: 'Eliminar',
      confirmColor: context.colors.danger,
      onConfirm: onDelete,
    );
  }
}

// ── Confirm dialog ────────────────────────────────────────────────────────────

void _showConfirm({
  required BuildContext context,
  required IconData icon,
  required Color iconColor,
  required String title,
  required String message,
  required String confirmLabel,
  required Color confirmColor,
  required VoidCallback onConfirm,
}) {
  showDialog<void>(
    context: context,
    barrierColor: context.colors.scrim,
    builder: (_) => Dialog(
      backgroundColor: context.colors.surface,
      shape: const RoundedRectangleBorder(borderRadius: AppMetrics.cardRadius),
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
                  color: iconColor.withValues(alpha: 0.10),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 28, color: iconColor),
              ),
              const SizedBox(height: 20),
              Text(
                title,
                style: AppTextStyles.outfitHeading(
                  size: 20,
                  weight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                message,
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
                        onConfirm();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: confirmColor,
                        foregroundColor: context.colors.onAccent,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 18),
                      ),
                      child: Text(
                        confirmLabel,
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
