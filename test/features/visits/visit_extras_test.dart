import 'package:axil_rep_mobile/features/visits/data/visit_models.dart';
import 'package:flutter_test/flutter_test.dart';

/// Parsing of the visit extras (AXILR-136): ratings, joint visit, doctor
/// requests and reminders kept on the phone and pulled from the BE.
void main() {
  test('a visit keeps ratings, joint visit, requests and reminders', () {
    final visit = VisitRecord(
      id: 'v1',
      day: '2026-12-06',
      accountId: 'doc-salma',
      products: const {'cardiora', 'lipovan'},
      ratings: const {'cardiora': 4},
      joint: true,
      requests: const [
        DoctorRequest(id: 'r1', type: RequestType.samples, note: 'Ten'),
      ],
      reminders: [
        Reminder(
          id: 'm1',
          accountId: 'doc-salma',
          due: DateTime(2026, 12, 13),
          note: 'Study',
          visitId: 'v1',
        ),
      ],
    );
    expect(visit.unratedProducts, ['lipovan']);

    final back = VisitRecord.fromJson(visit.toJson())!;
    expect(back.ratings, {'cardiora': 4});
    expect(back.joint, isTrue);
    expect(back.requests.single.type, RequestType.samples);
    expect(back.requests.single.note, 'Ten');
    expect(back.reminders.single.due, DateTime.utc(2026, 12, 13));
    expect(back.reminders.single.visitId, 'v1');
  });

  test('ratings outside 1 to 5 are dropped', () {
    final visit = VisitRecord.fromJson({
      'id': 'v1',
      'day': '2026-12-06',
      'accountId': 'doc-salma',
      'products': ['cardiora', 'lipovan'],
      'ratings': {'cardiora': 0, 'lipovan': 6},
    })!;
    expect(visit.ratings, isEmpty);
    expect(visit.unratedProducts, unorderedEquals(['cardiora', 'lipovan']));
  });

  test('a pulled doctor request reads its status; bad ones are skipped', () {
    final done = RequestStatus.fromJson({
      'id': 'r1',
      'accountId': 'doc-salma',
      'type': 'literature',
      'note': 'Leaflet',
      'status': 'done',
    })!;
    expect(done.status, RequestState.done);
    expect(done.request.type, RequestType.literature);

    final open = RequestStatus.fromJson({
      'id': 'r2',
      'accountId': 'doc-hany',
      'type': 'meeting',
    })!;
    expect(open.status, RequestState.open);
    expect(open.request.note, '');

    expect(
      RequestStatus.fromJson({'id': 'r3', 'accountId': 'x', 'type': 'gift'}),
      isNull,
    );
    expect(RequestStatus.fromJson({'id': 'r4', 'type': 'other'}), isNull);
  });

  test('a pulled reminder is a date only; done is read', () {
    final r = Reminder.fromJson({
      'id': 'm1',
      'accountId': 'doc-hany',
      'due': '2026-12-06',
      'done': true,
    })!;
    expect(r.due, DateTime.utc(2026, 12, 6));
    expect(r.done, isTrue);
    expect(r.toJson()['due'], '2026-12-06');
    expect(Reminder.fromJson({'id': 'm2', 'accountId': 'x'}), isNull);
  });
}
