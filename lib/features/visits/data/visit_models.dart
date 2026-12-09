import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../../plan/data/plan_models.dart';

import '../../../core/location/check_in.dart';

export '../../../core/location/check_in.dart' show CheckIn;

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
  const Product({
    required this.id,
    required this.names,
    this.price,
    this.discountPct = 0,
  });

  final String id;
  final Map<String, String> names;

  /// List price per pack in EGP; null when the product cannot be ordered
  /// (AXILR-133). Only for the estimate: the BE sets the real price.
  final double? price;

  /// The product discount in percent (0..100), applied first.
  final double discountPct;

  String name(Locale locale) =>
      names[locale.languageCode] ??
      names['en'] ??
      names.values.firstOrNull ??
      id;

  factory Product.fromJson(String id, Map<String, Object?> json) {
    final raw = json['name'];
    final price = json['price'], disc = json['discountPct'];
    return Product(
      id: id,
      names: {
        if (raw is Map<String, Object?>)
          for (final e in raw.entries)
            if (e.value is String) e.key: e.value! as String,
      },
      price: price is num && price > 0 ? price.toDouble() : null,
      discountPct: disc is num && disc > 0 && disc < 100 ? disc.toDouble() : 0,
    );
  }
}

/// How the doctor received the visit.
enum DoctorFeedback { positive, neutral, concerned }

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

/// The doctor's signature for the samples handed out (AXILR-169): the
/// strokes drawn on the pad, each point scaled to 0..1 of the pad's width
/// and height, so the BE can draw it at any size.
@immutable
class Signature {
  const Signature({required this.at, required this.strokes});

  final DateTime at;
  final List<List<Offset>> strokes;

  bool get isEmpty => strokes.every((s) => s.isEmpty);

  static double _round(double v) => (v.clamp(0, 1) * 1000).round() / 1000;

  /// Each stroke as a flat list: x1, y1, x2, y2, ...
  Map<String, Object?> toJson() => {
    'at': at.toUtc().toIso8601String(),
    'strokes': [
      for (final s in strokes)
        [
          for (final p in s) ...[_round(p.dx), _round(p.dy)],
        ],
    ],
  };

  static Signature? fromJson(Object? json) {
    if (json is! Map<String, Object?>) return null;
    final at = DateTime.tryParse('${json['at']}');
    final raw = json['strokes'];
    if (at == null || raw is! List<Object?>) return null;
    final strokes = <List<Offset>>[
      for (final s in raw)
        if (s case final List<Object?> l)
          [
            for (var i = 0; i + 1 < l.length; i += 2)
              if (l[i] case final num x)
                if (l[i + 1] case final num y)
                  Offset(x.toDouble(), y.toDouble()),
          ],
    ];
    final signature = Signature(at: at, strokes: strokes);
    return signature.isEmpty ? null : signature;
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
    this.slideSeconds = const {},
    this.samples = const {},
    this.signature,
    this.availability = const {},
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

  /// Seconds on each slide of the deck presented, per product (AXILR-112).
  final Map<String, List<int>> slideSeconds;

  /// Sample units handed out per product (AXILR-169). A product added with
  /// 0 is shown in the visit but not sent.
  final Map<String, int> samples;

  /// The doctor's signature; needed when any sample is handed out.
  final Signature? signature;

  /// Units on the shelf per product, counted in a pharmacy visit (MR-13,
  /// AXILR-170); 0 means not on the shelf, a missing product was not
  /// counted.
  final Map<String, int> availability;

  int get sampleUnits => samples.values.fold(0, (a, b) => a + (b > 0 ? b : 0));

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
    Map<String, List<int>>? slideSeconds,
    Map<String, int>? samples,
    Signature? Function()? signature,
    Map<String, int>? availability,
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
    slideSeconds: slideSeconds ?? this.slideSeconds,
    samples: samples ?? this.samples,
    signature: signature == null ? this.signature : signature(),
    availability: availability ?? this.availability,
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
    'slideSeconds': slideSeconds,
    'samples': samples,
    'signature': signature?.toJson(),
    'availability': availability,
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
      slideSeconds: {
        if (json['slideSeconds'] case final Map<String, Object?> m)
          for (final e in m.entries)
            if (e.value case final List<Object?> l)
              e.key: [
                for (final s in l)
                  if (s is int && s >= 0) s,
              ],
      },
      samples: {
        if (json['samples'] case final Map<String, Object?> m)
          for (final e in m.entries)
            if (e.value case final int q when q >= 0) e.key: q,
      },
      signature: Signature.fromJson(json['signature']),
      availability: {
        if (json['availability'] case final Map<String, Object?> m)
          for (final e in m.entries)
            if (e.value case final int q when q >= 0) e.key: q,
      },
    );
  }
}
