import 'package:axil_rep_mobile/core/sync/sync_cubit.dart';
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
}
