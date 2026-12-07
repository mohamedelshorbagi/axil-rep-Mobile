import 'package:material_ui/material_ui.dart';

import '../../core/i18n/generated/app_localizations.dart';
import '../../core/theme/field_palette.dart';
import 'initials_avatar.dart';

/// "Good morning, Karim" with the date under it and the rep's initials, at
/// the top of Today (prototype F-02).
class GreetingHeader extends StatelessWidget {
  const GreetingHeader({
    super.key,
    required this.name,
    required this.subtitle,
    this.now,
    this.trailing,
  });

  /// The signed-in rep; empty shows the greeting without a name.
  final String name;
  final String subtitle;

  /// For the greeting; defaults to the clock.
  final DateTime? now;
  final Widget? trailing;

  static String greeting(AppLocalizations l10n, String name, DateTime now) {
    final first = name.trim().split(RegExp(r'\s+')).first;
    if (first.isEmpty) return l10n.tabToday;
    return switch (now.hour) {
      < 12 => l10n.greetMorning(first),
      < 17 => l10n.greetAfternoon(first),
      _ => l10n.greetEvening(first),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          if (name.trim().isNotEmpty) ...[
            InitialsAvatar(name),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  greeting(l10n, name, now ?? DateTime.now()),
                  key: const Key('today.greeting'),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: p.ink,
                  ),
                ),
                Text(subtitle, style: TextStyle(fontSize: 12, color: p.ink6)),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
