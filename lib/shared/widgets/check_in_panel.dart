import 'package:material_ui/material_ui.dart';

import '../../core/i18n/generated/app_localizations.dart';
import '../../core/location/check_in.dart';
import '../../core/location/location_service.dart';

/// Where the rep checks in; picks the wording.
enum CheckInPlace { clinic, pharmacy }

/// Check-in step shared by doctor visits, deliveries and pharmacy visits:
/// the button, the location problems, and the reason asked for outside the
/// zone. Keys start with [keyPrefix] (`<prefix>.checkIn`, `.farReason`...).
class CheckInPanel extends StatefulWidget {
  const CheckInPanel({
    super.key,
    required this.keyPrefix,
    required this.place,
    required this.radiusM,
    required this.locating,
    required this.far,
    required this.problem,
    required this.hasPin,
    required this.onCheckIn,
    required this.onConfirmFar,
    required this.onCancelFar,
    required this.onOpenSettings,
  });

  final String keyPrefix;
  final CheckInPlace place;
  final int radiusM;
  final bool locating;
  final FarCheckIn? far;
  final LocationResult? problem;

  /// False when the place has no map pin (then no distance is recorded).
  final bool hasPin;
  final VoidCallback onCheckIn;
  final ValueChanged<String> onConfirmFar;
  final VoidCallback onCancelFar;
  final VoidCallback onOpenSettings;

  @override
  State<CheckInPanel> createState() => _CheckInPanelState();
}

class _CheckInPanelState extends State<CheckInPanel> {
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Key _key(String name) => Key('${widget.keyPrefix}.$name');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final far = widget.far;
    final problem = widget.problem;
    final pharmacy = widget.place == CheckInPlace.pharmacy;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.checkInTitle, style: theme.textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(l10n.checkInHelp),
        if (!widget.hasPin) ...[
          const SizedBox(height: 8),
          Text(
            pharmacy ? l10n.checkInNoPinPharmacy : l10n.checkInNoPin,
            style: theme.textTheme.bodySmall,
          ),
        ],
        const SizedBox(height: 16),
        if (widget.locating)
          Row(
            key: _key('locating'),
            children: [
              const SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: 12),
              Text(l10n.checkInLocating),
            ],
          )
        else if (far != null)
          Card(
            key: _key('far'),
            color: theme.colorScheme.errorContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    pharmacy
                        ? l10n.checkInFarPharmacy(
                            far.distanceM.round(),
                            widget.radiusM,
                          )
                        : l10n.checkInFar(
                            far.distanceM.round(),
                            widget.radiusM,
                          ),
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(l10n.checkInFarHelp),
                  const SizedBox(height: 12),
                  TextField(
                    key: _key('farReason'),
                    controller: _reason,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: l10n.checkInFarReason,
                      border: const OutlineInputBorder(),
                      filled: true,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      TextButton(
                        onPressed: widget.onCancelFar,
                        child: Text(l10n.checkInTryAgain),
                      ),
                      const Spacer(),
                      FilledButton(
                        key: _key('farConfirm'),
                        onPressed: _reason.text.trim().isEmpty
                            ? null
                            : () => widget.onConfirmFar(_reason.text),
                        child: Text(l10n.checkInAnyway),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          )
        else ...[
          if (problem != null) ...[
            Card(
              key: _key('problem'),
              child: ListTile(
                leading: const Icon(Icons.location_off),
                title: Text(switch (problem) {
                  LocationDenied(permanently: true) =>
                    l10n.checkInDeniedForever,
                  LocationDenied() => l10n.checkInDenied,
                  LocationOff() => l10n.checkInOff,
                  _ => l10n.checkInUnavailable,
                }),
              ),
            ),
            if (problem is LocationDenied && problem.permanently)
              TextButton(
                key: _key('openSettings'),
                onPressed: widget.onOpenSettings,
                child: Text(l10n.checkInOpenSettings),
              ),
            const SizedBox(height: 8),
          ],
          FilledButton.icon(
            key: _key('checkIn'),
            onPressed: widget.onCheckIn,
            icon: const Icon(Icons.my_location),
            label: Text(
              problem == null ? l10n.checkInButton : l10n.checkInTryAgain,
            ),
          ),
        ],
      ],
    );
  }
}

/// The check-in once done: time and distance, and a warning when it is
/// flagged for the supervisor. Keys `<prefix>.checkedIn`, `<prefix>.flagged`.
class CheckedInCard extends StatelessWidget {
  const CheckedInCard({
    super.key,
    required this.keyPrefix,
    required this.place,
    required this.checkIn,
  });

  final String keyPrefix;
  final CheckInPlace place;
  final CheckIn checkIn;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final at = checkIn.at.toLocal();
    final time =
        '${at.hour.toString().padLeft(2, '0')}:'
        '${at.minute.toString().padLeft(2, '0')}';
    final distance = checkIn.distanceM?.round();
    return Card(
      key: Key('$keyPrefix.checkedIn'),
      color: checkIn.flagged
          ? theme.colorScheme.errorContainer
          : theme.colorScheme.secondaryContainer,
      child: ListTile(
        leading: const Icon(Icons.verified_user_outlined),
        title: Text(
          distance == null
              ? l10n.checkInDoneNoPin(time)
              : place == CheckInPlace.pharmacy
              ? l10n.checkInDonePharmacy(time, distance)
              : l10n.checkInDone(time, distance),
        ),
        subtitle: checkIn.flagged
            ? Text(
                [
                  if (checkIn.farReason != null) l10n.checkInFlagged,
                  if (checkIn.mocked) l10n.checkInMocked,
                ].join('\n'),
                key: Key('$keyPrefix.flagged'),
              )
            : null,
      ),
    );
  }
}
