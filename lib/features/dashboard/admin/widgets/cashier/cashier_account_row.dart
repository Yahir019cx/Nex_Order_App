import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nex_order_app/core/models/cashier_model.dart';
import 'package:nex_order_app/core/theme/design_system.dart';
import 'package:nex_order_app/core/widgets/pos_components.dart';
import 'cashier_date_utils.dart';

class CashierAccountRow extends StatelessWidget {
  const CashierAccountRow({super.key, required this.account});
  final ClosedAccount account;
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return PosSurface(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: LayoutBuilder(
        builder: (context, size) => Row(
          children: [
            Icon(LucideIcons.receipt, size: 19, color: c.textMuted),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    account.tableName,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: c.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${fmtDate(account.closedAt)} · ${fmtTime(account.closedAt)}',
                    style: TextStyle(fontSize: 11, color: c.textMuted),
                  ),
                ],
              ),
            ),
            if (size.maxWidth > 580) ...[
              StatusChip('Cerrada', color: c.success),
              const SizedBox(width: 32),
            ],
            Text(
              '\$${account.total.toStringAsFixed(2)}',
              style: TextStyle(
                fontFamily: 'Outfit',
                fontSize: 21,
                fontWeight: FontWeight.w600,
                color: c.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
