import 'package:material_ui/material_ui.dart';

import '../../core/theme/field_palette.dart';

/// One destination of the [FieldTabBar].
class FieldTab {
  const FieldTab({
    required this.key,
    required this.icon,
    required this.label,
    this.badge,
  });

  final Key key;
  final IconData icon;
  final String label;

  /// A count on the icon; hidden when null or 0.
  final int? badge;
}

/// The prototype's floating dark tab bar (`.mtabs`): rounded, above the
/// screen edge, the selected tab filled with the brand colour.
class FieldTabBar extends StatelessWidget {
  const FieldTabBar({
    super.key,
    required this.tabs,
    required this.selected,
    required this.onSelected,
  });

  final List<FieldTab> tabs;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: p.hero1,
            borderRadius: BorderRadius.circular(28),
            boxShadow: const [
              BoxShadow(
                color: Color(0x800F172A),
                blurRadius: 30,
                spreadRadius: -12,
                offset: Offset(0, 14),
              ),
            ],
          ),
          child: Row(
            children: [
              for (final (i, t) in tabs.indexed) ...[
                if (i > 0) const SizedBox(width: 4),
                Expanded(
                  child: _TabButton(
                    tab: t,
                    on: i == selected,
                    onTap: () => onSelected(i),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({required this.tab, required this.on, required this.onTap});

  final FieldTab tab;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final fg = on ? p.on : Colors.white.withValues(alpha: .62);
    final n = tab.badge ?? 0;
    final icon = Icon(tab.icon, size: 22, color: fg);
    return Semantics(
      selected: on,
      button: true,
      child: Material(
        key: tab.key,
        color: on ? p.pri : Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (n > 0)
                    Badge(
                      label: Text('$n'),
                      backgroundColor: p.acc,
                      child: icon,
                    )
                  else
                    icon,
                  const SizedBox(height: 2),
                  Text(
                    tab.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: fg,
                      fontSize: 10.5,
                      fontWeight: on ? FontWeight.w700 : FontWeight.w500,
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
