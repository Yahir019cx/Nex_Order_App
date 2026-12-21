import 'package:flutter/material.dart';
import 'package:nex_order_app/core/models/table_model.dart';
import 'table_card.dart';
import 'add_table_card.dart';

class TablesGrid extends StatelessWidget {
  const TablesGrid({
    super.key,
    required this.tables,
    this.selectedId,
    this.onTableTap,
    this.onAddTable,
  });
  final List<TableModel> tables;
  final int? selectedId;
  final void Function(TableModel)? onTableTap;
  final VoidCallback? onAddTable;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, size) => GridView.builder(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: ((size.maxWidth - 48) / 240).floor().clamp(1, 6),
        mainAxisExtent: 170,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
      ),
      itemCount: tables.length + 1,
      itemBuilder: (context, i) {
        if (i == tables.length) return AddTableCard(onTap: onAddTable);
        final table = tables[i];
        return TableCard(
          table: table,
          isSelected: table.id == selectedId,
          onTap: () => onTableTap?.call(table),
        );
      },
    ),
  );
}
