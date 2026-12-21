import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nex_order_app/core/theme/design_system.dart';
import 'package:nex_order_app/core/widgets/pos_components.dart';

class CashierSummaryCard extends StatelessWidget {
  const CashierSummaryCard({
    super.key,
    required this.totalVentas,
    required this.accountCount,
    required this.totalCash,
    required this.totalCard,
    required this.showDesglose,
    required this.onToggleDesglose,
  });
  final double totalVentas, totalCash, totalCard;
  final int accountCount;
  final bool showDesglose;
  final VoidCallback onToggleDesglose;
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return PosSurface(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ventas de la fecha seleccionada',
                      style: TextStyle(fontSize: 12, color: c.textMuted),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '\$${totalVentas.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontFamily: 'Outfit',
                        fontSize: 32,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$accountCount cuenta${accountCount == 1 ? '' : 's'} cerrada${accountCount == 1 ? '' : 's'}',
                      style: TextStyle(fontSize: 11, color: c.textMuted),
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: onToggleDesglose,
                icon: Icon(
                  showDesglose
                      ? LucideIcons.chevronUp
                      : LucideIcons.chevronDown,
                  size: 15,
                ),
                label: Text(
                  showDesglose ? 'Ocultar desglose' : 'Ver desglose',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
          if (showDesglose && accountCount > 0) ...[
            const SizedBox(height: 18),
            Divider(color: c.border),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _Stat('Efectivo', totalCash, LucideIcons.banknote),
                ),
                Expanded(
                  child: _Stat('Tarjeta', totalCard, LucideIcons.creditCard),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.amount, this.icon);
  final String label;
  final double amount;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 19, color: context.colors.textMuted),
      const SizedBox(width: 10),
      Flexible(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(fontSize: 10, color: context.colors.textMuted),
            ),
            const SizedBox(height: 3),
            Text(
              '\$${amount.toStringAsFixed(2)}',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: context.colors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
