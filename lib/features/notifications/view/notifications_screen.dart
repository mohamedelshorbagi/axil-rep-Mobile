import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/generated/app_localizations.dart';
import '../../../core/theme/field_palette.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/field_card.dart';
import '../data/notification_models.dart';
import '../data/notification_repository.dart';

/// Opens the place a notification points to.
typedef OpenNotificationLink = void Function(
  BuildContext context,
  NotificationLink link,
);

/// When a notification arrived, said the short way.
String notificationAge(
  AppLocalizations l10n,
  Locale locale,
  DateTime at,
  DateTime now,
) {
  final diff = now.difference(at);
  if (diff.inMinutes < 1) return l10n.notificationJustNow;
  if (diff.inMinutes < 60) return l10n.notificationMinutesAgo(diff.inMinutes);
  final today = DateTime(now.year, now.month, now.day);
  if (!at.isBefore(today)) return l10n.notificationHoursAgo(diff.inHours);
  if (!at.isBefore(today.subtract(const Duration(days: 1)))) {
    return l10n.notificationYesterday;
  }
  return DateFormat.MMMd(locale.toLanguageTag()).format(at);
}

/// The rep's notification inbox (F-03): newest first, unread ones marked.
/// Tapping one marks it read and opens what it is about.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({
    super.key,
    required this.repository,
    required this.roleCode,
    this.onOpen,
    this.clock,
  });

  final NotificationRepository repository;

  /// `medical_rep` or `sales_rep`.
  final String roleCode;
  final OpenNotificationLink? onOpen;

  /// Injected in tests; defaults to [DateTime.now].
  final DateTime Function()? clock;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late final Stream<List<AppNotification>> _inbox = widget.repository
      .watchInbox(widget.roleCode);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final now = widget.clock ?? DateTime.now;
    final repository = widget.repository;
    return StreamBuilder<List<AppNotification>>(
      stream: _inbox,
      builder: (context, snap) {
        final list = snap.data ?? const <AppNotification>[];
        final unread = list.where((n) => !n.read).toList();
        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.notificationsTitle),
            actions: [
              if (unread.isNotEmpty)
                IconButton(
                  key: const Key('notifications.readAll'),
                  tooltip: l10n.notificationsReadAll,
                  icon: const Icon(Icons.done_all),
                  onPressed: () => repository.markRead(unread, now()),
                ),
            ],
          ),
          body: !snap.hasData
              ? const SizedBox.shrink()
              : list.isEmpty
              ? EmptyState(
                  key: const Key('notifications.empty'),
                  icon: Icons.notifications_none,
                  title: l10n.notificationsEmpty,
                  message: l10n.notificationsEmptyHelp,
                )
              : ListView(
                  key: const Key('notifications.list'),
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  children: [
                    if (unread.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Text(
                          l10n.notificationsUnread(unread.length),
                          key: const Key('notifications.unreadCount'),
                          style: TextStyle(
                            fontSize: 13,
                            color: context.palette.ink6,
                          ),
                        ),
                      ),
                    for (final n in list)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _NotificationCard(
                          n: n,
                          now: now(),
                          onTap: () {
                            repository.markRead([n], now());
                            if ((n.link, widget.onOpen) case (
                              final link?,
                              final open?,
                            )) {
                              open(context, link);
                            }
                          },
                        ),
                      ),
                  ],
                ),
        );
      },
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.n,
    required this.now,
    required this.onTap,
  });

  final AppNotification n;
  final DateTime now;
  final VoidCallback onTap;

  static IconData _icon(AppNotification n) => switch (n.link?.target) {
    NotificationTarget.visit => Icons.medical_services_outlined,
    NotificationTarget.plan => Icons.event_note_outlined,
    NotificationTarget.deliveries => Icons.local_shipping_outlined,
    NotificationTarget.returns => Icons.assignment_return_outlined,
    NotificationTarget.expenses => Icons.receipt_long_outlined,
    NotificationTarget.targets => Icons.track_changes_outlined,
    null => Icons.notifications_none,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final p = context.palette;
    final (fg, bg) = switch (n.tone) {
      NotificationTone.good => (p.green, p.greenBg),
      NotificationTone.warn => (p.amberInk, p.amberBg),
      NotificationTone.bad => (p.red, p.redBg),
      NotificationTone.info => (p.blue, p.blueBg),
      NotificationTone.neutral => (p.ink7, p.line2),
    };
    final body = n.body(locale);
    return FieldCard(
      key: Key('notifications.item.${n.id}'),
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(_icon(n), size: 20, color: fg),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  n.title(locale),
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: n.read ? FontWeight.w500 : FontWeight.w700,
                    color: p.ink,
                  ),
                ),
                if (body.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(body, style: TextStyle(fontSize: 13, color: p.ink6)),
                ],
                const SizedBox(height: 4),
                Text(
                  notificationAge(l10n, locale, n.at, now),
                  style: TextStyle(fontSize: 12, color: p.ink4),
                ),
              ],
            ),
          ),
          if (!n.read)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 8, top: 4),
              child: Semantics(
                label: l10n.notificationUnreadLabel,
                child: Container(
                  key: Key('notifications.item.${n.id}.unread'),
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: p.pri,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// App-bar bell with the unread count; opens the inbox.
class NotificationsBell extends StatefulWidget {
  const NotificationsBell({
    super.key,
    required this.repository,
    required this.roleCode,
    required this.onPressed,
  });

  final NotificationRepository repository;
  final String roleCode;
  final VoidCallback onPressed;

  @override
  State<NotificationsBell> createState() => _NotificationsBellState();
}

class _NotificationsBellState extends State<NotificationsBell> {
  late Stream<int> _unread = widget.repository.watchUnread(widget.roleCode);

  @override
  void didUpdateWidget(NotificationsBell old) {
    super.didUpdateWidget(old);
    if (old.roleCode != widget.roleCode) {
      _unread = widget.repository.watchUnread(widget.roleCode);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return StreamBuilder<int>(
      stream: _unread,
      builder: (context, snap) {
        final count = snap.data ?? 0;
        return IconButton(
          key: const Key('notifications.bell'),
          tooltip: l10n.notificationsBell(count),
          onPressed: widget.onPressed,
          icon: Badge(
            key: const Key('notifications.badge'),
            isLabelVisible: count > 0,
            label: Text('$count'),
            child: const Icon(Icons.notifications_none),
          ),
        );
      },
    );
  }
}
