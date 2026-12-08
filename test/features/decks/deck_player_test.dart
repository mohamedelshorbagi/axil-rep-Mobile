import 'dart:convert';

import 'package:axil_rep_mobile/core/i18n/generated/app_localizations.dart';
import 'package:axil_rep_mobile/core/theme/app_theme.dart';
import 'package:axil_rep_mobile/core/theme/field_palette.dart';
import 'package:axil_rep_mobile/features/decks/data/deck_models.dart';
import 'package:axil_rep_mobile/features/decks/view/deck_player_screen.dart';
import 'package:axil_rep_mobile/features/doctors/data/doctor_models.dart';
import 'package:axil_rep_mobile/features/visits/data/visit_models.dart';
import 'package:axil_rep_mobile/features/visits/data/visit_repository.dart';
import 'package:axil_rep_mobile/features/visits/visit_services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fakes.dart';
import '../../helpers/mock_world.dart';
import '../../helpers/pump_app.dart';

Map<String, Object?> _slide(String en, String ar) => {
  'title': {'en': en, 'ar': ar},
  'subtitle': {'en': '$en, more', 'ar': '$ar، المزيد'},
};

final _deck = Deck.fromJson('deck-1', {
  'productId': 'cardiora',
  'name': {'en': 'Cardiora 2026', 'ar': 'Cardiora 2026'},
  'slides': [
    _slide('One', 'واحد'),
    _slide('Two', 'اثنان'),
    _slide('Three', 'ثلاثة'),
  ],
})!;

