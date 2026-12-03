import 'package:axil_rep_mobile/app.dart';
import 'package:axil_rep_mobile/features/auth/bloc/auth_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Pumps the real app with [cubit] in [locale] and waits for it to settle.
Future<void> pumpFieldApp(
  WidgetTester tester,
  AuthCubit cubit, {
  Locale locale = const Locale('en'),
}) async {
  await tester.pumpWidget(FieldApp(authCubit: cubit, locale: locale));
  await tester.pumpAndSettle();
}

TextDirection directionOf(WidgetTester tester, Finder finder) =>
    Directionality.of(tester.element(finder.first));
