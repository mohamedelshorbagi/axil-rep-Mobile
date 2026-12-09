part of 'mock_backend.dart';

// Medical rep samples side of the mock (AXILR-169). PROPOSED contract
// (docs/INTEGRATION.md) until axil-rep-BE has a samples service.

/// Invented bag: allocated this month and given so far, per product.
const List<(String, int, int, String, String)> _demoBag = [
  ('cardiora', 60, 38, 'CR-2611', '2027-08'),
  ('glucanet', 30, 12, 'GN-2604', '2027-03'),
  ('glucxr', 50, 20, 'GX-2609', '2027-11'),
  ('lipovan', 40, 36, 'LP-2602', '2027-02'),
];

/// Handouts of the demo past visits (AXILR-171), by days ago.
const List<(String, String, int, String, int)> _demoHandouts = [
  ('hist-1', 'doc-hany', 8, 'cardiora', 2),
  ('hist-2', 'doc-hany', 13, 'cardiora', 3),
  ('hist-3', 'doc-salma', 6, 'lipovan', 1),
  ('hist-4', 'doc-omar', 9, 'glucxr', 2),
];

extension on MockBackend {
  void _seedSamples() {
    for (final (product, allocated, given, batch, expiry) in _demoBag) {
      _changes.add({
        'entity': 'sample_bag',
        'id': product,
        'deleted': false,
        'data': {
          'allocated': allocated,
          'given': given,
          'batch': batch,
          'expiry': expiry,
        },
      });
    }
    final now = _clock();
    for (final (id, account, ago, product, qty) in _demoHandouts) {
      _changes.add({
        'entity': 'sample_handout',
        'id': id,
        'deleted': false,
        'data': {
          'accountId': account,
          'at': DateTime(
            now.year,
            now.month,
            now.day - ago,
            11,
            4,
          ).toUtc().toIso8601String(),
          'items': [
            {'productId': product, 'qty': qty},
          ],
          'signed': true,
        },
      });
    }
  }

  /// The samples in a visit report leave the bag and become a handout.
  void _samplesFromReport(Map<String, Object?> payload) {
    final items = <String, int>{
      if (payload['samples'] case final List<Object?> l)
        for (final i in l)
          if (i case {'productId': final String p, 'qty': final int q}
              when q > 0)
            p: q,
    };
    if (items.isEmpty) return;
    for (final e in items.entries) {
      final latest = _changes.lastWhere(
        (c) => c['entity'] == 'sample_bag' && c['id'] == e.key,
        orElse: () => const {},
      );
      if (latest.isEmpty) continue;
      final data = latest['data']! as Map<String, Object?>;
      _changes.add({
        ...latest,
        'data': {...data, 'given': (data['given']! as int) + e.value},
      });
    }
    _changes.add({
      'entity': 'sample_handout',
      'id': payload['id'],
      'deleted': false,
      'data': {
        'accountId': payload['accountId'],
        'at': payload['finishedAt'],
        'items': [
          for (final e in items.entries) {'productId': e.key, 'qty': e.value},
        ],
        'signed': payload['signature'] != null,
      },
    });
  }

  /// A request for more samples waits for the manager.
  Map<String, Object?>? _samplesChange(
    String kind,
    Map<String, Object?> payload,
  ) => switch (kind) {
    'samples.request' => {
      'entity': 'sample_request',
      'id': payload['id'],
      'deleted': false,
      'data': {...payload, 'status': 'pending'},
    },
    _ => null,
  };
}
