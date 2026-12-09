import 'package:intl/intl.dart' show DateFormat, NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/generated/app_localizations.dart';
import '../../../core/theme/field_palette.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/field_card.dart';
import '../data/work_models.dart';
import '../work_services.dart';

/// "186,000 / 240,000 EGP" or "178 / 186".
String targetFigures(AppLocalizations l10n, String tag, Target t) {
  final n = NumberFormat.decimalPattern(tag);
  return t.unit == TargetUnit.egp
      ? l10n.targetEgp(n.format(t.actual), n.format(t.goal))
      : l10n.targetCount(n.format(t.actual), n.format(t.goal));
}

/// My targets (F-05): each target the manager set this month against the
/// actual figure so far. Read only; there are no target alerts in V1.
class TargetsScreen extends StatelessWidget {
  const TargetsScreen({
    super.key,
    required this.services,
    required this.roleCode,
    this.clock,
  });

  final WorkServices services;

  /// `medical_rep` or `sales_rep`.
  final String roleCode;

  /// Injected in tests; defaults to [DateTime.now].
  final DateTime Function()? clock;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tag = Localizations.localeOf(context).toLanguageTag();
    final now = (clock ?? DateTime.now)();
    final today = DateTime(now.year, now.month, now.day);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.targetsTitle)),
      body: StreamBuilder<List<Target>>(
        stream: services.repository.watchTargets(roleCode),
        builder: (context, snap) {
          final targets = snap.data;
          if (targets == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (targets.isEmpty) {
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                EmptyState(
                  key: const Key('targets.empty'),
                  icon: Icons.track_changes_outlined,
                  title: l10n.targetsEmpty,
                  message: l10n.targetsEmptyHelp,
                ),
              ],
            );
          }
          final first = targets.first;
          final daysLeft = first.closes.difference(today).inDays;
          final month = DateFormat.yMMMM(tag)
              .format(DateTime.parse('${first.period}-01'));
          return ListView(
            key: const Key('targets.list'),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              Text(
                l10n.targetsPeriod(month),
                key: const Key('targets.period'),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              for (final t in targets) ...[
                _TargetCard(target: t, daysLeft: daysLeft),
                const SizedBox(height: 10),
              ],
              if (roleCode == 'medical_rep')
                Text(
                  l10n.targetsPharmacyOnce,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
            ],
          );
        },
      ),
    );
  }
}

class _TargetCard extends StatelessWidget {
  const _TargetCard({required this.target, required this.daysLeft});

  final Target target;
  final int daysLeft;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final theme = Theme.of(context);
    final p = context.palette;
    final t = target;
    return FieldCard(
      key: Key('targets.item.${t.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(t.name(locale), style: theme.textTheme.titleSmall),
              ),
              Text(
                targetFigures(l10n, locale.toLanguageTag(), t),
                key: Key('targets.item.${t.id}.figures'),
                style: theme.textTheme.titleSmall,
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: t.progress.clamp(0, 1).toDouble(),
              minHeight: 10,
              backgroundColor: p.line2,
              color: t.progress >= 1 ? p.green : p.hero2,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Text(
                l10n.targetAchieved(t.percent),
                key: Key('targets.item.${t.id}.percent'),
                style: theme.textTheme.bodySmall,
              ),
              const Spacer(),
              Text(
                daysLeft <= 0
                    ? l10n.targetClosesToday
                    : l10n.targetClosesIn(daysLeft),
                style: theme.textTheme.bodySmall?.copyWith(color: p.ink6),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The first of this month's targets as a card that opens My targets, for
/// a Today tab (the sales rep's net sales). Nothing when there is none.
class TargetSummaryCard extends StatelessWidget {
  const TargetSummaryCard({
    super.key,
    required this.services,
    required this.roleCode,
  });

  final WorkServices services;
  final String roleCode;

  @override
  Widget build(BuildContext context) => StreamBuilder<List<Target>>(
    stream: services.repository.watchTargets(roleCode),
    builder: (context, snap) {
      final t = snap.data?.firstOrNull;
      if (t == null) return const SizedBox.shrink();
      final l10n = AppLocalizations.of(context);
      final locale = Localizations.localeOf(context);
      final theme = Theme.of(context);
      final p = context.palette;
      return Padding(
        padding: const EdgeInsets.only(top: 10),
        child: FieldCard(
          key: const Key('targets.summary'),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) =>
                  TargetsScreen(services: services, roleCode: roleCode),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(Icons.track_changes_outlined, color: p.txt),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      t.name(locale),
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                  Text(
                    l10n.targetAchieved(t.percent),
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: t.progress.clamp(0, 1).toDouble(),
                  minHeight: 8,
                  backgroundColor: p.line2,
                  color: t.progress >= 1 ? p.green : p.hero2,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                targetFigures(l10n, locale.toLanguageTag(), t),
                key: const Key('targets.summary.figures'),
                style: theme.textTheme.bodySmall?.copyWith(color: p.ink6),
              ),
            ],
          ),
        ),
      );
    },
  );
}
