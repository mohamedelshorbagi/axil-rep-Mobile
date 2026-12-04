import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../../plan/data/plan_models.dart';

/// A visit the BE scheduled for the day from the approved plan.
class ScheduledVisit {
  const ScheduledVisit({
    required this.id,
    required this.accountId,
    required this.minutes,
  });

  final String id;
  final String accountId;

  /// Planned time, minutes after midnight.
  final int minutes;

  static ScheduledVisit? fromJson(Object? json) {
    if (json is! Map<String, Object?>) return null;
    final id = json['id'], account = json['accountId'];
    final minutes = parseMinutes(json['time']);
    if (id is! String || account is! String || minutes == null) return null;
    return ScheduledVisit(id: id, accountId: account, minutes: minutes);
  }
}

/// A product the rep can present, from the pulled `product` records.
class Product {
  const Product({required this.id, required this.names});

  final String id;
  final Map<String, String> names;

  String name(Locale locale) =>
      names[locale.languageCode] ??
      names['en'] ??
      names.values.firstOrNull ??
      id;

  factory Product.fromJson(String id, Map<String, Object?> json) {
    final raw = json['name'];
    return Product(
      id: id,
      names: {
        if (raw is Map<String, Object?>)
          for (final e in raw.entries)
            if (e.value is String) e.key: e.value! as String,
      },
    );
  }
}

/// How the doctor received the visit.
enum DoctorFeedback { positive, neutral, concerned }

/// Where the rep stood at check-in.
class CheckIn {
  const CheckIn({
    required this.at,
    this.lat,
    this.lng,
    this.accuracyM,
    this.distanceM,
    this.mocked = false,
    this.farReason,
  });

  final DateTime at;
  final double? lat;
  final double? lng;
  final double? accuracyM;

  /// Distance to the doctor; null when the doctor has no pin.
  final double? distanceM;
  final bool mocked;

  /// Why the rep checked in outside the zone; the supervisor sees it.
  final String? farReason;

  Map<String, Object?> toJson() => {
    'at': at.toUtc().toIso8601String(),
    'lat': lat,
    'lng': lng,
    'accuracyM': accuracyM,
    'distanceM': distanceM?.round(),
    'mocked': mocked,
    'farReason': farReason,
  };

  static CheckIn? fromJson(Object? json) {
    if (json is! Map<String, Object?>) return null;
    final at = DateTime.tryParse('${json['at']}');
    if (at == null) return null;
    double? d(String k) => switch (json[k]) {
      final num n => n.toDouble(),
      _ => null,
    };
    return CheckIn(
      at: at,
      lat: d('lat'),
      lng: d('lng'),
      accuracyM: d('accuracyM'),
      distanceM: d('distanceM'),
      mocked: json['mocked'] == true,
      farReason: json['farReason'] is String
          ? json['farReason']! as String
          : null,
    );
  }
}

/// A voice note waiting to be saved with the visit.
class VoiceNote {
  const VoiceNote({
    required this.id,
    required this.seconds,
    required this.mime,
    required this.audio,
  });

  final String id;
  final int seconds;
  final String mime;

  /// Base64 of the audio.
  final String audio;

  Map<String, Object?> toJson() => {
    'id': id,
    'seconds': seconds,
    'mime': mime,
    'audio': audio,
  };

  static VoiceNote? fromJson(Object? json) {
    if (json is! Map<String, Object?>) return null;
    final id = json['id'], s = json['seconds'], audio = json['audio'];
    if (id is! String || s is! int || audio is! String) return null;
    return VoiceNote(
      id: id,
      seconds: s,
      mime: json['mime'] is String ? json['mime']! as String : 'audio/mp4',
      audio: audio,
    );
  }

  static String encode(List<int> bytes) => base64Encode(bytes);
}

/// What a doctor asked the rep for during a visit (G5).
enum RequestType { samples, literature, medicalInfo, meeting, other }

/// A doctor's request, sent with the visit report; the office follows it
/// up and the BE reports its status.
@immutable
class DoctorRequest {
  const DoctorRequest({required this.id, required this.type, this.note = ''});

  /// Client-generated ID.
  final String id;
  final RequestType type;
  final String note;

  Map<String, Object?> toJson() => {
    'id': id,
    'type': type.name,
    'note': note.trim(),
  };

  static DoctorRequest? fromJson(Object? json) {
    if (json is! Map<String, Object?>) return null;
    final id = json['id'];
    final type = RequestType.values
        .where((t) => t.name == json['type'])
        .firstOrNull;
    if (id is! String || type == null) return null;
    return DoctorRequest(
      id: id,
      type: type,
      note: json['note'] is String ? json['note']! as String : '',
    );
  }
}

/// Where a doctor request stands: waiting in the phone's queue, open at the
/// office, or done.
enum RequestState { sending, open, done }

/// A doctor request with the doctor and its status.
@immutable
class RequestStatus {
  const RequestStatus({
    required this.request,
    required this.accountId,
    required this.status,
  });

  final DoctorRequest request;
  final String accountId;
  final RequestState status;

  /// A pulled `doctor_request` record.
  static RequestStatus? fromJson(Object? json) {
    final request = DoctorRequest.fromJson(json);
    if (request == null || json is! Map<String, Object?>) return null;
    final account = json['accountId'];
    if (account is! String) return null;
    return RequestStatus(
      request: request,
      accountId: account,
      status: json['status'] == 'done' ? RequestState.done : RequestState.open,
    );
  }
}

/// A follow-up the rep set for a doctor (G5), due on a day.
@immutable
class Reminder {
  const Reminder({
    required this.id,
    required this.accountId,
    required this.due,
    this.note = '',
    this.visitId,
    this.done = false,
  });

