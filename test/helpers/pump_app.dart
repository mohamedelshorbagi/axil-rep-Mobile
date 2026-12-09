import 'package:axil_rep_mobile/app.dart';
import 'package:axil_rep_mobile/core/config/branding_cubit.dart';
import 'package:axil_rep_mobile/core/sync/sync_cubit.dart';
import 'package:axil_rep_mobile/features/auth/bloc/auth_cubit.dart';
import 'package:axil_rep_mobile/features/plan/data/plan_repository.dart';
import 'package:axil_rep_mobile/features/deliveries/sales_services.dart';
import 'package:axil_rep_mobile/features/visits/visit_services.dart';
import 'package:axil_rep_mobile/features/work/work_services.dart';
import 'package:axil_rep_mobile/features/notifications/data/notification_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

/// Pumps the real app with [cubit] in [locale] (null follows the device and
/// the language picked in More) and waits for it to settle. Returns the sync
/// cubit in use ([sync], or one against an accepting BE).
Future<SyncCubit> pumpFieldApp(
  WidgetTester tester,
  AuthCubit cubit, {
  Locale? locale = const Locale('en'),
  SyncCubit? sync,
  BrandingCubit? branding,
  PlanRepository? plan,
  VisitServices? visits,
  SalesServices? sales,
  WorkServices? work,
  NotificationRepository? notifications,
  bool demoTools = false,
}) async {
  final syncCubit = sync ?? testSyncCubit(cubit);
  await tester.pumpWidget(
    FieldApp(
      authCubit: cubit,
      syncCubit: syncCubit,
      brandingCubit: branding,
      planRepository: plan,
      visits: visits,
      sales: sales,
      work: work,
      notifications: notifications,
      locale: locale,
      showMockBanner: demoTools,
    ),
  );
  await tester.pumpAndSettle();
  return syncCubit;
}

TextDirection directionOf(WidgetTester tester, Finder finder) =>
    Directionality.of(tester.element(finder.first));
