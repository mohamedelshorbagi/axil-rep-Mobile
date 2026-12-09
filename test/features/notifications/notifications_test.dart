import 'dart:async';
import 'dart:convert';

import 'package:axil_rep_mobile/core/i18n/generated/app_localizations_en.dart';
import 'package:axil_rep_mobile/core/push/push_service.dart';
import 'package:axil_rep_mobile/features/deliveries/sales_services.dart';
import 'package:axil_rep_mobile/features/deliveries/view/deliveries_tab.dart';
import 'package:axil_rep_mobile/features/doctors/data/doctor_repository.dart';
import 'package:axil_rep_mobile/features/doctors/view/past_visit_screen.dart';
import 'package:axil_rep_mobile/features/notifications/data/notification_models.dart';
import 'package:axil_rep_mobile/features/notifications/data/notification_repository.dart';
import 'package:axil_rep_mobile/features/notifications/view/notifications_screen.dart';
import 'package:axil_rep_mobile/features/visits/visit_services.dart';
import 'package:axil_rep_mobile/features/work/data/work_repository.dart';
import 'package:axil_rep_mobile/features/work/view/expenses_screen.dart';
import 'package:axil_rep_mobile/features/work/work_services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fakes.dart';
import '../../helpers/mock_world.dart';
import '../../helpers/pump_app.dart';

/// A push channel the test drives.
class FakePushService implements PushService {
  FakePushService({this.allowed = true});

  final bool allowed;
  final registered = StreamController<String>.broadcast();
  final pushed = StreamController<PushEvent>.broadcast();
  int asked = 0;

  @override
  Future<bool> register() async {
    asked++;
    if (allowed) registered.add('push-id-1');
    return allowed;
  }

  @override
  Stream<String> get registrations => registered.stream;

  @override
  Stream<PushEvent> get events => pushed.stream;
}

