import 'package:axil_rep_mobile/core/i18n/generated/app_localizations.dart';
import 'package:axil_rep_mobile/core/theme/app_theme.dart';
import 'package:axil_rep_mobile/core/theme/field_palette.dart';
import 'package:axil_rep_mobile/shared/widgets/chip_filter_bar.dart';
import 'package:axil_rep_mobile/shared/widgets/empty_state.dart';
import 'package:axil_rep_mobile/shared/widgets/fact_grid.dart';
import 'package:axil_rep_mobile/shared/widgets/field_tab_bar.dart';
import 'package:axil_rep_mobile/shared/widgets/greeting_header.dart';
import 'package:axil_rep_mobile/shared/widgets/hero_card.dart';
import 'package:axil_rep_mobile/shared/widgets/info_banner.dart';
import 'package:axil_rep_mobile/shared/widgets/initials_avatar.dart';
import 'package:axil_rep_mobile/shared/widgets/menu_row.dart';
import 'package:axil_rep_mobile/shared/widgets/slide_time_bars.dart';
import 'package:axil_rep_mobile/shared/widgets/stat_tiles.dart';
import 'package:axil_rep_mobile/shared/widgets/status_chip.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The shared field kit in isolation, in English and in Arabic (RTL).
Future<void> pumpKit(
  WidgetTester tester,
  Widget child, {
  Locale locale = const Locale('en'),
  FieldPalette? palette,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.build(palette ?? FieldPalette.build()),
      locale: locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: ListView(padding: const EdgeInsets.all(16), children: [child]),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('palette', () {
    test('no company colour gives the product default set', () {
      final p = FieldPalette.build();
      expect(p.pri, const Color(0xFF1FE0B0));
      expect(p.on, const Color(0xFF0A1F1A));
    });

    test('a company colour drives the brand colours', () {
      const brand = Color(0xFF1B5E20);
      final p = FieldPalette.build(brand: brand);
      expect(p.pri, brand);
      // Dark brand: white text on it.
      expect(p.on, Colors.white);
      expect(p.soft, isNot(FieldPalette.build().soft));
    });

    test('a light company colour gets dark text on it', () {
      final p = FieldPalette.build(brand: const Color(0xFFFFE082));
      expect(p.on.computeLuminance(), lessThan(.1));
    });

    testWidgets('the theme carries the palette', (tester) async {
      const brand = Color(0xFF0D47A1);
      await pumpKit(
        tester,
        const Text('probe'),
        palette: FieldPalette.build(brand: brand),
      );
      expect(tester.element(find.text('probe')).palette.pri, brand);
    });
  });

  group('GreetingHeader', () {
    testWidgets('greets by the first name and the time of day', (tester) async {
      await pumpKit(
        tester,
        GreetingHeader(
          name: 'Karim Adel',
          subtitle: 'Monday',
          now: DateTime(2026, 12, 7, 9),
        ),
      );
      expect(find.text('Good morning, Karim'), findsOneWidget);
      expect(find.text('KA'), findsOneWidget);
    });

    testWidgets('afternoon and evening in Arabic', (tester) async {
      await pumpKit(
        tester,
        Column(
          children: [
            GreetingHeader(
              key: const Key('pm'),
              name: 'كريم عادل',
              subtitle: '',
              now: DateTime(2026, 12, 7, 20),
            ),
          ],
        ),
        locale: const Locale('ar'),
      );
      expect(find.text('مساء الخير يا كريم'), findsOneWidget);
      expect(
        Directionality.of(tester.element(find.byKey(const Key('pm')))),
        TextDirection.rtl,
      );
    });

    testWidgets('no name shows Today', (tester) async {
      await pumpKit(tester, const GreetingHeader(name: '', subtitle: ''));
      expect(find.text('Today'), findsOneWidget);
      expect(find.byType(InitialsAvatar), findsNothing);
    });
  });

  group('InitialsAvatar', () {
    test('two initials, titles skipped', () {
      expect(InitialsAvatar.initials('Karim Adel'), 'KA');
      expect(InitialsAvatar.initials('Dr. Hany Fawzy'), 'HF');
      expect(InitialsAvatar.initials('Salma'), 'S');
      expect(InitialsAvatar.initials(''), '');
    });
  });

  group('MenuRow', () {
    testWidgets('chevron follows the reading direction', (tester) async {
      var taps = 0;
      for (final locale in const [Locale('en'), Locale('ar')]) {
        await pumpKit(
          tester,
          MenuList(
            children: [
              MenuRow(
                key: const Key('row'),
                icon: Icons.sync,
                title: 'Sync',
                subtitle: 'All sent',
                onTap: () => taps++,
              ),
              const MenuRow(title: 'Plain'),
            ],
          ),
          locale: locale,
        );
        // One mirrored icon, never chevron_left (which would mirror twice).
        expect(find.byIcon(Icons.chevron_right), findsOneWidget);
        expect(find.byIcon(Icons.chevron_left), findsNothing);
        expect(find.text('All sent'), findsOneWidget);
        await tester.tap(find.byKey(const Key('row')));
      }
      expect(taps, 2);
      // Rows of a MenuList are split by a hairline.
      expect(find.byType(Divider), findsOneWidget);
    });
  });

  group('FieldTabBar', () {
    testWidgets('selects a tab, marks it, and shows a badge', (tester) async {
      var selected = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.fallback(),
          home: StatefulBuilder(
            builder: (context, setState) => Scaffold(
              bottomNavigationBar: FieldTabBar(
                selected: selected,
                onSelected: (i) => setState(() => selected = i),
                tabs: const [
                  FieldTab(key: Key('t.a'), icon: Icons.today, label: 'Today'),
                  FieldTab(
                    key: Key('t.b'),
                    icon: Icons.inbox,
                    label: 'Inbox',
                    badge: 3,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      final pri = FieldPalette.build().pri;
      Color fill(String k) =>
          tester.widget<Material>(find.byKey(Key(k))).color!;
      expect(fill('t.a'), pri);
      expect(find.text('3'), findsOneWidget);
      await tester.tap(find.byKey(const Key('t.b')));
      await tester.pumpAndSettle();
      expect(selected, 1);
      expect(fill('t.b'), pri);
      expect(fill('t.a'), Colors.transparent);
    });
  });

  group('status and banners', () {
    testWidgets('chip tones use the palette', (tester) async {
      await pumpKit(
        tester,
        const Wrap(
          children: [
            StatusChip(
              text: 'Delivered',
              tone: ChipTone.green,
              textKey: Key('green'),
            ),
            StatusChip(
              text: 'Awaiting',
              tone: ChipTone.amber,
              textKey: Key('amber'),
            ),
          ],
        ),
      );
      final p = FieldPalette.build();
      Color colour(String k) =>
          tester.widget<Text>(find.byKey(Key(k))).style!.color!;
      expect(colour('green'), p.green);
      expect(colour('amber'), p.amber);
    });

    testWidgets('banner, empty state, ring and tiles in Arabic', (
      tester,
    ) async {
      await pumpKit(
        tester,
        const Column(
          children: [
            InfoBanner(
              text: 'الكاميرا مرفوضة',
              tone: BannerTone.error,
              textKey: Key('banner'),
            ),
            EmptyState(icon: Icons.inbox, title: 'لا شيء هنا'),
            HeroCard(
              leading: ProgressRing(value: .5, label: '1/2'),
              title: 'تمت زيارة 1 من 2',
              subtitle: 'زيارتان',
            ),
            StatTiles(
              tiles: [
                (value: '12', label: 'زيارات', key: Key('tile.visits')),
                (value: '3', label: 'عينات', key: null),
              ],
            ),
          ],
        ),
        locale: const Locale('ar'),
      );
      expect(find.byKey(const Key('banner')), findsOneWidget);
      expect(find.text('لا شيء هنا'), findsOneWidget);
      expect(find.text('1/2'), findsOneWidget);
      expect(find.byKey(const Key('tile.visits')), findsOneWidget);
      expect(
        Directionality.of(tester.element(find.text('1/2'))),
        TextDirection.rtl,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('ChipFilterBar and FactGrid', () {
    testWidgets('a pill picks one value; null is all', (tester) async {
      String? picked = 'x';
      await pumpKit(
        tester,
        StatefulBuilder(
          builder: (context, setState) => ChipFilterBar<String>(
            keyPrefix: 'f',
            selected: picked,
            onSelected: (v) => setState(() => picked = v),
            options: const [(null, 'All'), ('A', 'Class A'), ('B', 'Class B')],
          ),
        ),
      );
      await tester.tap(find.byKey(const Key('f.A')));
      await tester.pump();
      expect(picked, 'A');
      final p = FieldPalette.build();
      expect(
        tester.widget<Material>(find.byKey(const Key('f.A'))).color,
        p.hero1,
      );
      await tester.tap(find.byKey(const Key('f.all')));
      await tester.pump();
      expect(picked, isNull);
    });

    testWidgets('facts in two columns, an empty one muted, in Arabic', (
      tester,
    ) async {
      await pumpKit(
        tester,
        const FactGrid(
          facts: [
            (label: 'اللقب', value: 'استشاري', muted: false, key: Key('a')),
            (label: 'الهاتف', value: 'غير مضاف', muted: true, key: Key('b')),
          ],
        ),
        locale: const Locale('ar'),
      );
      final a = tester.getRect(find.byKey(const Key('a')));
      final b = tester.getRect(find.byKey(const Key('b')));
      // Side by side, the first on the right in RTL.
      expect(a.top, b.top);
      expect(a.left, greaterThan(b.left));
      expect(
        tester.widget<Text>(find.byKey(const Key('b'))).style!.color,
        FieldPalette.build().ink4,
      );
    });
  });

  group('slide time bars', () {
    testWidgets('one bar per slide, tallest for the longest, m:ss in LTR', (
      tester,
    ) async {
      await pumpKit(
        tester,
        const Column(
          children: [
            SlideTimeBars(seconds: [30, 75, 15]),
            StarRating(stars: 4),
          ],
        ),
        locale: const Locale('ar'),
      );
      expect(find.text('1:15'), findsOneWidget);
      expect(
        tester.widget<Text>(find.text('0:30')).textDirection,
        TextDirection.ltr,
      );
      double barOf(int i) => tester
          .getSize(
            find
                .descendant(
                  of: find.byKey(Key('slideBar.$i')),
                  matching: find.byType(Container),
                )
                .first,
          )
          .height;
      expect(barOf(1), 40);
      expect(barOf(0), closeTo(16, 0.1));
      // Slide 1 sits on the start side, which is the right in Arabic.
      expect(
        tester.getCenter(find.byKey(const Key('slideBar.0'))).dx,
        greaterThan(tester.getCenter(find.byKey(const Key('slideBar.2'))).dx),
      );
      expect(find.byIcon(Icons.star_rounded), findsNWidgets(4));
      expect(find.byIcon(Icons.star_border_rounded), findsOneWidget);
    });
  });
}
