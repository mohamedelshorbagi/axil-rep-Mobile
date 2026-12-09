import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/generated/app_localizations.dart';
import '../../../shared/widgets/info_banner.dart';
import '../bloc/new_expense_cubit.dart';
import '../data/work_models.dart';
import 'expenses_screen.dart' show expenseTypeLabel;

/// New expense (F-07): type, amount, day, an optional note and the
/// receipt photo. Saved on the phone and sent to the manager for approval.
class NewExpenseScreen extends StatelessWidget {
  const NewExpenseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tag = Localizations.localeOf(context).toLanguageTag();
    final theme = Theme.of(context);
    final cubit = context.read<NewExpenseCubit>();
    return BlocBuilder<NewExpenseCubit, NewExpenseState>(
      builder: (context, state) {
        final problems = state.showProblems
            ? state.problems
            : const <ExpenseProblem>{};
        final receipt = state.receipt;
        return Scaffold(
          appBar: AppBar(title: Text(l10n.expenseNew)),
          body: ListView(
            key: const Key('expense.form'),
            padding: const EdgeInsets.all(16),
            children: [
              DropdownButtonFormField<ExpenseType>(
                key: const Key('expense.type'),
                initialValue: state.type,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: l10n.expenseType,
                  border: const OutlineInputBorder(),
                  errorText: problems.contains(ExpenseProblem.type)
                      ? l10n.expenseNeedType
                      : null,
                ),
                items: [
                  for (final t in ExpenseType.values)
                    DropdownMenuItem(
                      key: Key('expense.type.${t.name}'),
                      value: t,
                      child: Text(expenseTypeLabel(l10n, t)),
                    ),
                ],
                onChanged: cubit.setType,
              ),
              const SizedBox(height: 16),
              TextField(
                key: const Key('expense.amount'),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                onChanged: cubit.setAmount,
                decoration: InputDecoration(
                  labelText: l10n.expenseAmount,
                  border: const OutlineInputBorder(),
                  errorText: problems.contains(ExpenseProblem.amount)
                      ? l10n.expenseNeedAmount
                      : null,
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                key: const Key('expense.date'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  alignment: AlignmentDirectional.centerStart,
                ),
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: state.date,
                    firstDate: cubit.earliest,
                    lastDate: cubit.today,
                  );
                  if (picked != null) cubit.setDate(picked);
                },
                icon: const Icon(Icons.event_outlined),
                label: Text(
                  l10n.expenseDate(DateFormat.yMMMEd(tag).format(state.date)),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                key: const Key('expense.note'),
                onChanged: cubit.setNote,
                minLines: 2,
                maxLines: 4,
                maxLength: 300,
                decoration: InputDecoration(
                  labelText: l10n.expenseNote,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              Text(l10n.expenseReceipt, style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              if (receipt != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.memory(
                    Uint8List.fromList(receipt.bytes),
                    key: const Key('expense.receiptPreview'),
                    height: 160,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => ListTile(
                      leading: const Icon(Icons.check_circle_outline),
                      title: Text(l10n.returnPhotoAdded),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
              OutlinedButton.icon(
                key: const Key('expense.receipt'),
                onPressed: cubit.takeReceipt,
                icon: const Icon(Icons.photo_camera_outlined),
                label: Text(
                  receipt == null
                      ? l10n.deliveryTakePhoto
                      : l10n.deliveryRetake,
                ),
              ),
              if (problems.contains(ExpenseProblem.receipt)) ...[
                const SizedBox(height: 8),
                InfoBanner(
                  text: l10n.expenseNeedReceipt,
                  textKey: const Key('expense.needReceipt'),
                  tone: BannerTone.error,
                ),
              ],
              if (state.cameraDenied) ...[
                const SizedBox(height: 8),
                InfoBanner(
                  text: l10n.deliveryCameraDenied,
                  textKey: const Key('expense.cameraDenied'),
                  tone: BannerTone.error,
                ),
              ],
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: FilledButton.icon(
                key: const Key('expense.send'),
                onPressed: state.sending || state.sent
                    ? null
                    : () => _send(context),
                icon: const Icon(Icons.send),
                label: Text(l10n.expenseSend),
              ),
            ),
          ),
        );
      },
    );
  }

  static Future<void> _send(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    if (await context.read<NewExpenseCubit>().send()) {
      navigator.pop();
      messenger.showSnackBar(SnackBar(content: Text(l10n.expenseSent)));
    }
  }
}
