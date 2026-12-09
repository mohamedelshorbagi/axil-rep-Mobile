part of 'mock_backend.dart';

// Notification inbox side of the mock (AXILR-121). PROPOSED contract
// (docs/INTEGRATION.md) until axil-rep-BE has a notification service.

/// Invented notifications: id, role, minutes ago, tone, read, link, English
/// title and body, Arabic title and body.
const List<
  (
    String,
    String,
    int,
    String,
    bool,
    Map<String, String>?,
    String,
    String,
    String,
    String,
  )
>
_demoNotifications = [
  (
    'n-visit',
    'medical_rep',
    25,
    'info',
    false,
    {'type': 'visit', 'id': 'hist-1', 'doctorId': 'doc-hany'},
    'Your manager commented on a visit',
    'Visit to Dr. Hany Fawzy: good discussion, keep the follow-up.',
    'علّق مديرك على زيارة',
    'زيارة د. هاني فوزي: نقاش جيد، استمر في المتابعة.',
  ),
  (
    'n-plan',
    'medical_rep',
    180,
    'good',
    false,
    {'type': 'plan'},
    'Your weekly plan was approved',
    'Your manager approved the plan for this week.',
    'تم اعتماد خطتك الأسبوعية',
    'اعتمد مديرك خطة هذا الأسبوع.',
  ),
  (
    'n-expense',
    'medical_rep',
    1500,
    'bad',
    false,
    {'type': 'expenses'},
    'Expense sent back',
    'Hospitality EGP 850: the receipt is not readable.',
    'أُعيد مصروف إليك',
    'ضيافة 850 ج.م: الإيصال غير واضح.',
  ),
  (
    'n-joint',
    'medical_rep',
    4400,
    'neutral',
    true,
    null,
    'Joint visit confirmed',
    'Your manager joins your visits on Thursday.',
    'تم تأكيد الزيارة المشتركة',
    'ينضم مديرك إلى زياراتك يوم الخميس.',
  ),
  (
    'n-ready',
    'sales_rep',
    40,
    'warn',
    false,
    {'type': 'deliveries'},
    '2 orders ready for you to deliver',
    'Zamzam and Ebn Sina pharmacies',
    'طلبان جاهزان للتوصيل',
    'صيدليتا زمزم وابن سينا',
  ),
  (
    'n-ret-ok',
    'sales_rep',
    300,
    'good',
    false,
    {'type': 'returns'},
    'Return R-2199 approved',
    'Replace with Gastrimed · Al-Nour',
    'تم اعتماد المرتجع R-2199',
    'استبدال بـ Gastrimed · النور',
  ),
  (
    'n-ret-no',
    'sales_rep',
    1700,
    'bad',
    true,
    {'type': 'returns'},
    'Return R-2194 rejected',
    'Expiry is next month; not yet expired.',
    'رُفض المرتجع R-2194',
    'الصلاحية الشهر القادم؛ لم تنتهِ بعد.',
  ),
];

extension on MockBackend {
  void _seedNotifications() {
    final now = _clock();
    for (final (id, role, ago, tone, read, link, en, enBody, ar, arBody)
        in _demoNotifications) {
      _changes.add(
        _notification(id, {
          'role': role,
          'at': now.subtract(Duration(minutes: ago)).toUtc().toIso8601String(),
          'tone': tone,
          'read': read,
          'link': ?link,
          'title': {'en': en, 'ar': ar},
          'body': {'en': enBody, 'ar': arBody},
        }),
      );
    }
  }

  Map<String, Object?> _notification(String id, Map<String, Object?> data) => {
    'entity': 'notification',
    'id': id,
    'deleted': false,
    'data': data,
  };

  /// The latest data of notification [id], from the change log.
  Map<String, Object?>? _notificationData(String id) {
    for (final c in _changes.reversed) {
      if (c['entity'] == 'notification' && c['id'] == id) {
        return c['data'] as Map<String, Object?>?;
      }
    }
    return null;
  }

  /// Reading marks the notifications read; a push id is just accepted.
  Map<String, Object?>? _notificationChange(
    String kind,
    Map<String, Object?> payload,
  ) {
    if (kind != 'notification.read') return null;
    final ids = [
      for (final id in payload['ids'] as List<Object?>? ?? const [])
        if (id is String && _notificationData(id) != null) id,
    ];
    if (ids.isEmpty) return null;
    // One change per notification; the last one is returned to the caller.
    for (final id in ids.take(ids.length - 1)) {
      _changes.add(
        _notification(id, {..._notificationData(id)!, 'read': true}),
      );
    }
    final last = ids.last;
    return _notification(last, {..._notificationData(last)!, 'read': true});
  }
}