  /// Client-generated ID.
  final String id;
  final String accountId;

  /// Day it is due (date only).
  final DateTime due;
  final String note;

  /// The visit it was set in.
  final String? visitId;
  final bool done;

  Reminder markDone() => Reminder(
    id: id,
    accountId: accountId,
    due: due,
    note: note,
    visitId: visitId,
    done: true,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'accountId': accountId,
    'due': isoDate(due),
    'note': note.trim(),
    'visitId': visitId,
    'done': done,
  };

  static Reminder? fromJson(Object? json) {
    if (json is! Map<String, Object?>) return null;
    final id = json['id'], account = json['accountId'];
    final due = DateTime.tryParse('${json['due']}');
    if (id is! String || account is! String || due == null) return null;
    return Reminder(
      id: id,
      accountId: account,
      due: dateOnly(due),
      note: json['note'] is String ? json['note']! as String : '',
      visitId: json['visitId'] is String ? json['visitId']! as String : null,
      done: json['done'] == true,
    );
  }
}

/// A visit the rep is doing or did today, kept on the phone.
@immutable
class VisitRecord {
  const VisitRecord({
    required this.id,
    required this.day,
    required this.accountId,
    this.scheduledId,
    this.checkIn,
    this.products = const {},
    this.feedback,
    this.notes = '',
    this.voiceNotes = const [],
    this.finishedAt,
    this.ratings = const {},
    this.joint = false,
    this.requests = const [],
    this.reminders = const [],
  });

  /// Client-generated ID; the queued operations carry it.
  final String id;

  /// `YYYY-MM-DD`.
  final String day;
  final String accountId;

  /// The scheduled visit it fulfils; null for an unplanned visit (MR-12).
  final String? scheduledId;
  final CheckIn? checkIn;
  final Set<String> products;
  final DoctorFeedback? feedback;
  final String notes;
  final List<VoiceNote> voiceNotes;
  final DateTime? finishedAt;

  /// 1 to 5 stars per product presented (G7); every product needs one.
  final Map<String, int> ratings;

  /// The rep's manager joined this visit (G5).
  final bool joint;
  final List<DoctorRequest> requests;
  final List<Reminder> reminders;

  bool get done => finishedAt != null;
  bool get unplanned => scheduledId == null;

  /// Products presented that have no rating yet.
  List<String> get unratedProducts => [
    for (final p in products)
      if ((ratings[p] ?? 0) < 1 || (ratings[p] ?? 0) > 5) p,
  ];

  VisitRecord copyWith({
    CheckIn? checkIn,
    Set<String>? products,
    DoctorFeedback? feedback,
    String? notes,
    List<VoiceNote>? voiceNotes,
    DateTime? finishedAt,
    Map<String, int>? ratings,
    bool? joint,
    List<DoctorRequest>? requests,
    List<Reminder>? reminders,
  }) => VisitRecord(
    id: id,
    day: day,
    accountId: accountId,
    scheduledId: scheduledId,
    checkIn: checkIn ?? this.checkIn,
    products: products ?? this.products,
    feedback: feedback ?? this.feedback,
    notes: notes ?? this.notes,
    voiceNotes: voiceNotes ?? this.voiceNotes,
    finishedAt: finishedAt ?? this.finishedAt,
    ratings: ratings ?? this.ratings,
    joint: joint ?? this.joint,
    requests: requests ?? this.requests,
    reminders: reminders ?? this.reminders,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'day': day,
    'accountId': accountId,
    'scheduledId': scheduledId,
    'checkIn': checkIn?.toJson(),
    'products': products.toList(),
    'feedback': feedback?.name,
    'notes': notes,
    'voiceNotes': [for (final v in voiceNotes) v.toJson()],
    'finishedAt': finishedAt?.toUtc().toIso8601String(),
    'ratings': ratings,
    'joint': joint,
    'requests': [for (final r in requests) r.toJson()],
    'reminders': [for (final r in reminders) r.toJson()],
  };

  static VisitRecord? fromJson(Object? json) {
    if (json is! Map<String, Object?>) return null;
    final id = json['id'], day = json['day'], account = json['accountId'];
    if (id is! String || day is! String || account is! String) return null;
    final products = json['products'];
    final notes = json['voiceNotes'];
    return VisitRecord(
      id: id,
      day: day,
      accountId: account,
      scheduledId: json['scheduledId'] is String
          ? json['scheduledId']! as String
          : null,
      checkIn: CheckIn.fromJson(json['checkIn']),
      products: {
        if (products is List<Object?>)
          for (final p in products)
            if (p is String) p,
      },
      feedback: DoctorFeedback.values
          .where((f) => f.name == json['feedback'])
          .firstOrNull,
      notes: json['notes'] is String ? json['notes']! as String : '',
      voiceNotes: [
        if (notes is List<Object?>)
          for (final n in notes) ?VoiceNote.fromJson(n),
      ],
      finishedAt: DateTime.tryParse('${json['finishedAt']}'),
      ratings: {
        if (json['ratings'] case final Map<String, Object?> m)
          for (final e in m.entries)
            if (e.value case final int r when r >= 1 && r <= 5) e.key: r,
      },
      joint: json['joint'] == true,
      requests: [
        if (json['requests'] case final List<Object?> l)
          for (final r in l) ?DoctorRequest.fromJson(r),
      ],
      reminders: [
        if (json['reminders'] case final List<Object?> l)
          for (final r in l) ?Reminder.fromJson(r),
      ],
    );
  }
}
