import 'package:axil_rep_mobile/core/sync/sync_cubit.dart';
import 'package:axil_rep_mobile/core/sync/sync_database.dart'
    show OperationStatus, SyncOperation;
import 'package:axil_rep_mobile/features/doctors/data/doctor_models.dart';
import 'package:axil_rep_mobile/features/visits/data/visit_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const json = <String, Object?>{
    'type': 'doctor',
    'name': {'en': 'Dr. Hany Fawzy', 'ar': 'د. هاني فوزي'},
    'specialty': {'en': 'Cardiology', 'ar': 'قلب'},
    'class': 'A',
    'window': {'from': '11:00', 'to': '13:00'},
    'title': 'cons',
    'universityStaff': true,
    'patientsPerDay': 'c',
    'patientClasses': ['A', 'B'],
    'prescriber': true,
    'area': {'en': 'Nasr City', 'ar': 'مدينة نصر'},
    'phone': ' 0100 000 0101 ',
    'pharmacies': ['ph-hayah'],
  };

  test('a doctor record with every profile fact', () {
    final d = DoctorProfile.fromJson('doc-hany', json);
    expect(d.title, DoctorTitle.cons);
    expect(d.universityStaff, isTrue);
    expect(d.patients, PatientLoad.c);
    expect(d.patientClasses, ['A', 'B']);
    expect(d.area(const Locale('ar')), 'مدينة نصر');
    expect(d.phone, '0100 000 0101');
    expect(d.pharmacyIds, ['ph-hayah']);
    expect(d.account.windowLabel, '11:00–13:00');
  });

  test('an older record without the facts still lists the doctor', () {
    final d = DoctorProfile.fromJson('doc-x', const {
      'name': {'en': 'Dr. X'},
      'title': 'astronaut',
      'phone': '  ',
    });
    expect(d.account.name(const Locale('en')), 'Dr. X');
    expect(d.title, isNull);
    expect(d.phone, isNull);
    expect(d.pharmacyIds, isEmpty);
  });

  test('a suggested change carries only what changed', () {
    final before = DoctorProfile.fromJson('doc-hany', json);
    expect(before.changesTo(before), isEmpty);
    final after = before.copyWith(
      prescriber: false,
      patientClasses: ['B', 'A'], // same set, other order
      phone: '',
      pharmacyIds: ['ph-hayah', 'ph-nile'],
    );
    expect(before.changesTo(after), {
      'prescriber': false,
      'phone': '',
      'pharmacies': ['ph-hayah', 'ph-nile'],
    });
  });

  test('history: the phone copy wins and is marked while queued', () {
    final pulled = [
      PastVisit.fromJson(const {
        'id': 'h1',
        'accountId': 'doc-hany',
        'date': '2026-11-29',
        'products': ['cardiora'],
        'samples': 2,
        'feedback': 'positive',
      })!,
    ];
    final local = VisitRecord(
      id: 'v1',
      day: '2026-12-07',
      accountId: 'doc-hany',
      products: const {'lipovan'},
      finishedAt: DateTime.utc(2026, 12, 7, 10),
    );
    const open = VisitRecord(id: 'v2', day: '2026-12-07', accountId: 'x');
    final merged = mergeHistory(pulled, [local, open], const SyncStatus());
    expect([for (final v in merged) v.id], ['v1', 'h1']);
    expect(merged.first.waiting, isFalse);
    expect(merged.last.samples, 2);
    expect(merged.last.feedback, DoctorFeedback.positive);
  });

  test('bad history and suggestion records are skipped', () {
    expect(PastVisit.fromJson(const {'id': 'x'}), isNull);
    expect(
      PendingSuggestion.fromJson(const {'id': 's', 'status': 'approved'}),
      isNull,
    );
    expect(
      PendingSuggestion.fromJson(const {
        'id': 's',
        'accountId': 'doc-hany',
        'status': 'pending',
      })?.accountId,
      'doc-hany',
    );
  });

  test('past visit details from the office, and an itemised sample count', () {
    final v = PastVisit.fromJson(const {
      'id': 'h1',
      'accountId': 'doc-hany',
      'date': '2026-11-29',
      'samples': 9,
      'time': '11:04',
      'distanceM': 38.4,
      'minutes': 14,
      'presented': [
        {
          'product': 'cardiora',
          'stars': 5,
          'slideSeconds': [42, -1, 28],
        },
        {'product': 'lipovan', 'stars': 9},
        {'stars': 3},
      ],
      'samplesGiven': [
        {'product': 'cardiora', 'qty': 2, 'signed': true},
        {'product': 'lipovan', 'qty': 0},
      ],
      'request': '  ',
      'voiceSeconds': 52,
    })!;
    expect(v.time, '11:04');
    expect(v.distanceM, 38);
    expect([for (final p in v.presented) p.productId], ['cardiora', 'lipovan']);
    expect(v.presented.first.slideSeconds, [42, 28]);
    expect(v.presented.last.stars, isNull);
    expect(v.samplesGiven.single.signed, isTrue);
    // The itemised list wins over the plain count.
    expect(v.samples, 2);
    expect(v.request, isNull);
    expect(v.voiceSeconds, 52);
    expect(
      PastVisit.fromJson(const {
        'id': 'h2',
        'accountId': 'x',
        'date': '2026-11-29',
        'time': '25:99',
      })!.time,
      isNull,
    );
  });

  test('past visit details from a visit finished on the phone', () {
    final r = VisitRecord(
      id: 'v1',
      day: '2026-12-07',
      accountId: 'doc-hany',
      checkIn: CheckIn(at: DateTime(2026, 12, 7, 10, 5), distanceM: 31.6),
      products: const {'lipovan', 'cardiora'},
      ratings: const {'cardiora': 4},
      notes: ' Good visit ',
      voiceNotes: const [
        VoiceNote(id: 'n1', seconds: 20, mime: 'audio/mp4', audio: ''),
        VoiceNote(id: 'n2', seconds: 12, mime: 'audio/mp4', audio: ''),
      ],
      requests: const [
        DoctorRequest(id: 'q1', type: RequestType.literature, note: 'Leaflet'),
      ],
      finishedAt: DateTime(2026, 12, 7, 10, 23),
    );
    final v = PastVisit.fromRecord(r, waiting: true);
    expect(v.time, '10:05');
    expect(v.distanceM, 32);
    expect(v.minutes, 18);
    expect(
      [for (final p in v.presented) (p.productId, p.stars)],
      [('cardiora', 4), ('lipovan', null)],
    );
    expect(v.note, 'Good visit');
    expect(v.request, 'Leaflet');
    expect(v.voiceSeconds, 32);
  });

  test('asks waiting for the manager: pulled and queued', () {
    final pulled = [
      DoctorAsk.fromJson(const {
        'id': 'j1',
        'accountId': 'doc-hany',
        'date': '2026-12-09',
        'time': '13:00',
        'status': 'pending',
      }, joint: true)!,
    ];
    expect(
      DoctorAsk.fromJson(const {
        'id': 'm0',
        'accountId': 'doc-hany',
        'status': 'approved',
      }, joint: false),
      isNull,
    );
    final status = SyncStatus(
      operations: [
        SyncOperation(
          seq: 1,
          clientId: 'c1',
          kind: DoctorOps.marketing,
          payload: '{"id":"m1","accountId":"doc-omar","type":"clinic","date":"2026-12-20"}',
          createdAt: DateTime(2026),
          status: OperationStatus.pending,
          attempts: 0,
        ),
        SyncOperation(
          seq: 2,
          clientId: 'c2',
          kind: DoctorOps.request,
          payload: '{"id":"r1","accountId":"doc-omar","type":"other","note":"Leaflet"}',
          createdAt: DateTime(2026),
          status: OperationStatus.pending,
          attempts: 0,
        ),
      ],
    );
    final asks = withQueuedAsks(pulled, status);
    expect(
      [for (final a in asks) (a.id, a.joint, a.waitingToSend)],
      [('j1', true, false), ('m1', false, true)],
    );
    expect(asks.last.marketingType, MarketingType.clinic);
    final requests = queuedRequests(status);
    expect(requests.single.request.note, 'Leaflet');
    expect(requests.single.status, RequestState.sending);
  });
}
