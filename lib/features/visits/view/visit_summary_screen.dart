import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/generated/app_localizations.dart';
import '../../../core/theme/field_palette.dart';
import '../../../shared/widgets/menu_row.dart';

/// What the summary shows of a finished visit.
@immutable
class VisitSummary {
  const VisitSummary({
    required this.name,
    required this.minutes,
    required this.checkInTime,
    required this.distanceM,
    required this.products,
    required this.sampleUnits,
    required this.signed,
    required this.voiceNotes,
    this.pharmacy = false,
  });

  final String name;
  final int minutes;

  /// `HH:mm`.
  final String checkInTime;
  final int? distanceM;

  /// Names of the products presented.
  final List<String> products;
  final int sampleUnits;
  final bool signed;
  final int voiceNotes;
  final bool pharmacy;
}

/// The visit saved (MR-11): time in the clinic, products presented,
/// samples taken from the bag and voice notes. Everything is already on
/// the phone and in the queue.
class VisitSummaryScreen extends StatelessWidget {
  const VisitSummaryScreen({super.key, required this.summary});

  final VisitSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = context.palette;
    final s = summary;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(l10n.summaryTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 8),
          Center(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: p.greenBg,
                shape: BoxShape.circle,
              ),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Icon(Icons.check, size: 40, color: p.green),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.summaryDone(s.name),
            key: const Key('summary.title'),
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 6),
          Text(
            s.sampleUnits > 0
                ? l10n.summarySavedSamples(s.sampleUnits)
                : l10n.summarySaved,
            key: const Key('summary.saved'),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 20),
          MenuList(
            children: [
              MenuRow(
                key: const Key('summary.time'),
                icon: Icons.schedule,
                title: l10n.summaryMinutes(s.minutes),
                subtitle: s.distanceM == null
                    ? l10n.summaryCheckedIn(s.checkInTime)
                    : l10n.summaryCheckedInAt(s.checkInTime, s.distanceM!),
                trailing: const SizedBox.shrink(),
              ),
              if (!s.pharmacy)
                MenuRow(
                  key: const Key('summary.products'),
                  icon: Icons.medication_outlined,
                  title: s.products.isEmpty ? '–' : s.products.join(', '),
                  subtitle: l10n.visitProducts,
                  trailing: const SizedBox.shrink(),
                ),
              if (!s.pharmacy)
                MenuRow(
                  key: const Key('summary.samples'),
                  icon: Icons.inventory_2_outlined,
                  title: l10n.summaryUnits(s.sampleUnits),
                  subtitle: s.sampleUnits > 0 && s.signed
                      ? l10n.pastVisitSigned
                      : null,
                  trailing: const SizedBox.shrink(),
                ),
              MenuRow(
                key: const Key('summary.voice'),
                icon: Icons.mic_none,
                title: l10n.summaryVoice(s.voiceNotes),
                trailing: const SizedBox.shrink(),
              ),
            ],
          ),
          const SizedBox(height: 20),
          FilledButton(
            key: const Key('summary.done'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.summaryBack),
          ),
        ],
      ),
    );
  }
}
