import 'package:axil_rep_mobile/app.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('app launches on a device', (tester) async {
    await tester.pumpWidget(const FieldApp(locale: Locale('en')));
    await tester.pumpAndSettle();
    expect(find.text('Loading…'), findsOneWidget);
  });
}
