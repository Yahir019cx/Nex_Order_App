import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nex_order_app/core/theme/design_system.dart';

class AppSidebar extends StatelessWidget {
  const AppSidebar({
    super.key,
    required this.isExpanded,
    required this.onToggle,
    required this.activeId,
    required this.onNavigate,
  });
  final bool isExpanded;
  final VoidCallback onToggle;
  final String activeId;
  final ValueChanged<String> onNavigate;
  static const expandedWidth = 228.0;
  static const collapsedWidth = 72.0;
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AnimatedContainer(
      width: isExpanded ? expandedWidth : collapsedWidth,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : AppMetrics.motion,
      decoration: BoxDecoration(
        color: c.sidebar,
        border: Border(right: BorderSide(color: c.border)),
      ),
      child: LayoutBuilder(
        builder: (context, size) {
          final wide = size.maxWidth > 180;
          return Column(
            children: [
              SizedBox(
                height: 76,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Row(
                    children: [
                      Image.asset(
                        'assets/brand/isotipo.png',
                        width: 34,
                        height: 34,
                      ),
                      if (wide) ...[
                        const SizedBox(width: 12),
                        Expanded(
                          child: Theme.of(context).brightness == Brightness.dark
                              ? Image.asset('assets/brand/wordmark.png')
                              : ColorFiltered(
                                  colorFilter: ColorFilter.mode(
                                    c.textPrimary,
                                    BlendMode.srcIn,
                                  ),
                                  child: Image.asset(
                                    'assets/brand/wordmark.png',
                                  ),
                                ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Divider(color: c.border),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 16,
                  ),
                  children: [
                    if (wide) const _Group('OPERACIÓN'),
                    _entry(context, 'home', 'Inicio', LucideIcons.house, wide),
                    _entry(
                      context,
                      'tables',
                      'Mesas',
                      LucideIcons.armchair,
                      wide,
                    ),
                    _entry(
                      context,
                      'cashier',
                      'Caja',
                      LucideIcons.wallet,
                      wide,
                    ),
                    _entry(context, 'cut', 'Corte', LucideIcons.receipt, wide),
                    const SizedBox(height: 18),
                    if (wide) const _Group('ADMINISTRACIÓN'),
                    _entry(
                      context,
                      'products',
                      'Productos',
                      LucideIcons.package,
                      wide,
                    ),
                    _entry(
                      context,
                      'inventory',
                      'Inventario',
                      LucideIcons.warehouse,
                      wide,
                    ),
                    _entry(
                      context,
                      'users',
                      'Usuarios',
                      LucideIcons.users,
                      wide,
                    ),
                    _entry(
                      context,
                      'settings',
                      'Configuración',
                      LucideIcons.settings,
                      wide,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Container(
                  padding: EdgeInsets.all(wide ? 12 : 8),
                  decoration: BoxDecoration(
                    color: c.inputFill,
                    borderRadius: AppMetrics.cardRadius,
                    border: Border.all(color: c.border),
                  ),
                  child: Tooltip(
                    message: 'La Santa Bar · Av. Alejandro de la cruz Saucedo',
                    child: Row(
                      children: [
                        Icon(LucideIcons.store, size: 20, color: c.textMuted),
                        if (wide) ...[
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'La Santa Bar',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: c.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'Av. Alejandro de la cruz Saucedo',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: c.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 52,
                child: Tooltip(
                  message: isExpanded ? 'Contraer menú' : 'Expandir menú',
                  child: TextButton(
                    onPressed: onToggle,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          isExpanded
                              ? LucideIcons.panelLeftClose
                              : LucideIcons.panelLeftOpen,
                          size: 18,
                        ),
                        if (wide) ...[
                          const SizedBox(width: 10),
                          Text(
                            'Contraer menú',
                            style: TextStyle(fontSize: 11, color: c.textMuted),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _entry(
    BuildContext context,
    String id,
    String label,
    IconData icon,
    bool wide,
  ) {
    final c = context.colors;
    final active = activeId == id;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Tooltip(
        message: wide ? '' : label,
        child: Material(
          color: active ? c.selected : Colors.transparent,
          borderRadius: AppMetrics.cardRadius,
          child: InkWell(
            key: ValueKey('nav-$id'),
            onTap: () => onNavigate(id),
            borderRadius: AppMetrics.cardRadius,
            child: SizedBox(
              height: 44,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (active)
                    Positioned(
                      left: 0,
                      top: 12,
                      bottom: 12,
                      child: Container(
                        width: 3,
                        decoration: BoxDecoration(
                          color: c.accent,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: wide ? 16 : 0),
                    child: Row(
                      mainAxisAlignment: wide
                          ? MainAxisAlignment.start
                          : MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: Icon(
                            icon,
                            size: 19,
                            color: active ? c.accent : c.textMuted,
                          ),
                        ),
                        if (wide) ...[
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: active
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                color: active ? c.textPrimary : c.textMuted,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group(this.label);
  final String label;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 0, 0, 12),
    child: Text(
      label,
      style: TextStyle(
        fontSize: 9,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.5,
        color: context.colors.textHint,
      ),
    ),
  );
}
