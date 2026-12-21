import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nex_order_app/core/theme/design_system.dart';
import 'package:nex_order_app/core/theme/theme_scope.dart';

class _NotifItem {
  _NotifItem(this.title, this.message, this.time);
  final String title, message, time;
  bool isRead = false;
}

class AppTopBar extends StatefulWidget {
  const AppTopBar({
    super.key,
    this.moduleName = '',
    this.userName = '',
    this.onLogout,
  });
  final String moduleName, userName;
  final VoidCallback? onLogout;
  static const height = 64.0;
  @override
  State<AppTopBar> createState() => _AppTopBarState();
}

class _AppTopBarState extends State<AppTopBar> {
  final _notifications = [
    _NotifItem('Nueva orden', 'Mesa 5 ha solicitado la cuenta', 'Hace 5 min'),
    _NotifItem(
      'Inventario bajo',
      'Cerveza Corona tiene stock bajo',
      'Hace 15 min',
    ),
    _NotifItem(
      'Orden completada',
      'Mesa 3 ha cerrado su cuenta',
      'Hace 30 min',
    ),
  ];
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final unread = _notifications.where((n) => !n.isRead).length;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      height: AppTopBar.height,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(bottom: BorderSide(color: c.border)),
      ),
      child: LayoutBuilder(
        builder: (context, size) => Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  if (size.maxWidth > 760) ...[
                    Icon(LucideIcons.store, size: 16, color: c.textMuted),
                    const SizedBox(width: 9),
                    Text(
                      'La Santa Bar',
                      style: TextStyle(fontSize: 12, color: c.textMuted),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Icon(
                        LucideIcons.chevronRight,
                        size: 13,
                        color: c.textHint,
                      ),
                    ),
                  ],
                  Flexible(
                    child: Text(
                      widget.moduleName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: dark ? 'Cambiar a modo claro' : 'Cambiar a modo oscuro',
              onPressed: ThemeScope.maybeOf(context)?.onToggle,
              icon: Icon(dark ? LucideIcons.sun : LucideIcons.moon, size: 19),
            ),
            PopupMenuButton<int>(
              tooltip: 'Notificaciones',
              position: PopupMenuPosition.under,
              onOpened: () => setState(() {
                for (final n in _notifications) {
                  n.isRead = true;
                }
              }),
              icon: Badge(
                isLabelVisible: unread > 0,
                smallSize: 6,
                backgroundColor: c.accent,
                child: Icon(LucideIcons.bell, size: 19, color: c.textMuted),
              ),
              itemBuilder: (context) => [
                const PopupMenuItem<int>(
                  enabled: false,
                  child: Text('Notificaciones'),
                ),
                ..._notifications.map(
                  (n) => PopupMenuItem<int>(
                    enabled: false,
                    child: SizedBox(
                      width: 280,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              n.title,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: c.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              n.message,
                              style: TextStyle(
                                fontSize: 12,
                                color: c.textMuted,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              n.time,
                              style: TextStyle(fontSize: 10, color: c.textHint),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: SizedBox(
                height: 24,
                child: VerticalDivider(color: c.border),
              ),
            ),
            PopupMenuButton<String>(
              tooltip: 'Menú de usuario',
              position: PopupMenuPosition.under,
              onSelected: (value) {
                if (value == 'logout') widget.onLogout?.call();
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'logout',
                  child: Row(
                    children: [
                      Icon(LucideIcons.logOut, size: 16, color: c.textMuted),
                      const SizedBox(width: 10),
                      const Text('Cerrar sesión'),
                    ],
                  ),
                ),
              ],
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 17,
                      backgroundColor: c.selected,
                      child: Icon(
                        LucideIcons.userRound,
                        size: 17,
                        color: c.accent,
                      ),
                    ),
                    if (size.maxWidth > 540) ...[
                      const SizedBox(width: 10),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 170),
                        child: Text(
                          widget.userName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12, color: c.textPrimary),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Icon(
                        LucideIcons.chevronDown,
                        size: 13,
                        color: c.textMuted,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
