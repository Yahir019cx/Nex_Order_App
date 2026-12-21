import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nex_order_app/core/widgets/pos_components.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) => const PosEmptyState(
    icon: LucideIcons.layoutDashboard,
    title: 'En desarrollo',
    message: 'Esta sección estará disponible pronto.',
  );
}
