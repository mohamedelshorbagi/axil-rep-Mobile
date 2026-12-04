part of 'mock_backend.dart';

// Weekly plan side of the mock (AXILR-109). PROPOSED contract
// (docs/INTEGRATION.md) until axil-rep-BE defines the weekly plan service.

Map<String, Object?> _account(
  String en,
  String ar,
  String specEn,
  String specAr,
  String cls,
  String from,
  String to, {
  bool pharmacy = false,
}) => {
  'type': pharmacy ? 'pharmacy' : 'doctor',
  'name': {'en': en, 'ar': ar},
  'specialty': {'en': specEn, 'ar': specAr},
  'class': cls,
  'window': {'from': from, 'to': to},
};

/// All names invented.
final Map<String, Map<String, Object?>> _demoAccounts = {
  'doc-hany': _account(
    'Dr. Hany Fawzy',
    'د. هاني فوزي',
    'Cardiology',
    'قلب',
    'A',
    '11:00',
    '13:00',
  ),
  'doc-salma': _account(
    'Dr. Salma Nabil',
    'د. سلمى نبيل',
    'Internal medicine',
    'باطنة',
    'A',
    '10:00',
    '12:00',
  ),
  'doc-omar': _account(
    'Dr. Omar Khalil',
    'د. عمر خليل',
    'Endocrinology',
    'غدد صماء',
    'A',
    '10:00',
    '13:00',
  ),
  'doc-rana': _account(
    'Dr. Rana El-Masry',
    'د. رنا المصري',
    'Cardiology',
    'قلب',
    'B',
    '12:00',
    '14:00',
  ),
  'doc-tamer': _account(
    'Dr. Tamer Youssef',
    'د. تامر يوسف',
    'Gastroenterology',
    'جهاز هضمي',
    'A',
    '18:00',
    '21:00',
  ),
  'doc-nevine': _account(
    'Dr. Nevine Aziz',
    'د. نيفين عزيز',
    'Chest',
    'صدر',
    'B',
    '18:00',
    '20:00',
  ),
  'doc-wael': _account(
    'Dr. Wael Samir',
    'د. وائل سمير',
    'Neurology',
    'مخ وأعصاب',
    'A',
    '18:00',
    '20:00',
  ),
  'doc-dalia': _account(
    'Dr. Dalia Fathy',
    'د. داليا فتحي',
    'Internal medicine',
    'باطنة',
    'B',
    '19:00',
    '21:00',
  ),
  'ph-hayah': _account(
    'Al-Hayah Pharmacy',
    'صيدلية الحياة',
    'Linked pharmacy',
    'صيدلية مرتبطة',
    '',
    '10:00',
    '23:00',
    pharmacy: true,
  ),
};

extension on MockBackend {
  /// What the pull returns for an applied operation. A submitted plan is
  /// stored under its week, so the rep sees its status after the next pull.
  Map<String, Object?> _changeFor(
    String clientId,
    String kind,
    Map<String, Object?> payload,
  ) {
    if (kind == 'plan.submit' && payload['weekStart'] is String) {
      return {
        'entity': 'plan',
        'id': payload['weekStart'],
        'deleted': false,
        'data': {...payload, 'status': 'submitted'},
      };
    }
    return {
      'entity': kind.split('.').first,
      'id': clientId,
      'deleted': false,
      'data': payload,
    };
  }

  /// Two routes for the week: fewest km, and fewer evening visits.
  http.Response _planOptions(http.Request request) {
    final week = DateTime.tryParse(request.url.queryParameters['week'] ?? '');
    if (week == null) return MockBackend._problem(400, 'Bad request');
    const morning = [
      [
        ['10:00', 'doc-salma'],
        ['10:50', 'doc-omar'],
        ['11:40', 'doc-hany'],
        ['12:30', 'ph-hayah'],
        ['13:10', 'doc-rana'],
      ],
      [
        ['10:10', 'doc-omar'],
        ['11:00', 'doc-hany'],
        ['12:10', 'doc-rana'],
      ],
      [
        ['10:00', 'doc-salma'],
        ['11:00', 'doc-hany'],
        ['12:40', 'doc-rana'],
        // Outside Dr. Nevine's hours, to show the off-hours flag.
        ['13:40', 'doc-nevine'],
      ],
      [
        ['10:20', 'doc-salma'],
        ['11:20', 'doc-hany'],
        ['12:20', 'ph-hayah'],
      ],
      [
        ['10:00', 'doc-omar'],
        ['10:50', 'doc-salma'],
        ['11:40', 'doc-hany'],
      ],
    ];
    const evening = [
      [
        ['19:00', 'doc-dalia'],
      ],
      [
        ['18:00', 'doc-tamer'],
        ['18:50', 'doc-wael'],
        ['19:40', 'doc-nevine'],
      ],
      [
        ['18:20', 'doc-wael'],
        ['19:10', 'doc-dalia'],
      ],
      [
        ['18:00', 'doc-tamer'],
        ['18:50', 'doc-nevine'],
      ],
      [
        ['18:10', 'doc-tamer'],
        ['19:00', 'doc-dalia'],
        ['19:50', 'doc-wael'],
      ],
    ];
    Map<String, Object?> plan({required bool evenings}) => {
      'weekStart': _iso(week),
      'days': [
        for (var i = 0; i < 5; i++)
          {
            'date': _iso(week.add(Duration(days: i))),
            'type': 'field',
            'visits': [
              for (final v in [
                ...morning[i],
                if (evenings || i < 4) ...evening[i],
              ])
                {'accountId': v[1], 'time': v[0]},
            ],
          },
      ],
    };
    return MockBackend._json({
      'options': [
        {
          'id': 'opt-1',
          'km': 86,
          'hours': 37.5,
          'note': {
            'en': 'Fewest km. Class A doctors at least twice.',
            'ar': 'أقل مسافة. أطباء الفئة A مرتين على الأقل.',
          },
          'plan': plan(evenings: true),
        },
        {
          'id': 'opt-2',
          'km': 79,
          'hours': 34,
          'note': {
            'en': 'Fewer evening visits. Thursday ends early.',
            'ar': 'زيارات مسائية أقل. ينتهي الخميس مبكرًا.',
          },
          'plan': plan(evenings: false),
        },
      ],
    });
  }

  /// Demo only: the district manager approves or sends back the plan.
  http.Response _decidePlan(http.Request request) {
    final body = MockBackend._body(request);
    final week = body['weekStart'];
    final approve = body['decision'] == 'approve';
    final latest = _changes.lastWhere(
      (c) => c['entity'] == 'plan' && c['id'] == week,
      orElse: () => const {},
    );
    if (latest.isEmpty) return MockBackend._problem(404, 'No plan');
    _changes.add({
      ...latest,
      'data': {
        ...(latest['data']! as Map<String, Object?>),
        'status': approve ? 'approved' : 'rejected',
        'reason': approve ? null : body['reason'] ?? 'Please review the plan.',
      },
    });
    return http.Response('', 204);
  }

  static String _iso(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
