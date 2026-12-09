import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/mock_world.dart';
import '../../helpers/pump_app.dart';

/// The weekly plan (AXILR-109) end to end against the in-app mock BE:
/// route options, off-hours reasons, offline draft, submit, the manager's
/// decision.
void main() {
  late MockWorld world;

  setUp(() => world = MockWorld());

  /// Lets Drift and the mock BE finish their real async work, then
  /// rebuilds. Fake time alone never delivers Drift's stream results.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> openPlan(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
  }) async {
    await world.signIn();
    await pumpFieldApp(
      tester,
      world.auth,
      sync: world.sync,
      plan: world.plan,
      demoTools: true,
      locale: locale,
    );
    await tester.tap(find.byKey(const Key('shell.tab.plan')));
    await settle(tester);
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    final target = find.byKey(Key(key));
    if (target.evaluate().isEmpty) {
      // Lists build only what is on screen: scroll until it exists.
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
    await tester.ensureVisible(find.byKey(Key(key)));
    // A snackbar from the step before may cover the bottom actions.
    for (final m in tester.stateList<ScaffoldMessengerState>(
      find.byType(ScaffoldMessenger),
    )) {
      m.removeCurrentSnackBar();
    }
    await tester.pump();
    await tester.tap(find.byKey(Key(key)));
    await settle(tester);
  }

  Future<void> scrollToTop(WidgetTester tester) async {
    await tester.drag(find.byType(ListView).first, const Offset(0, 3000));
    await settle(tester);
  }

  Finder reasonFields() => find.byWidgetPredicate(
    (w) =>
        w is TextFormField &&
        (w.key as ValueKey<String>?)?.value.startsWith('plan.reason.') == true,
  );

  Future<void> closeApp(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(world.db.close);
  }

  testWidgets('a route option becomes a draft; off-hours need a reason; '
      'the manager approves', (tester) async {
    await openPlan(tester);
    expect(find.byKey(const Key('plan.empty')), findsOneWidget);

    await tapKey(tester, 'plan.autoOptions');
    expect(find.text('Option 1'), findsOneWidget);
    expect(find.text('Option 2'), findsOneWidget);
    await tapKey(tester, 'plan.option.use');

    // The editor opens on the draft; go to review.
    await tapKey(tester, 'plan.editor.review');
    expect(
      tester.widget<Text>(find.byKey(const Key('plan.stat.offHours'))).data,
      '1',
    );
    final submit = find.byKey(const Key('plan.review.submit'));
    expect(tester.widget<FilledButton>(submit).onPressed, isNull);

    await tester.enterText(reasonFields(), 'Clinic asked for a midday slot');
    await settle(tester);
    expect(tester.widget<FilledButton>(submit).onPressed, isNotNull);

    await tapKey(tester, 'plan.review.submit');
    expect(find.byKey(const Key('plan.status.submitted')), findsOneWidget);
    expect(
      find.text(
        'Waiting for your manager. You can still edit until '
        'they decide.',
      ),
      findsOneWidget,
    );

    await tapKey(tester, 'plan.demo.approve');
    await scrollToTop(tester);
    expect(find.byKey(const Key('plan.status.approved')), findsOneWidget);
    expect(
      find.byKey(const Key('plan.edit')),
      findsNothing,
      reason: 'an approved plan is locked',
    );
    await closeApp(tester);
  });

  testWidgets('a plan built offline stays on the phone and is sent later', (
    tester,
  ) async {
    await openPlan(tester);
    world.offline = true;

    await tapKey(tester, 'plan.fromScratch');
    await tapKey(tester, 'plan.editor.add');
    await tapKey(tester, 'plan.pick.doc-hany');
    expect(find.byKey(const Key('plan.visit.0.0')), findsOneWidget);
    await tester.pageBack();
    await settle(tester);
    expect(find.byKey(const Key('plan.status.draft')), findsOneWidget);

    await tapKey(tester, 'plan.submit');
    await tapKey(tester, 'plan.review.submit');
    expect(
      find.text('Submitted. It will be sent when you have a connection.'),
      findsOneWidget,
    );

    world.offline = false;
    world.sync.syncNow().ignore();
    await settle(tester);
    expect(find.byKey(const Key('plan.status.submitted')), findsOneWidget);
    expect(
      find.text('Submitted. It will be sent when you have a connection.'),
      findsNothing,
    );
    await closeApp(tester);
  });

  testWidgets('a plan sent back shows the reason and can be submitted again', (
    tester,
  ) async {
    await openPlan(tester);
    await tapKey(tester, 'plan.fromScratch');
    await tapKey(tester, 'plan.editor.add');
    await tapKey(tester, 'plan.pick.doc-omar');
    await tapKey(tester, 'plan.editor.review');
    await tapKey(tester, 'plan.review.submit');

    await tapKey(tester, 'plan.demo.reject');
    await scrollToTop(tester);
    expect(find.byKey(const Key('plan.status.rejected')), findsOneWidget);
    expect(
      find.text('Please move one evening visit to the morning.'),
      findsOneWidget,
    );

    await tapKey(tester, 'plan.edit');
    await tester.pageBack();
    await settle(tester);
    expect(find.text('Submit again'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('route options offline explain that they need a connection', (
    tester,
  ) async {
    await openPlan(tester);
    world.offline = true;
    await tapKey(tester, 'plan.autoOptions');
    expect(find.byKey(const Key('plan.options.error')), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('route options come shortest first', (tester) async {
    await openPlan(tester);
    await tapKey(tester, 'plan.autoOptions');
    expect(find.byKey(const Key('plan.option.shortest')), findsOneWidget);
    final first = tester.getTopLeft(find.byKey(const Key('plan.option.opt-2')));
    final second = tester.getTopLeft(
      find.byKey(const Key('plan.option.opt-1')),
    );
    expect(first.dy, lessThan(second.dy), reason: '79 km before 86 km');
    await closeApp(tester);
  });

  testWidgets('copy week turns this week into next week\'s draft, offline', (
    tester,
  ) async {
    await openPlan(tester);
    world.offline = true;
    await tapKey(tester, 'plan.copyWeek');
    await tester.pageBack();
    await settle(tester);
    expect(find.byKey(const Key('plan.status.draft')), findsOneWidget);
    // This week's demo plan: 26 visits, one outside the allowed hours.
    expect(
      tester.widget<Text>(find.byKey(const Key('plan.stat.visits'))).data,
      '26',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('plan.stat.offHours'))).data,
      '1',
    );
    expect(
      world.sync.state.operations,
      isEmpty,
      reason: 'a copy is a draft on the phone until it is submitted',
    );
    await closeApp(tester);
  });

  testWidgets('the week tabs show last, this and next week', (tester) async {
    await openPlan(tester);
    // Opens on next week, which has no plan yet.
    expect(find.byKey(const Key('plan.empty')), findsOneWidget);
    expect(find.byKey(const Key('plan.tabs')), findsOneWidget);

    await tapKey(tester, 'plan.tab.last');
    expect(find.byKey(const Key('plan.empty')), findsNothing);
    expect(
      find.text('Closed · 25 of 26 visits done, 1 missed with a reason'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('plan.stat.visits')), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('plan.stat.visits'))).data,
      '26',
    );
    await tapKey(tester, 'plan.week.last.day.1');
    expect(find.byKey(const Key('plan.sheet')), findsOneWidget);
    expect(find.byKey(const Key('plan.sheet.visit.0.done')), findsOneWidget);
    expect(find.byKey(const Key('plan.sheet.visit.5.missed')), findsOneWidget);
    expect(
      find.textContaining('Clinic closed for a conference'),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('plan.sheet.edit')),
      findsNothing,
      reason: 'past weeks are read-only',
    );
    tester.state<NavigatorState>(find.byType(Navigator).last).pop();
    await settle(tester);

    await scrollToTop(tester);
    await tapKey(tester, 'plan.tab.this');
    expect(find.byKey(const Key('plan.week.this.banner')), findsOneWidget);
    await tapKey(tester, 'plan.week.this.day.0');
    expect(find.text('Dr. Salma Nabil'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('a day of next week opens its sheet with Edit day', (
    tester,
  ) async {
    await openPlan(tester);
    await tapKey(tester, 'plan.autoOptions');
    await tapKey(tester, 'plan.option.use');
    tester.state<NavigatorState>(find.byType(Navigator).last).pop();
    await settle(tester);
    expect(find.byKey(const Key('plan.status.draft')), findsOneWidget);
    expect(find.byKey(const Key('plan.stat.km')), findsOneWidget);

    await tapKey(tester, 'plan.day.2');
    expect(find.byKey(const Key('plan.sheet')), findsOneWidget);
    expect(find.byKey(const Key('plan.sheet.visit.0.done')), findsNothing);
    await tapKey(tester, 'plan.sheet.edit');
    expect(find.byKey(const Key('plan.editor.review')), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('the manager changes the plan: the rep sees what changed', (
    tester,
  ) async {
    await openPlan(tester);
    await tapKey(tester, 'plan.autoOptions');
    await tapKey(tester, 'plan.option.use');
    await tapKey(tester, 'plan.editor.review');
    await tester.enterText(reasonFields(), 'Clinic asked for a midday slot');
    await settle(tester);
    await tapKey(tester, 'plan.review.submit');

    await tapKey(tester, 'plan.demo.edit');
    await scrollToTop(tester);
    expect(find.byKey(const Key('plan.managerEdit')), findsOneWidget);
    expect(find.byKey(const Key('plan.status.approved')), findsOneWidget);
    expect(find.text('Dr. Dalia asked for a visit this week.'), findsOneWidget);
    expect(
      find.textContaining('Dr. Dalia Fathy · Removed (was 19:00)'),
      findsOneWidget,
    );
    expect(
      find.textContaining('Dr. Omar Khalil · Moved from 10:10 to 11:10'),
      findsOneWidget,
    );
    expect(
      find.textContaining('Dr. Dalia Fathy · Added at 20:00'),
      findsOneWidget,
    );

    await tapKey(tester, 'plan.managerEdit.dismiss');
    expect(find.byKey(const Key('plan.managerEdit')), findsNothing);
    await closeApp(tester);
  });

  testWidgets('the week tabs in Arabic are right-to-left', (tester) async {
    await openPlan(tester, locale: const Locale('ar'));
    expect(find.text('انسخ هذا الأسبوع'), findsOneWidget);
    final tabs = find.byKey(const Key('plan.tabs'));
    expect(directionOf(tester, tabs), TextDirection.rtl);
    expect(find.text('الأسبوع الماضي'), findsOneWidget);
    // Last week sits on the right in Arabic.
    expect(
      tester.getCenter(find.byKey(const Key('plan.tab.last'))).dx,
      greaterThan(tester.getCenter(find.byKey(const Key('plan.tab.next'))).dx),
    );
    await tapKey(tester, 'plan.tab.this');
    expect(
      find.text('معتمدة من مديرك ومقفلة؛ أضف زيارات غير مخططة من اليوم.'),
      findsOneWidget,
    );
    await closeApp(tester);
  });

  testWidgets('the plan in Arabic is right-to-left with Arabic names', (
    tester,
  ) async {
    await openPlan(tester, locale: const Locale('ar'));
    final empty = find.byKey(const Key('plan.empty'));
    expect(directionOf(tester, empty), TextDirection.rtl);

    await tapKey(tester, 'plan.fromScratch');
    await tapKey(tester, 'plan.editor.add');
    await tapKey(tester, 'plan.pick.doc-hany');
    expect(find.text('د. هاني فوزي'), findsOneWidget);
    expect(find.text('مسموح 11:00–13:00'), findsOneWidget);
    await closeApp(tester);
  });
}