/// AXILR-112: the deck player (MR-09) and the Presentations section of
/// the visit (MR-08), offline, then sent with the report.
void main() {
  group('deck records', () {
    test('a pulled deck needs a product and slides', () {
      expect(_deck.slides, hasLength(3));
      expect(_deck.name(const Locale('ar')), 'Cardiora 2026');
      expect(_deck.slides[1].title(const Locale('ar')), 'اثنان');
      expect(_deck.slides[1].subtitle(const Locale('en')), 'Two, more');
      expect(Deck.fromJson('x', {'slides': []}), isNull);
      expect(Deck.fromJson('x', {'productId': 'p', 'slides': []}), isNull);
      expect(
        Deck.fromJson('x', {
          'productId': 'p',
          'slides': [
            {'subtitle': 'no title'},
            _slide('Kept', 'باقية'),
          ],
        })!.slides.single.title(const Locale('en')),
        'Kept',
      );
    });

    test('two presentations add up slide by slide', () {
      expect(addSlideSeconds([10, 5], [1, 2, 3]), [11, 7, 3]);
      expect(addSlideSeconds(const [], [4]), [4]);
    });

    test('a visit keeps its slide times and shows them as a past visit', () {
      final at = DateTime.utc(2026, 12, 8, 9);
      final record = VisitRecord.fromJson(
        VisitRecord(
          id: 'v1',
          day: '2026-12-08',
          accountId: 'doc-hany',
          checkIn: CheckIn(at: at, lat: 30, lng: 31, accuracyM: 5),
          products: const {'cardiora'},
          ratings: const {'cardiora': 4},
          slideSeconds: const {
            'cardiora': [30, 15, 9],
          },
          finishedAt: at.add(const Duration(minutes: 12)),
        ).toJson(),
      )!;
      expect(record.slideSeconds, {
        'cardiora': [30, 15, 9],
      });
      final past = PastVisit.fromRecord(record, waiting: false);
      expect(past.presented.single.slideSeconds, [30, 15, 9]);
      expect(past.presented.single.stars, 4);
    });
  });

  group('player', () {
    late DateTime now;
    List<int>? result;

    setUp(() {
      now = DateTime(2026, 12, 8, 11);
      result = null;
    });

    Future<void> openPlayer(
      WidgetTester tester, {
      Locale locale = const Locale('en'),
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(FieldPalette.build()),
          locale: locale,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => TextButton(
              key: const Key('open'),
              onPressed: () async => result = await openDeckPlayer(
                context,
                _deck,
                clock: () => now,
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(const Key('open')));
      await tester.pumpAndSettle();
    }

    Future<void> wait(WidgetTester tester, int seconds) async {
      now = now.add(Duration(seconds: seconds));
      await tester.pump(const Duration(seconds: 1));
    }

    testWidgets('times each slide through Next, swipe and Back, then '
        'finishes', (tester) async {
      await openPlayer(tester);
      expect(find.text('Cardiora 2026 · 1/3'), findsOneWidget);
      expect(find.text('One'), findsOneWidget);
      expect(
        tester
            .widget<OutlinedButton>(find.byKey(const Key('deck.back')))
            .onPressed,
        isNull,
        reason: 'no slide before the first',
      );
      expect(find.byKey(const Key('deck.finish')), findsNothing);

      await wait(tester, 30);
      expect(find.text('0:30'), findsOneWidget);
      await tester.tap(find.byKey(const Key('deck.next')));
      await tester.pumpAndSettle();
      expect(find.text('Cardiora 2026 · 2/3'), findsOneWidget);
      expect(find.text('0:00'), findsOneWidget);

      await wait(tester, 12);
      await tester.fling(
        find.byKey(const Key('deck.pages')),
        const Offset(-400, 0),
        1000,
      );
      await tester.pumpAndSettle();
      expect(find.text('Cardiora 2026 · 3/3'), findsOneWidget);
      expect(find.byKey(const Key('deck.finish')), findsOneWidget);

      await wait(tester, 5);
      await tester.tap(find.byKey(const Key('deck.back')));
      await tester.pumpAndSettle();
      expect(find.text('Two'), findsOneWidget);
      expect(find.text('0:12'), findsOneWidget, reason: 'time adds up');

      await wait(tester, 3);
      await tester.tap(find.byKey(const Key('deck.next')));
      await tester.pumpAndSettle();
      await wait(tester, 4);
      await tester.tap(find.byKey(const Key('deck.finish')));
      await tester.pumpAndSettle();
      expect(result, [30, 15, 9]);
      expect(find.byType(DeckPlayerScreen), findsNothing);
    });

    testWidgets('closing early keeps the time so far', (tester) async {
      await openPlayer(tester);
      await wait(tester, 8);
      await tester.tap(find.byKey(const Key('deck.close')));
      await tester.pumpAndSettle();
      expect(result, [8, 0, 0]);
    });

    testWidgets('in Arabic the deck reads right to left, times stay m:ss', (
      tester,
    ) async {
      await openPlayer(tester, locale: const Locale('ar'));
      expect(find.text('واحد'), findsOneWidget);
      expect(directionOf(tester, find.text('واحد')), TextDirection.rtl);
      expect(find.text('التالي'), findsOneWidget);
      await wait(tester, 65);
      final timer = tester.widget<Text>(find.byKey(const Key('deck.timer')));
      expect(timer.data, '1:05');
      expect(timer.textDirection, TextDirection.ltr);
      // Swiping towards the start side (right in RTL) goes forward.
      await tester.fling(
        find.byKey(const Key('deck.pages')),
        const Offset(400, 0),
        1000,
      );
      await tester.pumpAndSettle();
      expect(find.text('اثنان'), findsOneWidget);
    });
  });

  group('in the visit', () {
    late MockWorld world;

    setUp(() => world = MockWorld());

    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 6; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> tapKey(WidgetTester tester, String key) async {
      final target = find.byKey(Key(key));
      if (target.evaluate().isEmpty) {
        await tester.scrollUntilVisible(
          target,
          200,
          scrollable: find
              .byWidgetPredicate(
                (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
              )
              .last,
        );
      }
      await tester.ensureVisible(target);
      for (final m in tester.stateList<ScaffoldMessengerState>(
        find.byType(ScaffoldMessenger),
      )) {
        m.removeCurrentSnackBar();
      }
      await tester.pump();
      await tester.tap(target);
      await settle(tester);
    }

    Future<void> startVisit(
      WidgetTester tester, {
      Locale locale = const Locale('en'),
    }) async {
      await world.signIn();
      await pumpFieldApp(
        tester,
        world.auth,
        sync: world.sync,
        visits: VisitServices(
          repository: world.visits,
          location: FakeLocationService(),
          recorder: FakeVoiceRecorder.new,
        ),
        locale: locale,
      );
      await settle(tester);
      world.offline = true;
      await tapKey(tester, 'today.start');
      await tapKey(tester, 'visit.checkIn');
    }

    Future<void> closeApp(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(world.db.close);
    }

    testWidgets('a deck on the phone is presented offline and its time per '
        'slide goes with the report', (tester) async {
      await startVisit(tester);
      expect(find.text('Presentations'), findsOneWidget);
      expect(find.byKey(const Key('visit.deck.deck-cardiora')), findsOneWidget);
      expect(find.text('6 slides · on this phone'), findsOneWidget);

      await tapKey(tester, 'visit.deck.deck-cardiora.present');
      expect(find.byType(DeckPlayerScreen), findsOneWidget);
      expect(find.text('Cardiora 2026 · 1/6'), findsOneWidget);
      // The player times with the wall clock: stay on the first slide.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 1100)),
      );
      await tester.tap(find.byKey(const Key('deck.close')));
      await settle(tester);
      expect(find.byType(DeckPlayerScreen), findsNothing);
      expect(find.text('Time per slide saved to this visit'), findsOneWidget);
      expect(
        find.byKey(const Key('visit.deck.deck-cardiora.presented')),
        findsOneWidget,
      );
      // Presenting counts the product as presented; it still needs stars.
      final chip = tester.widget<FilterChip>(
        find.byKey(const Key('visit.product.cardiora')),
      );
      expect(chip.selected, isTrue);

      await tapKey(tester, 'visit.rating.cardiora.5');
      await tapKey(tester, 'visit.finish');
      final report = [
        for (final op in world.sync.state.operations)
          if (op.kind == VisitRepository.reportKind)
            jsonDecode(op.payload) as Map<String, Object?>,
      ].single;
      expect(report['products'], ['cardiora']);
      final slides =
          (report['slideSeconds']! as Map<String, Object?>)['cardiora']!
              as List<Object?>;
      expect(slides, hasLength(6));
      expect(slides.first, greaterThanOrEqualTo(1));
      expect(slides.skip(1), everyElement(0));

      world.offline = false;
      world.sync.syncNow().ignore();
      await settle(tester);
      expect(world.sync.state.operations, isEmpty);
      await closeApp(tester);
    });

    testWidgets('unticking the product drops its slide times', (tester) async {
      await startVisit(tester);
      await tapKey(tester, 'visit.deck.deck-lipovan.present');
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 700)),
      );
      await tester.tap(find.byKey(const Key('deck.close')));
      await settle(tester);
      expect(
        find.byKey(const Key('visit.deck.deck-lipovan.presented')),
        findsOneWidget,
      );
      await tapKey(tester, 'visit.product.lipovan');
      expect(
        find.byKey(const Key('visit.deck.deck-lipovan.presented')),
        findsNothing,
      );
      await closeApp(tester);
    });

    testWidgets('the Presentations section in Arabic', (tester) async {
      await startVisit(tester, locale: const Locale('ar'));
      expect(find.text('العروض التقديمية'), findsOneWidget);
      expect(
        directionOf(tester, find.text('العروض التقديمية')),
        TextDirection.rtl,
      );
      expect(find.text('6 شرائح · على هذا الهاتف'), findsOneWidget);
      await closeApp(tester);
    });
  });
}
