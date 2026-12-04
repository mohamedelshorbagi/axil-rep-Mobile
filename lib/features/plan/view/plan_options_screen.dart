import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/generated/app_localizations.dart';
import '../../../core/networking/api_client.dart';
import '../bloc/plan_cubit.dart';
import '../data/plan_models.dart';
import 'plan_editor_screen.dart';

/// MR-03: routes the BE proposes; the chosen one becomes the draft.
class PlanOptionsScreen extends StatefulWidget {
  const PlanOptionsScreen({super.key});

  @override
  State<PlanOptionsScreen> createState() => _PlanOptionsScreenState();
}

class _PlanOptionsScreenState extends State<PlanOptionsScreen> {
  late Future<List<RouteOption>> _options = _load();
  String? _picked;

  /// Shortest road distance first, whatever order the BE sends (G6).
  Future<List<RouteOption>> _load() async =>
      [...await context.read<PlanCubit>().fetchOptions()]
        ..sort((a, b) => a.km.compareTo(b.km));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.planAutoOptions)),
      body: FutureBuilder<List<RouteOption>>(
        future: _options,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final options = snap.data;
          if (snap.hasError || options == null || options.isEmpty) {
            final offline = snap.error is NetworkException;
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.cloud_off, size: 40),
                    const SizedBox(height: 12),
                    Text(
                      offline ? l10n.planOptionsOffline : l10n.errorUnexpected,
                      key: const Key('plan.options.error'),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: () => setState(() => _options = _load()),
                      child: Text(l10n.planRetry),
                    ),
                  ],
                ),
              ),
            );
          }
          final picked = _picked ?? options.first.id;
          final chosen = options.firstWhere((o) => o.id == picked);
          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    for (final (i, o) in options.indexed)
                      Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: o.id == picked
                              ? BorderSide(
                                  color: Theme.of(context).colorScheme.primary,
                                  width: 2,
                                )
                              : BorderSide.none,
                        ),
                        child: InkWell(
                          key: Key('plan.option.${o.id}'),
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => setState(() => _picked = o.id),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        l10n.planOption(i + 1),
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium,
                                      ),
                                    ),
                                    if (o.id == picked)
                                      Chip(
                                        avatar: const Icon(Icons.check),
                                        label: Text(l10n.planSelected),
                                      ),
                                  ],
                                ),
                                if (i == 0 && options.length > 1)
                                  Text(
                                    l10n.planShortest,
                                    key: const Key('plan.option.shortest'),
                                    style: TextStyle(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                const SizedBox(height: 8),
                                Text(
                                  '${o.plan.visits.length} ${l10n.planStatVisits}'
                                  ' · ${o.km} ${l10n.planKm}'
                                  ' · ${o.hours} ${l10n.planHours}',
                                ),
                                const SizedBox(height: 4),
                                Text(o.note(locale)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(height: 8),
                    Text(l10n.planOptionsHint),
                  ],
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      key: const Key('plan.option.use'),
                      onPressed: () async {
                        final cubit = context.read<PlanCubit>();
                        final navigator = Navigator.of(context);
                        await cubit.useOption(chosen);
                        await navigator.pushReplacement(
                          MaterialPageRoute<void>(
                            builder: (_) => BlocProvider.value(
                              value: cubit,
                              child: const PlanEditorScreen(),
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.check),
                      label: Text(l10n.planUseOption),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
