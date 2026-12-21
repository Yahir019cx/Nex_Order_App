import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nex_order_app/core/theme/design_system.dart';

class ProductsTopBar extends StatelessWidget {
  const ProductsTopBar({
    super.key,
    required this.sections,
    required this.activeSection,
    required this.search,
    required this.onSectionChanged,
    required this.onSearchChanged,
    required this.onAddSection,
    required this.onAction,
    this.actionLabel = 'Agregar producto',
  });
  final List<String> sections;
  final String activeSection, search, actionLabel;
  final ValueChanged<String> onSectionChanged, onSearchChanged;
  final VoidCallback onAddSection, onAction;
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, size) => Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: onSearchChanged,
                    decoration: InputDecoration(
                      hintText: actionLabel == 'Agregar producto'
                          ? 'Buscar producto…'
                          : 'Buscar artículo…',
                      prefixIcon: const Icon(LucideIcons.search, size: 17),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: onAction,
                  icon: const Icon(LucideIcons.plus, size: 17),
                  label: Text(size.maxWidth < 560 ? 'Agregar' : actionLabel),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final s in ['Todos', ...sections])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(s),
                      selected: s == activeSection,
                      showCheckmark: false,
                      onSelected: (_) => onSectionChanged(s),
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: s == activeSection
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: s == activeSection ? c.accent : c.textMuted,
                      ),
                    ),
                  ),
                IconButton.outlined(
                  tooltip: 'Nueva categoría',
                  onPressed: onAddSection,
                  icon: const Icon(LucideIcons.plus, size: 16),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
