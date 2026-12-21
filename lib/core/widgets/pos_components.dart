import 'package:flutter/material.dart';
import '../theme/design_system.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class PosDialogClose extends StatelessWidget {
  const PosDialogClose({super.key, required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Cerrar',
    onPressed: onTap,
    icon: const Icon(LucideIcons.x, size: 18),
  );
}

class PosDialogCancel extends StatelessWidget {
  const PosDialogCancel({super.key, required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) =>
      OutlinedButton(onPressed: onTap, child: const Text('Cancelar'));
}

class PosDialogSave extends StatelessWidget {
  const PosDialogSave({super.key, required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) =>
      ElevatedButton(onPressed: onTap, child: const Text('Guardar'));
}

class PosDialogViewport extends StatelessWidget {
  const PosDialogViewport({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height - 48,
      ),
      child: SingleChildScrollView(child: child),
    ),
  );
}

class PosActions extends StatelessWidget {
  const PosActions({
    super.key,
    required this.onEdit,
    required this.onDelete,
    this.onToggle,
    this.isActive = true,
  });
  final VoidCallback onEdit, onDelete;
  final VoidCallback? onToggle;
  final bool isActive;
  @override
  Widget build(BuildContext context) => PopupMenuButton<String>(
    tooltip: 'Acciones',
    icon: const Icon(LucideIcons.ellipsis, size: 19),
    onSelected: (action) {
      switch (action) {
        case 'edit':
          onEdit();
        case 'toggle':
          onToggle?.call();
        case 'delete':
          onDelete();
      }
    },
    itemBuilder: (context) => [
      const PopupMenuItem(value: 'edit', child: Text('Editar')),
      if (onToggle != null)
        PopupMenuItem(
          value: 'toggle',
          child: Text(isActive ? 'Pausar' : 'Reactivar'),
        ),
      PopupMenuItem(
        value: 'delete',
        child: Text('Eliminar', style: TextStyle(color: context.colors.danger)),
      ),
    ],
  );
}

class PosSurface extends StatelessWidget {
  const PosSurface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });
  final Widget child;
  final EdgeInsetsGeometry padding;
  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: context.colors.surface,
      border: Border.all(color: context.colors.border),
      borderRadius: AppMetrics.cardRadius,
    ),
    child: child,
  );
}

class StatusChip extends StatelessWidget {
  const StatusChip(this.label, {super.key, required this.color});
  final String label;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: color.withValues(alpha: .10),
      borderRadius: BorderRadius.circular(6),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 5,
          height: 5,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    ),
  );
}

class SectionHeading extends StatelessWidget {
  const SectionHeading(this.title, {super.key, this.subtitle, this.action});
  final String title;
  final String? subtitle;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontFamily: 'Outfit',
                  fontSize: 26,
                  fontWeight: FontWeight.w600,
                  color: context.colors.textPrimary,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle!,
                  style: TextStyle(
                    fontSize: 13,
                    color: context.colors.textMuted,
                  ),
                ),
              ],
            ],
          ),
        ),
        ?action,
      ],
    ),
  );
}

class PosEmptyState extends StatelessWidget {
  const PosEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
  });
  final IconData icon;
  final String title, message;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: context.colors.surface,
                borderRadius: AppMetrics.cardRadius,
                border: Border.all(color: context.colors.border),
              ),
              child: Icon(icon, size: 28, color: context.colors.accent),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Outfit',
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: context.colors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: context.colors.textMuted,
                fontSize: 13,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
