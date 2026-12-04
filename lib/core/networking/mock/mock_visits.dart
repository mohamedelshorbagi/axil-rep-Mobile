part of 'mock_backend.dart';

// Medical rep visits side of the mock (AXILR-82). PROPOSED contract
// (docs/INTEGRATION.md) until axil-rep-BE defines the visit service.

/// Invented map pins and addresses in the demo area. The mock build stands
/// at DemoLocationService (30.0590, 31.3300): the Nasr City doctors are
/// inside the 200 m zone, the Heliopolis and Korba ones far outside it.
const Map<String, Map<String, Object?>> _demoPlaces = {
  'doc-hany': {
    'lat': 30.0593,
    'lng': 31.3303,
    'address': {
      'en': 'Abbas El Akkad St, Nasr City',
      'ar': 'ش عباس العقاد، مدينة نصر',
    },
  },
  'doc-salma': {
    'lat': 30.0598,
    'lng': 31.3296,
    'address': {
      'en': 'Makram Ebeid St, Nasr City',
      'ar': 'ش مكرم عبيد، مدينة نصر',
    },
  },
  'doc-omar': {
    'lat': 30.0585,
    'lng': 31.3310,
    'address': {
      'en': 'Mostafa El Nahas St, Nasr City',
      'ar': 'ش مصطفى النحاس، مدينة نصر',
    },
  },
  'doc-rana': {
    'lat': 30.0600,
    'lng': 31.3290,
    'address': {
      'en': 'Youssef Abbas St, Nasr City',
      'ar': 'ش يوسف عباس، مدينة نصر',
    },
  },
  'doc-tamer': {
    'lat': 30.0890,
    'lng': 31.3240,
    'address': {
      'en': 'El Thawra St, Heliopolis',
      'ar': 'ش الثورة، مصر الجديدة',
    },
  },
  'doc-nevine': {
    'lat': 30.0910,
    'lng': 31.3200,
    'address': {'en': 'Baghdad St, Korba', 'ar': 'ش بغداد، الكوربة'},
  },
  'doc-wael': {
    'lat': 30.0870,
    'lng': 31.3220,
    'address': {
      'en': 'El Merghany St, Heliopolis',
      'ar': 'ش الميرغني، مصر الجديدة',
    },
  },
  'doc-dalia': {
    'lat': 30.0582,
    'lng': 31.3291,
    'address': {
      'en': 'Hassan El Maamoun St, Nasr City',
      'ar': 'ش حسن المأمون، مدينة نصر',
    },
  },
  'ph-hayah': {
    'lat': 30.0588,
    'lng': 31.3305,
    'address': {
      'en': 'Abbas El Akkad St, Nasr City',
      'ar': 'ش عباس العقاد، مدينة نصر',
    },
  },
};

/// Invented products the rep presents.
const Map<String, Map<String, Object?>> _demoProducts = {
  'cardiora': {
    'name': {'en': 'Cardiora', 'ar': 'Cardiora'},
  },
  'lipovan': {
    'name': {'en': 'Lipovan', 'ar': 'Lipovan'},
  },
  'glucanet': {
    'name': {'en': 'Glucanet', 'ar': 'Glucanet'},
  },
  'glucxr': {
    'name': {'en': 'Glucanet XR', 'ar': 'Glucanet XR'},
  },
  'gastrimed': {
    'name': {'en': 'Gastrimed', 'ar': 'Gastrimed'},
  },
  'airvent': {
    'name': {'en': 'Airvent', 'ar': 'Airvent'},
  },
};

/// Today's demo schedule, as the BE would build it from the approved plan.
/// The mock sends it for whatever day it is, weekends included, so the demo
/// always has visits.
const List<List<String>> _demoToday = [
  ['sv-1', 'doc-salma', '10:00'],
  ['sv-2', 'doc-hany', '11:00'],
  ['sv-3', 'ph-hayah', '12:00'],
  ['sv-4', 'doc-tamer', '13:30'],
  ['sv-5', 'doc-dalia', '19:00'],
];

extension on MockBackend {
  /// Reference data and today's schedule for the first pull.
  void _seedVisits() {
    for (final e in _demoProducts.entries) {
      _changes.add({
        'entity': 'product',
        'id': e.key,
        'deleted': false,
        'data': e.value,
      });
    }
    final now = _clock();
    final day =
        '${now.year.toString().padLeft(4, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
    _changes.add({
      'entity': 'visit_day',
      'id': day,
      'deleted': false,
      'data': {
        'date': day,
        'visits': [
          for (final [id, account, time] in _demoToday)
            {'id': id, 'accountId': account, 'time': time},
        ],
      },
    });
  }

  /// Visit operations become a `visit` record (the audio is not echoed
  /// back to the phone).
  Map<String, Object?>? _visitChange(
    String kind,
    Map<String, Object?> payload,
  ) {
    const kinds = {'visit.checkin', 'visit.report', 'visit.voice'};
    if (!kinds.contains(kind)) return null;
    final id = kind == 'visit.voice' ? payload['visitId'] : payload['id'];
    return {
      'entity': kind == 'visit.voice' ? 'visit_voice' : 'visit',
      'id': kind == 'visit.voice' ? payload['id'] : id,
      'deleted': false,
      'data': {
        for (final e in payload.entries)
          if (e.key != 'audio') e.key: e.value,
        'kind': kind,
      },
    };
  }
}
