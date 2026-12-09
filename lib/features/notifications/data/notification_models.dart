import 'dart:ui' show Locale;

/// Where a notification leads when the rep taps it (F-03).
enum NotificationTarget {
  /// A past doctor visit (needs `id` and `doctorId`).
  visit,

  /// The weekly plan tab.
  plan,

  /// The sales rep's deliveries (orders ready to deliver).
  deliveries,

  /// The sales rep's returns.
  returns,

  /// The rep's expenses.
  expenses,

  /// The rep's targets.
  targets,
}

/// The place a notification opens.
class NotificationLink {
  const NotificationLink(this.target, {this.id, this.doctorId});

  final NotificationTarget target;
  final String? id;
  final String? doctorId;

  /// Null for an unknown or incomplete link, so the row just opens nothing.
  static NotificationLink? fromJson(Object? json) {
    if (json is! Map<String, Object?>) return null;
    final target = NotificationTarget.values
        .where((t) => t.name == json['type'])
        .firstOrNull;
    if (target == null) return null;
    final id = json['id'] as String?;
    final doctorId = json['doctorId'] as String?;
    if (target == NotificationTarget.visit &&
        (id == null || doctorId == null)) {
      return null;
    }
    return NotificationLink(target, id: id, doctorId: doctorId);
  }
}

/// How a notification is coloured.
enum NotificationTone { neutral, good, warn, bad, info }

/// One message in the rep's inbox, pulled as a `notification` record.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.titles,
    required this.bodies,
    required this.at,
    this.role,
    this.read = false,
    this.tone = NotificationTone.neutral,
    this.link,
  });

  final String id;

  /// `medical_rep` or `sales_rep`; null for both roles.
  final String? role;

  /// Text by language code (`en`, `ar`).
  final Map<String, String> titles;
  final Map<String, String> bodies;
  final DateTime at;

  /// Read on the server or on this phone.
  final bool read;
  final NotificationTone tone;
  final NotificationLink? link;

  static String _pick(Map<String, String> m, Locale locale) =>
      m[locale.languageCode] ?? m['en'] ?? m.values.firstOrNull ?? '';

  String title(Locale locale) => _pick(titles, locale);
  String body(Locale locale) => _pick(bodies, locale);

  AppNotification markedRead() => AppNotification(
    id: id,
    role: role,
    titles: titles,
    bodies: bodies,
    at: at,
    read: true,
    tone: tone,
    link: link,
  );

  static Map<String, String> _texts(Object? json) => {
    if (json case final Map<String, Object?> m)
      for (final e in m.entries)
        if (e.value case final String s when s.trim().isNotEmpty) e.key: s,
  };

  /// Null when the record has no title or no valid time.
  static AppNotification? fromJson(String id, Map<String, Object?> json) {
    final titles = _texts(json['title']);
    final at = DateTime.tryParse(json['at'] as String? ?? '');
    if (titles.isEmpty || at == null) return null;
    return AppNotification(
      id: id,
      role: json['role'] as String?,
      titles: titles,
      bodies: _texts(json['body']),
      at: at.toLocal(),
      read: json['read'] == true,
      tone:
          NotificationTone.values
              .where((t) => t.name == json['tone'])
              .firstOrNull ??
          NotificationTone.neutral,
      link: NotificationLink.fromJson(json['link']),
    );
  }

  /// The inbox for [roleCode]: pulled notifications of that role (or of
  /// both roles), with the ones read on this phone but not yet sent marked
  /// read, newest first.
  static List<AppNotification> inbox(
    Iterable<AppNotification> pulled,
    Set<String> readHere,
    String roleCode,
  ) => [
    for (final n in pulled)
      if (n.role == null || n.role == roleCode)
        readHere.contains(n.id) ? n.markedRead() : n,
  ]..sort((a, b) => b.at.compareTo(a.at));
}
