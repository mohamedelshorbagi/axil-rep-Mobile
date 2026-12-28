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
  'ph-nile': _account(
    'Nile Pharmacy',
    'صيدلية النيل',
    'Linked pharmacy',
    'صيدلية مرتبطة',
    '',
    '09:00',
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

  /// Two routes for the week, ordered by road distance as the BE will send
  /// them: fewer evening visits (shorter), then fewest km per visit.
  http.Response _planOptions(http.Request request) {
    final week = DateTime.tryParse(request.url.queryParameters['week'] ?? '');
    if (week == null) return MockBackend._problem(400, 'Bad request');
    return MockBackend._json({
      'options': [
        {
          'id': 'opt-2',
          'km': 79,
          'hours': 34,
          'note': {
            'en': 'Fewer evening visits. Thursday ends early.',
            'ar': 'زيارات مسائية أقل. ينتهي الخميس مبكرًا.',
          },
          'plan': _routePlan(week, evenings: false),
        },
        {
          'id': 'opt-1',
          'km': 86,
          'hours': 37.5,
          'note': {
            'en': 'Most visits. Class A doctors at least twice.',
            'ar': 'أكبر عدد من الزيارات. أطباء الفئة A مرتين على الأقل.',
          },
          'plan': _routePlan(week, evenings: true),
        },
      ],
    });
  }

  /// Approved plans for the current and the previous week, so the
  /// three-week view and copy week have something to show (G6).
  void _seedPlans() {
    final now = _clock();
    final today = DateTime.utc(now.year, now.month, now.day);
    final thisWeek = today.subtract(Duration(days: today.weekday % 7));
    for (final week in [thisWeek.subtract(const Duration(days: 7)), thisWeek]) {
      _changes.add({
        'entity': 'plan',
        'id': _iso(week),
        'deleted': false,
        'data': {
          ..._withManager(
            _withOutcomes(_routePlan(week, evenings: false), now),
          ),
          'status': 'approved',
        },
      });
    }
    // PROPOSED `core_rate` record: the rep's own figures for today.
    _changes.add({
      'entity': 'core_rate',
      'id': 'today',
      'deleted': false,
      'data': {'date': _iso(today), 'actual': 3, 'target': 5},
    });
  }

  /// The first visit of the week is a double one (PROPOSED `participants`,
  /// the names of the managers who joined).
  static Map<String, Object?> _withManager(Map<String, Object?> plan) {
    final days = (plan['days']! as List<Object?>).toList();
    if (days.firstOrNull case final Map<String, Object?> day) {
      final visits = (day['visits']! as List<Object?>).toList();
      if (visits.firstOrNull case final Map<String, Object?> visit) {
        visits[0] = {
          ...visit,
          'participants': ['District Manager'],
        };
        days[0] = {...day, 'visits': visits};
      }
    }
    return {...plan, 'days': days};
  }

  /// What happened to each visit so far (PROPOSED `state` per visit,
  /// AXILR-179): visits before [now] are done, except one missed with a
  /// reason on the second day of a week.
  static Map<String, Object?> _withOutcomes(
    Map<String, Object?> plan,
    DateTime now,
  ) {
    final minutesNow = now.hour * 60 + now.minute;
    final today = _isoDay(now);
    return {
      ...plan,
      'days': [
        for (final (i, d) in (plan['days']! as List<Object?>).indexed)
          if (d case final Map<String, Object?> day)
            {
              ...day,
              'visits': [
                for (final (j, v) in (day['visits']! as List<Object?>).indexed)
                  if (v case final Map<String, Object?> visit)
                    () {
                      final date = day['date']! as String;
                      final parts = (visit['time']! as String).split(':');
                      final at = int.parse(parts[0]) * 60 + int.parse(parts[1]);
                      final past =
                          date.compareTo(today) < 0 ||
                          (date == today && at <= minutesNow);
                      if (!past) return visit;
                      final last = j == (day['visits']! as List).length - 1;
                      if (i == 1 && last) {
                        return {
                          ...visit,
                          'state': 'missed',
                          'missedReason': 'Clinic closed for a conference',
                        };
                      }
                      return {...visit, 'state': 'done'};
                    }(),
              ],
            },
      ],
    };
  }

  /// Demo only: the district manager changes the rep's plan and approves
  /// it. One visit is removed, one moved and one added; the record lists
  /// them in `managerEdit` (PROPOSED contract, docs/INTEGRATION.md).
  http.Response _editPlan(http.Request request) {
    final week = MockBackend._body(request)['weekStart'];
    final latest = _changes.lastWhere(
      (c) => c['entity'] == 'plan' && c['id'] == week,
      orElse: () => const {},
    );
    if (latest.isEmpty) return MockBackend._problem(404, 'No plan');
    final data = latest['data']! as Map<String, Object?>;
    final days = [
      for (final d in data['days']! as List<Object?>)
        {
          ...(d! as Map<String, Object?>),
          'visits': [
            for (final v in (d as Map<String, Object?>)['visits']! as List)
              {...(v as Map<String, Object?>)},
          ],
        },
    ];
    final changes = <Map<String, Object?>>[];
    final field = [
      for (final d in days)
        if (d['type'] == 'field') d,
    ];
    // Remove the last visit of the first field day that has two or more.
    for (final d in field) {
      final visits = d['visits']! as List<Map<String, Object?>>;
      if (visits.length < 2) continue;
      final v = visits.removeLast();
      changes.add({
        'date': d['date'],
        'accountId': v['accountId'],
        'change': 'removed',
        'from': v['time'],
      });
      break;
    }
    // Move the first visit of the next field day one hour later.
    for (final d in field.skip(1)) {
      final visits = d['visits']! as List<Map<String, Object?>>;
      if (visits.isEmpty) continue;
      final v = visits.first;
      final from = v['time']! as String;
      final h = int.parse(from.split(':').first);
      final to =
          '${(h + 1).clamp(0, 23).toString().padLeft(2, '0')}:'
          '${from.split(':').last}';
      v['time'] = to;
      visits.sort(
        (a, b) => (a['time']! as String).compareTo(b['time']! as String),
      );
      changes.add({
        'date': d['date'],
        'accountId': v['accountId'],
        'change': 'moved',
        'from': from,
        'to': to,
      });
      break;
    }
    // Add Dr. Dalia Fathy in her evening hours on the last field day.
    if (field.isNotEmpty) {
      final d = field.last;
      final visits = d['visits']! as List<Map<String, Object?>>;
      if (!visits.any((v) => v['accountId'] == 'doc-dalia')) {
        visits.add({'accountId': 'doc-dalia', 'time': '20:00'});
        changes.add({
          'date': d['date'],
          'accountId': 'doc-dalia',
          'change': 'added',
          'to': '20:00',
        });
      }
    }
    _changes.add({
      ...latest,
      'data': {
        ...data,
        'days': days,
        'status': 'approved',
        'reason': null,
        'managerEdit': {
          'at': _clock().toUtc().toIso8601String(),
          'note': 'Dr. Dalia asked for a visit this week.',
          'changes': changes,
        },
      },
    });
    return http.Response('', 204);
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

  static String _iso(DateTime d) => _isoDay(d);
}

/// A demo route for the week starting [week]: mornings every day, evenings
/// Sunday to Wednesday (or every day with [evenings]).
Map<String, Object?> _routePlan(DateTime week, {required bool evenings}) {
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
  return {
    'weekStart': _isoDay(week),
    'days': [
      for (var i = 0; i < 5; i++)
        {
          'date': _isoDay(week.add(Duration(days: i))),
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
}

String _isoDay(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
