import 'package:axil_rep_mobile/core/auth/field_role.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('maps BE role codes to field roles, medical first', () {
    expect(FieldRole.fromRoleCodes(['sales_rep', 'admin', 'medical_rep']), [
      FieldRole.medical,
      FieldRole.sales,
    ]);
    expect(FieldRole.fromRoleCodes(['district_manager']), isEmpty);
  });

  test('fromCode rejects unknown codes', () {
    expect(FieldRole.fromCode('sales_rep'), FieldRole.sales);
    expect(FieldRole.fromCode('admin'), isNull);
    expect(FieldRole.fromCode(null), isNull);
  });
}
