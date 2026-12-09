import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' show DateFormat, NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/generated/app_localizations.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/menu_row.dart';
import '../../../shared/widgets/status_chip.dart';
import '../bloc/new_expense_cubit.dart';
import '../data/work_models.dart';
import '../work_services.dart';
import 'new_expense_screen.dart';

String expenseTypeLabel(AppLocalizations l10n, ExpenseType t) => switch (t) {
  ExpenseType.fuel => l10n.expenseFuel,
  ExpenseType.transport => l10n.expenseTransport,
  ExpenseType.parking => l10n.expenseParking,
  ExpenseType.hospitality => l10n.expenseHospitality,
  ExpenseType.conference => l10n.expenseConference,
  ExpenseType.other => l10n.expenseOther,
};

/// "EGP 1,250.50" in the rep's language.
String egp(AppLocalizations l10n, String tag, num v) =>
    l10n.egp(NumberFormat('#,##0.##', tag).format(v));

/// Expenses (F-06): what the rep asked to be paid back and where each one
/// stands. The money is paid outside the app.
class ExpensesScreen extends StatelessWidget {
  const ExpensesScreen({super.key, required this.services, this.clock});

  final WorkServices services;

  /// Injected in tests; defaults to [DateTime.now].
  final DateTime Function()? clock;

  void _new(BuildContext context) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => BlocProvider(
        create: (_) => NewExpenseCubit(
          repo: services.repository,
          camera: services.camera,
          clock: clock,
        ),
        child: const NewExpenseScreen(),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tag = Localizations.localeOf(context).toLanguageTag();
    return Scaffold(
      appBar: AppBar(
        title: ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.expensesTitle),
          subtitle: Text(l10n.expensesPaidOutside),
        ),
        actions: [
          IconButton(
            key: const Key('expenses.add'),
            tooltip: l10n.expenseNew,
            onPressed: () => _new(context),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: StreamBuilder<List<Expense>>(
        stream: services.repository.watchExpenses(),
        builder: (context, snap) {
          final list = snap.data;
          if (list == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView(
            key: const Key('expenses.list'),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              if (list.isEmpty)
                EmptyState(
                  key: const Key('expenses.empty'),
                  icon: Icons.receipt_long_outlined,
                  title: l10n.expensesEmpty,
                )
              else
                MenuList(
                  children: [
                    for (final e in list)
                      MenuRow(
                        key: Key('expenses.item.${e.id}'),
                        icon: Icons.receipt_long_outlined,
                        title:
                            '${expenseTypeLabel(l10n, e.type)} · '
                            '${egp(l10n, tag, e.amount)}',
                        subtitle: [
                          DateFormat.MMMEd(tag).format(DateTime.parse(e.date)),
                          ?e.reason,
                        ].join(' · '),
                        trailing: _StatusChip(status: e.status, id: e.id),
                      ),
                  ],
                ),
            ],
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            key: const Key('expenses.new'),
            onPressed: () => _new(context),
            icon: const Icon(Icons.add),
            label: Text(l10n.expenseNew),
          ),
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status, required this.id});

  final ExpenseStatus status;
  final String id;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (text, tone, icon) = switch (status) {
      ExpenseStatus.sending => (
        l10n.doctorVisitWaiting,
        ChipTone.amber,
        Icons.cloud_upload_outlined,
      ),
      ExpenseStatus.pending => (
        l10n.expensePending,
        ChipTone.neutral,
        Icons.schedule,
      ),
      ExpenseStatus.approved => (
        l10n.expenseApproved,
        ChipTone.green,
        Icons.check_circle_outline,
      ),
      ExpenseStatus.rejected => (
        l10n.expenseRejected,
        ChipTone.red,
        Icons.cancel_outlined,
      ),
    };
    return StatusChip(
      text: text,
      tone: tone,
      icon: icon,
      textKey: Key('expenses.item.$id.status'),
    );
  }
}
