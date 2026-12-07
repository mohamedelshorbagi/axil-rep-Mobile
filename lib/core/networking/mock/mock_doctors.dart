part of 'mock_backend.dart';

// My doctors side of the mock (AXILR-168). PROPOSED contract
// (docs/INTEGRATION.md) until axil-rep-BE defines the doctor service.

Map<String, Object?> _facts({
  required String title,
  required bool staff,
  required String patients,
  required List<String> patientClasses,
  required bool prescriber,
  required (String, String) area,
  (String, String) governorate = ('Cairo', 'القاهرة'),
  String? phone,
  List<String> pharmacies = const [],
}) => {
  'title': title,
  'universityStaff': staff,
  'patientsPerDay': patients,
  'patientClasses': patientClasses,
  'prescriber': prescriber,
  'area': {'en': area.$1, 'ar': area.$2},
  'governorate': {'en': governorate.$1, 'ar': governorate.$2},
  'phone': ?phone,
  'pharmacies': pharmacies,
};

const _nasrCity = ('Nasr City', 'مدينة نصر');
const _heliopolis = ('Heliopolis', 'مصر الجديدة');

/// Profile facts merged into the demo `account` records. All invented; the
/// phone numbers are not real.
final Map<String, Map<String, Object?>> _demoDoctorFacts = {
  'doc-hany': _facts(
    title: 'cons',
    staff: true,
    patients: 'c',
    patientClasses: ['A', 'B'],
    prescriber: true,
    area: _nasrCity,
    phone: '0100 000 0101',
    pharmacies: ['ph-hayah', 'ph-nile'],
  ),
  'doc-salma': _facts(
    title: 'spec',
    staff: false,
    patients: 'b',
    patientClasses: ['B'],
    prescriber: true,
    area: _nasrCity,
    pharmacies: ['ph-hayah'],
  ),
  'doc-omar': _facts(
    title: 'prof',
    staff: true,
    patients: 'd',
    patientClasses: ['A'],
    prescriber: true,
    area: _nasrCity,
    phone: '0100 000 0103',
  ),
  'doc-rana': _facts(
    title: 'lect',
    staff: true,
    patients: 'b',
    patientClasses: ['B', 'C'],
    prescriber: false,
    area: _heliopolis,
    pharmacies: ['ph-nile'],
  ),
  'doc-tamer': _facts(
    title: 'cons',
    staff: false,
    patients: 'c',
    patientClasses: ['A'],
    prescriber: true,
    area: _heliopolis,
  ),
  'doc-nevine': _facts(
    title: 'spec',
    staff: false,
    patients: 'a',
    patientClasses: ['C'],
    prescriber: true,
    area: _heliopolis,
  ),
  'doc-wael': _facts(
    title: 'aprof',
    staff: true,
    patients: 'c',
    patientClasses: ['A', 'B'],
    prescriber: true,
    area: _nasrCity,
  ),
  'doc-dalia': _facts(
    title: 'gp',
    staff: false,
    patients: 'b',
    patientClasses: ['B'],
    prescriber: false,
    area: _heliopolis,
  ),
};

