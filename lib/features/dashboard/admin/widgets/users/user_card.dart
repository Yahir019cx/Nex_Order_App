import 'package:nex_order_app/core/widgets/pos_components.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nex_order_app/core/models/user_model.dart';
import 'package:nex_order_app/core/theme/design_system.dart';
import 'package:nex_order_app/core/theme/app_text_styles.dart';

class UserCard extends StatelessWidget {
  final UserModel user;
  final VoidCallback onEdit;
  final VoidCallback onTogglePause;
  final VoidCallback onDelete;

  const UserCard({
    super.key,
    required this.user,
    required this.onEdit,
    required this.onTogglePause,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return PosSurface(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 19,
            backgroundColor: c.inputFill,
            child: Icon(LucideIcons.userRound, size: 18, color: c.textMuted),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  user.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: c.textPrimary,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  user.role.label,
                  style: TextStyle(fontSize: 11, color: c.textMuted),
                ),
              ],
            ),
          ),
          StatusChip(
            user.isActive ? 'Activo' : 'Pausado',
            color: user.isActive ? c.success : c.textMuted,
          ),
          const SizedBox(width: 8),
          PosActions(
            onEdit: onEdit,
            onDelete: () => _confirmDelete(context),
            onToggle: () => _confirmPause(context),
            isActive: user.isActive,
          ),
        ],
      ),
    );
  }

  void _confirmPause(BuildContext context) {
    final action = user.isActive ? 'pausar' : 'reactivar';
    final color = user.isActive
        ? context.colors.warning
        : context.colors.success;
    _showConfirm(
      context: context,
      icon: user.isActive ? LucideIcons.pauseCircle : LucideIcons.playCircle,
      iconColor: color,
      title: user.isActive ? 'Pausar usuario' : 'Reactivar usuario',
      message:
          '¿Deseas $action a "${user.name}"? ${user.isActive ? 'No podrá iniciar sesión.' : 'Volverá a tener acceso.'}',
      confirmLabel: user.isActive ? 'Pausar' : 'Reactivar',
      confirmColor: color,
      onConfirm: onTogglePause,
    );
  }

  void _confirmDelete(BuildContext context) {
    _showConfirm(
      context: context,
      icon: LucideIcons.trash2,
      iconColor: context.colors.danger,
      title: 'Eliminar usuario',
      message:
          '¿Estás seguro de eliminar a "${user.name}"? Esta acción no se puede deshacer.',
      confirmLabel: 'Eliminar',
      confirmColor: context.colors.danger,
      onConfirm: onDelete,
    );
  }
}

// ── Status badge ──────────────────────────────────────────────────────────────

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
