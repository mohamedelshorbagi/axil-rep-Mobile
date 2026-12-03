// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Field app';

  @override
  String get loading => 'Loading…';

  @override
  String get signInTitle => 'Sign in';

  @override
  String get signInSubtitle =>
      'Use the email or mobile number your company registered for you.';

  @override
  String get identifierLabel => 'Email or mobile number';

  @override
  String get passwordLabel => 'Password';

  @override
  String get signInButton => 'Sign in';

  @override
  String get fieldRequired => 'Required';

  @override
  String get errorInvalidCredentials =>
      'Wrong email, mobile number or password.';

  @override
  String get errorTooManyAttempts =>
      'Too many attempts. Wait a minute and try again.';

  @override
  String get errorNetwork =>
      'No connection to the server. Check your internet and try again.';

  @override
  String get errorNotFieldUser =>
      'This account is not a medical rep or sales rep account.';

  @override
  String get errorUnexpected => 'Something went wrong. Try again.';

  @override
  String get tabToday => 'Today';

  @override
  String get tabPlan => 'Plan';

  @override
  String get tabDoctors => 'Doctors';

  @override
  String get tabSamples => 'Samples';

  @override
  String get tabPharmacies => 'Pharmacies';

  @override
  String get tabDeliveries => 'Deliveries';

  @override
  String get tabReturns => 'Returns';

  @override
  String get tabMore => 'More';

  @override
  String get comingSoon => 'This screen arrives in a later update.';

  @override
  String get roleMedical => 'Medical rep';

  @override
  String get roleSales => 'Sales rep';

  @override
  String get workingAs => 'Working as';

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutConfirmTitle => 'Sign out?';

  @override
  String get signOutConfirmBody =>
      'Your session is removed from this phone. Sign in again to keep working.';

  @override
  String get cancel => 'Cancel';

  @override
  String get mockBanner => 'Demo data';
}
