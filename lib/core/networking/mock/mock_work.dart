part of 'mock_backend.dart';

// Targets and expenses side of the mock (AXILR-115). PROPOSED contract
// (docs/INTEGRATION.md) until axil-rep-BE has targets and expenses.

/// This month's invented targets: id, role, English and Arabic names,
/// actual, goal, unit.
const List<(String, String, String, String, num, num, String)> _demoTargets = [
  ('t-visits', 'medical_rep', 'Visits', 'الزيارات', 178, 186, 'count'),
  (
    't-coverage',
    'medical_rep',
    'Doctor coverage',
    'تغطية الأطباء',
    44,
    48,
    'count',
  ),
  (
    't-classA',
    'medical_rep',
    'Class A visits',
    'زيارات الفئة A',
    46,
    48,
    'count',
  ),
  (
    't-phsales',
    'medical_rep',
    'Linked pharmacy sales',
    'مبيعات الصيدليات المرتبطة',
    412000,
    450000,
    'egp',
  ),
  (
    't-netsales',
    'sales_rep',
    'Net sales value',
    'صافي المبيعات',
    186000,
    240000,
    'egp',
  ),
];

/// Earlier invented expenses: id, type, amount, days ago, status, reason.
const List<(String, String, num, int, String, String?)> _demoExpenses = [
  ('e1', 'fuel', 420, 1, 'pending', null),
  ('e2', 'parking', 60, 4, 'approved', null),
  (
    'e3',
    'hospitality',
    850,
    6,
    'rejected',
    'Receipt is not readable. Upload a clearer photo.',
  ),
  ('e4', 'transport', 150, 7, 'approved', null),
];

extension on MockBackend {
  void _seedWork() {
    final now = _clock();
    String two(int n) => n.toString().padLeft(2, '0');
    final period = '${now.year}-${two(now.month)}';
    for (final (i, (id, role, en, ar, actual, goal, unit))
        in _demoTargets.indexed) {
      _changes.add({
        'entity': 'target',
        'id': id,
        'deleted': false,
        'data': {
          'role': role,
          'name': {'en': en, 'ar': ar},
          'actual': actual,
          'goal': goal,
          'unit': unit,
          'period': period,
          'order': i,
        },
      });
    }
    for (final (id, type, amount, ago, status, reason) in _demoExpenses) {
      final d = DateTime(now.year, now.month, now.day - ago);
      _changes.add({
        'entity': 'expense',
        'id': id,
        'deleted': false,
        'data': {
          'type': type,
          'amount': amount,
          'date': '${d.year}-${two(d.month)}-${two(d.day)}',
          'note': '',
          'status': status,
          'reason': ?reason,
        },
      });
    }
  }

  /// A new expense waits for the manager; the receipt is not echoed back.
  Map<String, Object?>? _workChange(
    String kind,
    Map<String, Object?> payload,
  ) => switch (kind) {
    'expense.create' => {
      'entity': 'expense',
      'id': payload['id'],
      'deleted': false,
      'data': {
        for (final e in payload.entries)
          if (e.key != 'id' && e.key != 'receipt' && e.key != 'mime')
            e.key: e.value,
        'status': 'pending',
      },
    },
    _ => null,
  };
}
