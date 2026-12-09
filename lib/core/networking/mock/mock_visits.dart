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
  'ph-nile': {
    'lat': 30.0912,
    'lng': 31.3221,
    'address': {
      'en': 'El Merghany St, Heliopolis',
      'ar': 'ش الميرغني، مصر الجديدة',
    },
  },
};

/// Invented products the reps present and order (list price in EGP per
/// pack, product discount in percent; AXILR-133).
const Map<String, Map<String, Object?>> _demoProducts = {
  'cardiora': {
    'name': {'en': 'Cardiora', 'ar': 'Cardiora'},
    'price': 240,
    'discountPct': 5,
  },
  'lipovan': {
    'name': {'en': 'Lipovan', 'ar': 'Lipovan'},
    'price': 185,
  },
  'glucanet': {
    'name': {'en': 'Glucanet', 'ar': 'Glucanet'},
    'price': 160,
    'discountPct': 10,
  },
  'glucxr': {
    'name': {'en': 'Glucanet XR', 'ar': 'Glucanet XR'},
    'price': 210,
  },
  'gastrimed': {
    'name': {'en': 'Gastrimed', 'ar': 'Gastrimed'},
    'price': 95,
  },
  'airvent': {
    'name': {'en': 'Airvent', 'ar': 'Airvent'},
    'price': 130,
    'discountPct': 5,
  },
};

/// Invented product decks (AXILR-112). Text slides only: images and video
/// need the BE deck library's files and a cache.
Map<String, Object?> _slide(String en, String ar, String subEn, String subAr) =>
    {
      'title': {'en': en, 'ar': ar},
      'subtitle': {'en': subEn, 'ar': subAr},
    };

final Map<String, Map<String, Object?>> _demoDecks = {
  'deck-cardiora': {
    'productId': 'cardiora',
    'name': {'en': 'Cardiora 2026', 'ar': 'Cardiora 2026'},
    'slides': [
      _slide(
        'Blood pressure under control',
        'ضغط الدم تحت السيطرة',
        'Once daily, all day',
        'مرة واحدة يوميًا طوال اليوم',
      ),
      _slide(
        'How it works',
        'كيف يعمل',
        'Two actions in one tablet',
        'تأثيران في قرص واحد',
      ),
      _slide(
        'The 2026 outcomes study',
        'دراسة النتائج 2026',
        'Fewer events over two years',
        'أحداث أقل على مدى عامين',
      ),
      _slide(
        'Who it suits',
        'لمن يناسب',
        'Adults with stage 1 and 2 hypertension',
        'البالغون المصابون بارتفاع الضغط من الدرجة الأولى والثانية',
      ),
      _slide(
        'Dosing',
        'الجرعات',
        'Start low, review at four weeks',
        'ابدأ بجرعة منخفضة وراجع بعد أربعة أسابيع',
      ),
      _slide(
        'Safety',
        'الأمان',
        'Well tolerated in older patients',
        'تحمّل جيد لدى كبار السن',
      ),
    ],
  },
  'deck-lipovan': {
    'productId': 'lipovan',
    'name': {'en': 'Lipovan essentials', 'ar': 'أساسيات Lipovan'},
    'slides': [
      _slide(
        'LDL targets',
        'أهداف الكوليسترول الضار',
        'Reach the goal sooner',
        'الوصول إلى الهدف أسرع',
      ),
      _slide(
        'Evidence',
        'الأدلة',
        'Three trials, one message',
        'ثلاث تجارب ورسالة واحدة',
      ),
      _slide(
        'Dosing',
        'الجرعات',
        'One tablet in the evening',
        'قرص واحد مساءً',
      ),
    ],
  },
  'deck-glucxr': {
    'productId': 'glucxr',
    'name': {'en': 'Glucanet XR', 'ar': 'Glucanet XR'},
    'slides': [
      _slide(
        'Extended release',
        'إطلاق ممتد',
        'Steady control, fewer stomach upsets',
        'تحكم ثابت ومشكلات معدية أقل',
      ),
      _slide(
        'Switching',
        'التحويل',
        'From Glucanet in one step',
        'من Glucanet في خطوة واحدة',
      ),
      _slide(
        'Dosing',
        'الجرعات',
        'Once daily with the evening meal',
        'مرة يوميًا مع وجبة المساء',
      ),
      _slide(
        'Patient support',
        'دعم المرضى',
        'Leaflets in Arabic and English',
        'نشرات بالعربية والإنجليزية',
      ),
    ],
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
    for (final e in _demoDecks.entries) {
      _changes.add({
        'entity': 'deck',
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
    // A reminder due today and a request the office already handled, so
    // the Follow-ups screen has something to show (AXILR-136).
    _changes
      ..add({
        'entity': 'reminder',
        'id': 'rem-demo-1',
        'deleted': false,
        'data': {
          'id': 'rem-demo-1',
          'accountId': 'doc-hany',
          'due': day,
          'note': 'Bring the Cardiora outcomes study',
          'done': false,
        },
      })
      ..add({
        'entity': 'doctor_request',
        'id': 'req-demo-1',
        'deleted': false,
        'data': {
          'id': 'req-demo-1',
          'accountId': 'doc-salma',
          'type': 'literature',
          'note': 'Lipovan dosing leaflet',
          'status': 'done',
        },
      });
  }

  /// Visit operations become a `visit` record (the audio is not echoed
  /// back to the phone).
  Map<String, Object?>? _visitChange(
    String kind,
    Map<String, Object?> payload,
  ) {
    // Reminders (AXILR-136) are stored under their own client ID.
    if (kind == 'reminder.create') {
      return {
        'entity': 'reminder',
        'id': payload['id'],
        'deleted': false,
        'data': {...payload, 'done': false},
      };
    }
    if (kind == 'reminder.done') {
      final latest = _changes.lastWhere(
        (c) => c['entity'] == 'reminder' && c['id'] == payload['id'],
        orElse: () => const {},
      );
      if (latest.isEmpty) return {'entity': 'reminder_done', ...payload};
      return {
        ...latest,
        'data': {...(latest['data']! as Map<String, Object?>), 'done': true},
      };
    }
    const kinds = {'visit.checkin', 'visit.report', 'visit.voice'};
    if (!kinds.contains(kind)) return null;
    // Doctor requests in a report become open `doctor_request` records the
    // office follows up (AXILR-136).
    if (kind == 'visit.report') _samplesFromReport(payload);
    if (kind == 'visit.report' && payload['requests'] is List<Object?>) {
      for (final r in payload['requests']! as List<Object?>) {
        if (r is! Map<String, Object?>) continue;
        _changes.add({
          'entity': 'doctor_request',
          'id': r['id'],
          'deleted': false,
          'data': {
            ...r,
            'accountId': payload['accountId'],
            'visitId': payload['id'],
            'status': 'open',
          },
        });
      }
    }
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
