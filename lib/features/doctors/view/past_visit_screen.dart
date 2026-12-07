import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/generated/app_localizations.dart';
import '../../../core/theme/field_palette.dart';
import '../../../shared/widgets/field_card.dart';
import '../../../shared/widgets/info_banner.dart';
import '../../../shared/widgets/menu_row.dart';
import '../../../shared/widgets/slide_time_bars.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../visits/data/visit_models.dart';
import '../bloc/doctors_cubit.dart';
import '../data/doctor_models.dart';

/// Past visit details (MR-17), opened from the doctor profile's last
/// visits: the check-in, products presented with the doctor's interest and
/// the time per slide, samples given, feedback and the voice note. Every
/// part is optional, so an older record still opens.
class PastVisitScreen extends StatelessWidget {
  const PastVisitScreen({
    super.key,
    required this.doctorId,
    required this.visitId,
  });

  final String doctorId;
  final String visitId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final p = context.palette;
    final state = context.watch<DoctorsCubit>().state;
    final v = state.pastVisit(doctorId, visitId);
    final doctor = state.doctor(doctorId);
    if (v == null || doctor == null) return Scaffold(appBar: AppBar());
    final tag = locale.toLanguageTag();
    final muted = TextStyle(color: p.ink6, fontSize: 13);
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(DateFormat.MMMEd(tag).format(v.date)),
            Text(
              doctor.account.name(locale),
              style: TextStyle(fontSize: 12.5, color: p.ink6),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          if (v.waiting) ...[
            InfoBanner(
              tone: BannerTone.warn,
              icon: Icons.cloud_upload_outlined,
              text: l10n.doctorVisitWaiting,
            ),
            const SizedBox(height: 10),
          ],
          if (v.time case final time?)
            InfoBanner(
              tone: BannerTone.ok,
              icon: Icons.verified_user_outlined,
              textKey: const Key('pastVisit.checkIn'),
              text: [
                l10n.pastVisitCheckedIn(time),
                if (v.distanceM != null) l10n.pastVisitMetres(v.distanceM!),
                if (v.minutes != null) l10n.pastVisitMinutes(v.minutes!),
              ].join(' · '),
            ),
          const SizedBox(height: 8),
          SectionHeader(l10n.visitProducts),
          if (v.presented.isEmpty && v.productIds.isEmpty)
            FieldCard(child: Text(l10n.pastVisitNoProducts, style: muted))
          else
            FieldCard(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Column(
                children: [
                  for (final (i, pr) in _presented(v).indexed) ...[
                    if (i > 0) Divider(height: 1, color: p.line),
                    _Presented(
                      product: pr,
                      name: state.productName(pr.productId, locale),
                    ),
                  ],
                ],
              ),
            ),
          const SizedBox(height: 8),
          SectionHeader(l10n.pastVisitSamplesGiven),
          if (v.samplesGiven.isNotEmpty)
            MenuList(
              children: [
                for (final s in v.samplesGiven)
                  MenuRow(
                    key: Key('pastVisit.sample.${s.productId}'),
                    icon: Icons.medication_outlined,
                    mutedIcon: true,
                    title: l10n.pastVisitSampleLine(
                      s.qty,
                      state.productName(s.productId, locale),
                    ),
                    subtitle: s.signed ? l10n.pastVisitSigned : null,
                    trailing: s.signed
                        ? Icon(Icons.draw_outlined, size: 20, color: p.green)
                        : const SizedBox.shrink(),
                  ),
              ],
            )
          else
            FieldCard(
              child: Text(
                v.samples > 0
                    ? l10n.doctorVisitSamples(v.samples)
                    : l10n.pastVisitNoSamples,
                key: const Key('pastVisit.noSamples'),
                style: muted,
              ),
            ),
          if (v.feedback != null || v.note.isNotEmpty || v.request != null) ...[
            const SizedBox(height: 8),
            SectionHeader(l10n.pastVisitFeedback),
            FieldCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (v.feedback case final f?)
                    StatusChip(
                      text: switch (f) {
                        DoctorFeedback.positive => l10n.feedbackPositive,
                        DoctorFeedback.neutral => l10n.feedbackNeutral,
                        DoctorFeedback.concerned => l10n.feedbackConcerned,
                      },
                      tone: f == DoctorFeedback.positive
                          ? ChipTone.green
                          : ChipTone.neutral,
                    ),
                  if (v.note.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(v.note, key: const Key('pastVisit.note')),
                  ],
                  if (v.request case final r?) ...[
                    const SizedBox(height: 8),
                    Text(
                      l10n.pastVisitRequest(r),
                      key: const Key('pastVisit.request'),
                      style: muted,
                    ),
                  ],
                ],
              ),
            ),
          ],
          if (v.voiceSeconds case final s?) ...[
            const SizedBox(height: 12),
            MenuList(
              children: [
                MenuRow(
                  key: const Key('pastVisit.voice'),
                  icon: Icons.mic_none_rounded,
                  title: l10n.pastVisitVoiceNote,
                  subtitle: SlideTimeBars.mmss(s),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  /// The products presented, with an entry for any product the record
  /// lists without details.
  static List<PresentedProduct> _presented(PastVisit v) {
    final known = {for (final p in v.presented) p.productId};
    return [
      ...v.presented,
      for (final id in v.productIds)
        if (!known.contains(id)) PresentedProduct(productId: id),
    ];
  }
}

class _Presented extends StatelessWidget {
  const _Presented({required this.product, required this.name});

  final PresentedProduct product;
  final String name;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    return Padding(
      key: Key('pastVisit.product.${product.productId}'),
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  name,
                  style: TextStyle(fontWeight: FontWeight.w600, color: p.ink),
                ),
              ),
              if (product.stars case final s?) StarRating(stars: s),
            ],
          ),
          if (product.slideSeconds.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              l10n.pastVisitTimePerSlide,
              style: TextStyle(fontSize: 12, color: p.ink6),
            ),
            const SizedBox(height: 6),
            SlideTimeBars(seconds: product.slideSeconds),
          ],
        ],
      ),
    );
  }
}
