import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/generated/app_localizations.dart';
import '../../../core/theme/field_palette.dart';
import '../../../shared/widgets/slide_time_bars.dart';
import '../data/deck_models.dart';

/// Presents [deck] full screen (MR-09) and returns the seconds spent on
/// each slide; closing early returns the time so far.
Future<List<int>?> openDeckPlayer(
  BuildContext context,
  Deck deck, {
  DateTime Function()? clock,
}) => Navigator.of(context).push<List<int>>(
  MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => DeckPlayerScreen(deck: deck, clock: clock),
  ),
);

/// The e-detailing player: one slide at a time, swipe or Back/Next, a timer
/// for the slide on screen, and dots for where the rep is in the deck.
class DeckPlayerScreen extends StatefulWidget {
  const DeckPlayerScreen({super.key, required this.deck, this.clock});

  final Deck deck;

  /// Injected in tests; defaults to [DateTime.now].
  final DateTime Function()? clock;

  @override
  State<DeckPlayerScreen> createState() => _DeckPlayerScreenState();
}

class _DeckPlayerScreenState extends State<DeckPlayerScreen> {
  late final DateTime Function() _now = widget.clock ?? DateTime.now;
  late final List<int> _ms = List.filled(widget.deck.slides.length, 0);
  late DateTime _since = _now();
  final _pages = PageController();
  late final Timer _tick;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _tick.cancel();
    _pages.dispose();
    super.dispose();
  }

  void _flush() {
    final now = _now();
    final spent = now.difference(_since).inMilliseconds;
    if (spent > 0) _ms[_index] += spent;
    _since = now;
  }

  List<int> _seconds() {
    _flush();
    return [for (final m in _ms) (m / 1000).round()];
  }

  int get _current {
    final open = _now().difference(_since).inMilliseconds;
    return ((_ms[_index] + (open > 0 ? open : 0)) / 1000).floor();
  }

  void _show(int i) {
    if (i == _index || i < 0 || i >= _ms.length) return;
    _flush();
    setState(() => _index = i);
  }

  void _go(int i) {
    _show(i);
    _pages.jumpToPage(i);
  }

  void _close() => Navigator.of(context).pop(_seconds());

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final p = context.palette;
    final deck = widget.deck;
    final count = deck.slides.length;
    final last = _index == count - 1;
    final light = p.bg;
    final dim = light.withValues(alpha: 0.12);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: Scaffold(
        backgroundColor: p.ink,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                child: Row(
                  children: [
                    IconButton(
                      key: const Key('deck.close'),
                      tooltip: l10n.deckClose,
                      style: IconButton.styleFrom(
                        backgroundColor: dim,
                        foregroundColor: light,
                      ),
                      onPressed: _close,
                      icon: const Icon(Icons.close),
                    ),
                    Expanded(
                      child: Text(
                        l10n.deckProgress(deck.name(locale), _index + 1, count),
                        key: const Key('deck.title'),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: light,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: dim,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.schedule, size: 16, color: light),
                            const SizedBox(width: 4),
                            Text(
                              SlideTimeBars.mmss(_current),
                              key: const Key('deck.timer'),
                              textDirection: TextDirection.ltr,
                              style: TextStyle(
                                color: light,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PageView.builder(
                  key: const Key('deck.pages'),
                  controller: _pages,
                  itemCount: count,
                  onPageChanged: _show,
                  itemBuilder: (context, i) =>
                      _Slide(slide: deck.slides[i], index: i),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < count; i++)
                      AnimatedContainer(
                        key: Key('deck.dot.$i'),
                        duration: const Duration(milliseconds: 150),
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: i == _index ? 18 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: i == _index
                              ? light
                              : light.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        key: const Key('deck.back'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: light,
                          backgroundColor: dim,
                          side: BorderSide.none,
                          minimumSize: const Size.fromHeight(48),
                        ),
                        onPressed: _index == 0 ? null : () => _go(_index - 1),
                        icon: const Icon(Icons.chevron_left),
                        label: Text(l10n.deckBack),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: last
                          ? FilledButton.icon(
                              key: const Key('deck.finish'),
                              style: FilledButton.styleFrom(
                                minimumSize: const Size.fromHeight(48),
                              ),
                              onPressed: _close,
                              icon: const Icon(Icons.check),
                              label: Text(l10n.deckFinish),
                            )
                          : FilledButton.icon(
                              key: const Key('deck.next'),
                              style: FilledButton.styleFrom(
                                minimumSize: const Size.fromHeight(48),
                              ),
                              onPressed: () => _go(_index + 1),
                              icon: const Icon(Icons.chevron_right),
                              label: Text(l10n.deckNext),
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Slide extends StatelessWidget {
  const _Slide({required this.slide, required this.index});

  final DeckSlide slide;
  final int index;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final p = context.palette;
    final theme = Theme.of(context);
    final subtitle = slide.subtitle(locale);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [p.hero1, p.hero2],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Center(
                  child: Icon(
                    Icons.slideshow_outlined,
                    size: 96,
                    color: p.on.withValues(alpha: 0.35),
                  ),
                ),
              ),
              Text(
                slide.title(locale),
                key: Key('deck.slide.$index'),
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: p.on,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (subtitle.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: p.on.withValues(alpha: 0.85),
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
