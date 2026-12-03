import 'package:axil_rep_mobile/app.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('starts in English with left-to-right layout', (tester) async {
    await tester.pumpWidget(const FieldApp(locale: Locale('en')));
    await tester.pumpAndSettle();

    expect(find.text('Loading…'), findsOneWidget);
    final context = tester.element(find.text('Loading…'));
    expect(Directionality.of(context), TextDirection.ltr);
  });

  testWidgets('starts in Arabic with right-to-left layout', (tester) async {
    await tester.pumpWidget(const FieldApp(locale: Locale('ar')));
    await tester.pumpAndSettle();

    expect(find.text('جارٍ التحميل…'), findsOneWidget);
    final context = tester.element(find.text('جارٍ التحميل…'));
    expect(Directionality.of(context), TextDirection.rtl);
  });
}
