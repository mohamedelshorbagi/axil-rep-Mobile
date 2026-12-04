part of 'mock_backend.dart';

// Sales rep side of the mock (AXILR-107). PROPOSED contract
// (docs/INTEGRATION.md) until axil-rep-BE AXILR-69 defines the delivery
// service.

/// Invented customer pharmacies around the demo spot (30.0590, 31.3300):
/// El-Shifa is inside the 50 m zone, the others outside it. Names, people
/// and phone numbers are made up.
Map<String, Map<String, Object?>> _demoPharmacies(DateTime today) {
  String day(int ago) =>
      _isoDay(DateTime(today.year, today.month, today.day - ago));
  List<Map<String, Object?>> stock(int ago, List<(String, int)> lines) => [
    for (final (p, q) in lines) {'productId': p, 'qty': q, 'updated': day(ago)},
  ];
  return {
    'ph-shifa': {
      'name': {'en': 'El-Shifa Pharmacy', 'ar': 'صيدلية الشفاء'},
      'area': {'en': 'Nasr City', 'ar': 'مدينة نصر'},
      'address': {
        'en': 'Abbas El Akkad St, Nasr City',
        'ar': 'ش عباس العقاد، مدينة نصر',
      },
      'lat': 30.0592,
      'lng': 31.3302,
      'contact': 'Dr. Ahmed Mansour',
      'phone': '0100 000 0101',
      'bestTime': {
        'en': 'Phone call, 12:00–15:00',
        'ar': 'مكالمة، 12:00–15:00',
      },
      'stock': stock(1, [('cardiora', 14), ('airvent', 3), ('gastrimed', 9)]),
      'lastVisit': day(4),
    },
    'ph-nour': {
      'name': {'en': 'Al-Nour Pharmacy', 'ar': 'صيدلية النور'},
      'area': {'en': 'Nasr City', 'ar': 'مدينة نصر'},
      'address': {
        'en': 'Makram Ebeid St, Nasr City',
        'ar': 'ش مكرم عبيد، مدينة نصر',
      },
      'lat': 30.0601,
      'lng': 31.3309,
      'contact': 'Dr. Mariam Saleh',
      'phone': '0100 000 0102',
      'stock': stock(3, [('glucanet', 6), ('lipovan', 0)]),
      'lastVisit': day(5),
    },
    'ph-misr': {
      'name': {'en': 'Misr Pharmacy', 'ar': 'صيدلية مصر'},
      'area': {'en': 'Heliopolis', 'ar': 'مصر الجديدة'},
      'address': {
        'en': 'El Thawra St, Heliopolis',
        'ar': 'ش الثورة، مصر الجديدة',
      },
      'lat': 30.0890,
      'lng': 31.3240,
      'phone': '0100 000 0103',
      'stock': stock(0, [('cardiora', 22), ('glucxr', 11)]),
      'lastVisit': day(2),
    },
    'ph-hikma': {
      'name': {'en': 'Al-Hikma Pharmacy', 'ar': 'صيدلية الحكمة'},
      'area': {'en': 'Nasr City', 'ar': 'مدينة نصر'},
      'address': {
        'en': 'Youssef Abbas St, Nasr City',
        'ar': 'ش يوسف عباس، مدينة نصر',
      },
      'lat': 30.0575,
      'lng': 31.3285,
      'contact': 'Dr. Karim Fathy',
      'stock': stock(0, [('airvent', 18)]),
      'lastVisit': day(12),
    },
  };
}

extension on MockBackend {
  /// Pharmacies and today's deliveries for the first pull.
  void _seedSales() {
    final now = _clock();
    for (final e in _demoPharmacies(now).entries) {
      _changes.add({
        'entity': 'pharmacy',
        'id': e.key,
        'deleted': false,
        'data': e.value,
      });
    }
    final today = _isoDay(now);
    Map<String, Object?> delivery(
      String pharmacy,
      String status,
      List<(String, int)> lines,
      num total,
      String pay, {
      String? deliveredAt,
    }) => {
      'pharmacyId': pharmacy,
      'day': today,
      'status': status,
      'lines': [
        for (final (p, q) in lines) {'productId': p, 'qty': q},
      ],
      'total': total,
      'pay': pay,
      'deliveredAt': ?deliveredAt,
    };
    final deliveries = {
      '10479': delivery(
        'ph-shifa',
        'ontheway',
        [('cardiora', 20), ('airvent', 6)],
        6240.5,
        'cash',
      ),
      '10482': delivery(
        'ph-nour',
        'preparing',
        [('glucanet', 10), ('lipovan', 12)],
        4180,
        'credit',
      ),
      '10471': delivery(
        'ph-misr',
        'delivered',
        [('glucxr', 8)],
        2950,
        'cash',
        deliveredAt: DateTime(
          now.year,
          now.month,
          now.day,
          9,
          40,
        ).toUtc().toIso8601String(),
      ),
    };
    for (final e in deliveries.entries) {
      _changes.add({
        'entity': 'delivery',
        'id': e.key,
        'deleted': false,
        'data': e.value,
      });
    }
  }

  /// The latest version of a record, or null.
  Map<String, Object?>? _latest(String entity, Object? id) {
    for (final c in _changes.reversed) {
      if (c['entity'] == entity && c['id'] == id) return c;
    }
    return null;
  }

  Map<String, Object?>? _updated(
    String entity,
    Object? id,
    Map<String, Object?> Function(Map<String, Object?> data) change,
  ) {
    final latest = _latest(entity, id);
    if (latest == null) return null;
    return {...latest, 'data': change(latest['data']! as Map<String, Object?>)};
  }

  /// Applies a sales rep operation; null for other kinds.
  Map<String, Object?>? _salesChange(String kind, Map<String, Object?> p) =>
      switch (kind) {
        'delivery.start' => _updated(
          'delivery',
          p['id'],
          (d) => {...d, 'status': 'ontheway'},
        ),
        'delivery.checkin' => _updated(
          'delivery',
          p['id'],
          (d) => {
            ...d,
            'checkIn': {
              for (final e in p.entries)
                if (e.key != 'id' && e.key != 'pharmacyId') e.key: e.value,
            },
          },
        ),
        // The photo is stored by the BE; the record only says there is one.
        'delivery.proof' => _updated(
          'delivery',
          p['id'],
          (d) => {
            ...d,
            'status': 'delivered',
            'deliveredAt': p['deliveredAt'],
            'hasPhoto': true,
          },
        ),
        'pharmacy_visit.checkin' => {
          'entity': 'pharmacy_visit',
          'id': p['id'],
          'deleted': false,
          'data': p,
        },
        'pharmacy_visit.report' => _updated(
          'pharmacy_visit',
          p['id'],
          (d) => {...d, ...p},
        ),
        _ => null,
      };
}
