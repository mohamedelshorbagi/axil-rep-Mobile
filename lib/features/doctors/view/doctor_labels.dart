import '../../../core/i18n/generated/app_localizations.dart';
import '../data/doctor_models.dart';

String doctorTitleLabel(AppLocalizations l10n, DoctorTitle t) => switch (t) {
  DoctorTitle.prof => l10n.doctorTitleProf,
  DoctorTitle.aprof => l10n.doctorTitleAprof,
  DoctorTitle.lect => l10n.doctorTitleLect,
  DoctorTitle.cons => l10n.doctorTitleCons,
  DoctorTitle.spec => l10n.doctorTitleSpec,
  DoctorTitle.res => l10n.doctorTitleRes,
  DoctorTitle.gp => l10n.doctorTitleGp,
};

String patientLoadLabel(AppLocalizations l10n, PatientLoad p) => switch (p) {
  PatientLoad.a => l10n.doctorPatientsA,
  PatientLoad.b => l10n.doctorPatientsB,
  PatientLoad.c => l10n.doctorPatientsC,
  PatientLoad.d => l10n.doctorPatientsD,
};

String yesNo(AppLocalizations l10n, bool v) =>
    v ? l10n.doctorYes : l10n.doctorNo;

/// Keeps a phone number or a time range left to right inside Arabic text.
String ltrIsolate(String s) =>
    '${String.fromCharCode(0x2066)}$s${String.fromCharCode(0x2069)}';