/// AXILR-121: push registration, the notification inbox with read state
/// and badges (F-03), and opening what a notification is about.
void main() {
  group('models', () {
    AppNotification n(
      String id,
      String at, {
      String? role,
      bool read = false,
    }) => AppNotification.fromJson(id, {
      'title': {'en': 'T $id', 'ar': 'ع $id'},
      'at': at,
      'role': ?role,
      'read': read,
    })!;

    test('a notification needs a title and a time; bad links are dropped', () {
      expect(
        AppNotification.fromJson('x', {'at': '2026-12-09T08:00:00Z'}),
        isNull,
      );
      expect(
        AppNotification.fromJson('x', {
          'title': {'en': 'A'},
          'at': 'yesterday',
        }),
        isNull,
      );
      final full = AppNotification.fromJson('x', {
        'title': {'en': 'Approved', 'ar': 'معتمد'},
        'body': {'en': 'Body'},
        'at': '2026-12-09T08:00:00Z',
        'tone': 'good',
        'link': {'type': 'visit', 'id': 'v1', 'doctorId': 'd1'},
      })!;
      expect(full.title(const Locale('ar')), 'معتمد');
      expect(full.body(const Locale('ar')), 'Body', reason: 'English fallback');
      expect(full.tone, NotificationTone.good);
      expect(full.link?.target, NotificationTarget.visit);
      expect(full.read, isFalse);
      expect(NotificationLink.fromJson({'type': 'visit', 'id': 'v1'}), isNull);
      expect(NotificationLink.fromJson({'type': 'spaceship'}), isNull);
      expect(
        NotificationLink.fromJson({'type': 'returns'})?.target,
        NotificationTarget.returns,
      );
    });

    test('the inbox keeps the role, marks reads made here, newest first', () {
      final list = AppNotification.inbox(
        [
          n('a', '2026-12-09T08:00:00Z', role: 'medical_rep'),
          n('b', '2026-12-09T09:00:00Z'),
          n('c', '2026-12-09T10:00:00Z', role: 'sales_rep'),
          n('d', '2026-12-08T10:00:00Z', role: 'medical_rep'),
        ],
        {'a'},
        'medical_rep',
      );
      expect([for (final x in list) x.id], ['b', 'a', 'd']);
      expect([for (final x in list) x.read], [false, true, false]);
    });

    test('the age reads minutes, hours, yesterday, then the date', () async {
      await initializeDateFormatting('en');
      final l10n = AppLocalizationsEn();
      const en = Locale('en');
      final now = DateTime(2026, 12, 9, 15);
      String age(DateTime at) => notificationAge(l10n, en, at, now);
      expect(age(now.subtract(const Duration(seconds: 20))), 'Just now');
      expect(age(now.subtract(const Duration(minutes: 25))), '25 min ago');
      expect(age(DateTime(2026, 12, 9, 9)), '6 h ago');
      expect(age(DateTime(2026, 12, 8, 22)), 'Yesterday');
      expect(age(DateTime(2026, 12, 2, 10)), 'Dec 2');
    });
  });

  group('app', () {
    late MockWorld world;
    late FakePushService push;

    setUp(() {
      world = MockWorld();
      push = FakePushService();
    });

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
      await tester.ensureVisible(target);
      await tester.pump();
      await tester.tap(target);
      await settle(tester);
    }

    NotificationRepository notifications() =>
        NotificationRepository(db: world.db, sync: world.sync, push: push);

    Future<void> open(
      WidgetTester tester, {
      String role = 'medical',
      Locale locale = const Locale('en'),
      bool offline = false,
    }) async {
      await world.signIn(role);
      world.offline = offline;
      await pumpFieldApp(
        tester,
        world.auth,
        sync: world.sync,
        visits: VisitServices(
          repository: world.visits,
          location: FakeLocationService(),
          recorder: FakeVoiceRecorder.new,
          doctors: DoctorRepository(db: world.db, sync: world.sync),
        ),
        sales: SalesServices(
          repository: world.sales,
          location: FakeLocationService(),
          camera: FakePhotoCapture(),
        ),
        work: WorkServices(
          repository: WorkRepository(db: world.db, sync: world.sync),
          camera: FakePhotoCapture(),
        ),
        notifications: notifications(),
        locale: locale,
      );
      await settle(tester);
    }

    List<(String, Map<String, Object?>)> queued() => [
      for (final op in world.sync.state.operations)
        (op.kind, jsonDecode(op.payload) as Map<String, Object?>),
    ];

    String badge(WidgetTester tester) {
      final b = tester.widget<Badge>(
        find.byKey(const Key('notifications.badge')),
      );
      return b.isLabelVisible ? (b.label! as Text).data! : '';
    }

    Future<void> back(WidgetTester tester) async {
      tester.state<NavigatorState>(find.byType(Navigator).last).pop();
      await settle(tester);
    }

    Future<void> closeApp(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(world.db.close);
    }

    testWidgets('signing in registers this phone for push once', (
      tester,
    ) async {
      await open(tester, offline: true);
      expect(push.asked, 1);
      final (kind, payload) = queued().single;
      expect(kind, NotificationRepository.registerKind);
      expect(payload['pushId'], 'push-id-1');
      expect(payload['platform'], isNotNull);
      // A new push id is sent again.
      push.registered.add('push-id-2');
      await settle(tester);
      expect(queued().last.$2['pushId'], 'push-id-2');
      world.offline = false;
      world.sync.syncNow().ignore();
      await settle(tester);
      expect(queued(), isEmpty);
      await closeApp(tester);
    });

    testWidgets('a refused permission sends no push id; the inbox still '
        'fills from sync', (tester) async {
      push = FakePushService(allowed: false);
      await open(tester);
      expect(push.asked, 1);
      expect(queued(), isEmpty);
      expect(badge(tester), '3');
      await closeApp(tester);
    });

    testWidgets('the inbox shows unread ones; reading one offline clears '
        'its mark and opens what it is about', (tester) async {
      await open(tester);
      world.offline = true;
      expect(badge(tester), '3');
      await tapKey(tester, 'shell.tab.more');
      expect(
        tester
            .widget<Text>(find.byKey(const Key('more.notifications.unread')))
            .data,
        '3 unread',
      );
      await tapKey(tester, 'notifications.bell');
      expect(find.text('Notifications'), findsWidgets);
      expect(find.text('3 unread'), findsOne);
      final ids = [
        for (final e in tester.widgetList<Widget>(
          find.byWidgetPredicate(
            (w) =>
                w.key is ValueKey<String> &&
                RegExp(r'^notifications\.item\.[^.]+$')
                    .hasMatch((w.key! as ValueKey<String>).value),
          ),
        ))
          (e.key! as ValueKey<String>).value.split('.').last,
      ];
      expect(ids, ['n-visit', 'n-plan', 'n-expense', 'n-joint']);
      expect(find.text('Return R-2199 approved'), findsNothing);
      expect(
        find.byKey(const Key('notifications.item.n-joint.unread')),
        findsNothing,
      );

      await tapKey(tester, 'notifications.item.n-expense');
      expect(find.byType(ExpensesScreen), findsOne);
      final (kind, payload) = queued().single;
      expect(kind, NotificationRepository.readKind);
      expect(payload['ids'], ['n-expense']);
      await back(tester);
      expect(
        find.byKey(const Key('notifications.item.n-expense.unread')),
        findsNothing,
      );
      expect(find.text('2 unread'), findsOne);

      await tapKey(tester, 'notifications.item.n-visit');
      expect(find.byType(PastVisitScreen), findsOne);
      expect(find.textContaining('Hany Fawzy'), findsWidgets);
      await back(tester);

      await tapKey(tester, 'notifications.readAll');
      expect(find.byKey(const Key('notifications.readAll')), findsNothing);
      expect(queued().last.$2['ids'], ['n-plan']);

      world.offline = false;
      world.sync.syncNow().ignore();
      await settle(tester);
      expect(queued(), isEmpty);
      await back(tester);
      expect(badge(tester), '', reason: 'the server now has them read');
      await closeApp(tester);
    });

    testWidgets("the sales rep's notification opens the Deliveries tab", (
      tester,
    ) async {
      await open(tester, role: 'sales');
      expect(badge(tester), '2');
      await tapKey(tester, 'notifications.bell');
      expect(find.text('2 orders ready for you to deliver'), findsOne);
      expect(find.text('Your weekly plan was approved'), findsNothing);
      await tapKey(tester, 'notifications.item.n-ready');
      expect(find.byType(NotificationsScreen), findsNothing);
      expect(find.byType(DeliveriesTab), findsOne);
      expect(badge(tester), '1');
      await closeApp(tester);
    });

    testWidgets('a tapped push opens the inbox', (tester) async {
      await open(tester);
      expect(find.byType(NotificationsScreen), findsNothing);
      push.pushed.add(const PushOpened());
      await settle(tester);
      expect(find.byType(NotificationsScreen), findsOne);
      await closeApp(tester);
    });

    testWidgets('the inbox in Arabic is right-to-left', (tester) async {
      await open(tester, locale: const Locale('ar'));
      await tapKey(tester, 'notifications.bell');
      expect(find.text('الإشعارات'), findsWidgets);
      expect(find.text('تم اعتماد خطتك الأسبوعية'), findsOne);
      expect(
        directionOf(tester, find.text('تم اعتماد خطتك الأسبوعية')),
        TextDirection.rtl,
      );
      expect(find.text('3 إشعارات غير مقروءة'), findsOne);
      await closeApp(tester);
    });
  });
}