/// What the office knows about a past visit (MR-17). hist-5 has none, like
/// an older record.
const Map<String, Map<String, Object?>> _historyDetails = {
  'hist-1': {
    'time': '11:04',
    'distanceM': 38,
    'minutes': 14,
    'presented': [
      {
        'product': 'cardiora',
        'stars': 5,
        'slideSeconds': [42, 35, 28, 51, 19, 33],
      },
      {
        'product': 'lipovan',
        'stars': 4,
        'slideSeconds': [24, 30, 17, 22],
      },
    ],
    'samplesGiven': [
      {'product': 'cardiora', 'qty': 2, 'signed': true},
    ],
    'note': "Asked for the 2026 study summary for his patients' files.",
    'request': 'Cardiora 2026 study summary',
    'voiceSeconds': 52,
  },
  'hist-2': {
    'time': '10:52',
    'distanceM': 22,
    'minutes': 9,
    'presented': [
      {
        'product': 'cardiora',
        'stars': 3,
        'slideSeconds': [20, 14, 12, 18, 9, 11],
      },
    ],
    'samplesGiven': [
      {'product': 'cardiora', 'qty': 3, 'signed': true},
    ],
    'note': 'Busy clinic; brief visit. Prefers evening slots.',
  },
  'hist-3': {
    'time': '10:12',
    'distanceM': 41,
    'minutes': 17,
    'presented': [
      {
        'product': 'lipovan',
        'stars': 4,
        'slideSeconds': [31, 26, 40, 22],
      },
    ],
    'samplesGiven': [
      {'product': 'lipovan', 'qty': 1, 'signed': true},
    ],
    'note': 'Switching two patients to Lipovan.',
  },
  'hist-4': {
    'time': '12:40',
    'distanceM': 15,
    'minutes': 11,
    'presented': [
      {
        'product': 'glucxr',
        'stars': 3,
        'slideSeconds': [18, 22, 25],
      },
      {
        'product': 'glucanet',
        'stars': 2,
        'slideSeconds': [15, 12, 20],
      },
    ],
    'samplesGiven': [
      {'product': 'glucxr', 'qty': 2, 'signed': true},
    ],
  },
};

extension on MockBackend {
  /// Past visits the office already has, so each profile shows a history.
  void _seedDoctors() {
    final now = _clock();
    String daysAgo(int n) {
      final d = DateTime(now.year, now.month, now.day - n);
      return '${d.year.toString().padLeft(4, '0')}-'
          '${d.month.toString().padLeft(2, '0')}-'
          '${d.day.toString().padLeft(2, '0')}';
    }

    const history = [
      ('hist-1', 'doc-hany', 8, ['cardiora', 'lipovan'], 2, 'positive'),
      ('hist-2', 'doc-hany', 13, ['cardiora'], 3, 'neutral'),
      ('hist-3', 'doc-salma', 6, ['lipovan'], 1, 'positive'),
      ('hist-4', 'doc-omar', 9, ['glucxr', 'glucanet'], 2, 'neutral'),
      ('hist-5', 'doc-rana', 15, ['cardiora'], 0, 'concerned'),
    ];
    for (final (id, account, ago, products, samples, feedback) in history) {
      _changes.add({
        'entity': 'visit_history',
        'id': id,
        'deleted': false,
        'data': {
          'id': id,
          'accountId': account,
          'date': daysAgo(ago),
          'products': products,
          'samples': samples,
          'feedback': feedback,
          ...?_historyDetails[id],
        },
      });
    }
  }

  /// A suggested change or new doctor waits for the manager: the pull
  /// returns it as `pending`.
  Map<String, Object?>? _doctorChange(
    String kind,
    Map<String, Object?> payload,
  ) => switch (kind) {
    'doctor.change' => {
      'entity': 'doctor_change',
      'id': payload['id'],
      'deleted': false,
      'data': {...payload, 'status': 'pending'},
    },
    'doctor.suggest' => {
      'entity': 'doctor_suggestion',
      'id': payload['id'],
      'deleted': false,
      'data': {...payload, 'status': 'pending'},
    },
    // A request made outside a visit is open until the office handles it.
    'doctor.request' => {
      'entity': 'doctor_request',
      'id': payload['id'],
      'deleted': false,
      'data': {...payload, 'status': 'open'},
    },
    'doctor.jointVisit' => {
      'entity': 'joint_visit_request',
      'id': payload['id'],
      'deleted': false,
      'data': {...payload, 'status': 'pending'},
    },
    'marketing.request' => {
      'entity': 'marketing_request',
      'id': payload['id'],
      'deleted': false,
      'data': {...payload, 'status': 'pending'},
    },
    _ => null,
  };
}
