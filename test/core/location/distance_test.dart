import 'package:axil_rep_mobile/core/config/company_config.dart';
import 'package:axil_rep_mobile/core/location/location_service.dart';
import 'package:axil_rep_mobile/core/networking/mock/mock_backend.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the same point is 0 m away', () {
    expect(distanceMeters(30.0590, 31.33, 30.0590, 31.33), 0);
  });

  test('one degree of latitude is about 111 km', () {
    expect(distanceMeters(30, 31, 31, 31), closeTo(111195, 50));
  });

  test('distance is symmetric and works across the equator', () {
    final a = distanceMeters(-0.5, 10, 0.5, 10);
    final b = distanceMeters(0.5, 10, -0.5, 10);
    expect(a, closeTo(111195, 50));
    expect(a, b);
  });

  test('the demo doctors sit inside or far outside the 200 m zone', () {
    double from(String id) {
      final a = MockBackend.demoAccounts[id]!;
      return distanceMeters(
        DemoLocationService.demoLat,
        DemoLocationService.demoLng,
        (a['lat']! as num).toDouble(),
        (a['lng']! as num).toDouble(),
      );
    }

    expect(from('doc-hany'), closeTo(45, 5));
    expect(from('doc-salma'), lessThan(200));
    expect(from('doc-tamer'), greaterThan(3000));
  });

  test('the check-in zone comes from the company config', () {
    expect(CompanyConfig.neutral.visitRadiusM, 200);
    expect(
      CompanyConfig.fromJson({
        'rules': {'visitCheckInRadiusM': 150},
      }).visitRadiusM,
      150,
    );
    expect(
      CompanyConfig.fromJson({
        'rules': {'visitCheckInRadiusM': -5},
      }).visitRadiusM,
      200,
    );
    expect(CompanyConfig.fromJson({}).visitRadiusM, 200);
  });
}
