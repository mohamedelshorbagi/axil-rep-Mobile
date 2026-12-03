import 'package:material_ui/material_ui.dart';

import '../../core/auth/field_role.dart';
import '../../core/config/company_config.dart';
import '../../core/i18n/generated/app_localizations.dart';

/// Bottom tabs of the field app. The set per role follows the MedicalTech V1
/// prototype: sales rep Today, Pharmacies, Deliveries, Returns, More (as in
/// the prototype); medical rep Today, Plan, Doctors, Samples, More (taken
/// from the prototype's medical rep screens).
enum ShellTab {
  today(Icons.today_outlined),
  plan(Icons.event_note_outlined),
  doctors(Icons.medical_services_outlined),
  samples(Icons.inventory_2_outlined),
  pharmacies(Icons.storefront_outlined),
  deliveries(Icons.local_shipping_outlined),
  returns(Icons.assignment_return_outlined),
  more(Icons.more_horiz);

  const ShellTab(this.icon);

  final IconData icon;

  /// Tabs for [role]. Today and More are always there; a tab whose module
  /// the company switched off in its config (`modules.<tab name>`) is left
  /// out.
  static List<ShellTab> forRole(
    FieldRole role, {
    CompanyConfig config = CompanyConfig.neutral,
  }) {
    final all = switch (role) {
      FieldRole.medical => const [today, plan, doctors, samples, more],
      FieldRole.sales => const [today, pharmacies, deliveries, returns, more],
    };
    return [
      for (final t in all)
        if (t == today || t == more || config.isModuleOn(t.name)) t,
    ];
  }

  String label(AppLocalizations l10n) => switch (this) {
    today => l10n.tabToday,
    plan => l10n.tabPlan,
    doctors => l10n.tabDoctors,
    samples => l10n.tabSamples,
    pharmacies => l10n.tabPharmacies,
    deliveries => l10n.tabDeliveries,
    returns => l10n.tabReturns,
    more => l10n.tabMore,
  };
}

String roleLabel(AppLocalizations l10n, FieldRole role) => switch (role) {
  FieldRole.medical => l10n.roleMedical,
  FieldRole.sales => l10n.roleSales,
};
