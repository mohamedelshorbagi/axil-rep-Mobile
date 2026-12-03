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

  @override
  String get syncCentre => 'Sync centre';

  @override
  String get syncAllDone => 'Everything is synced.';

  @override
  String syncPendingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes waiting to send',
      one: '1 change waiting to send',
    );
    return '$_temp0';
  }

  @override
  String syncNeedsReview(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes need your review',
      one: '1 change needs your review',
    );
    return '$_temp0';
  }

  @override
  String get syncNow => 'Sync now';

  @override
  String get syncSyncing => 'Syncing…';

  @override
  String get syncOffline =>
      'No connection. Your changes are safe on this phone and will be sent automatically.';

  @override
  String get syncServerError =>
      'The server did not respond. The app will retry automatically.';

  @override
  String get syncSessionExpired =>
      'Your session has ended. Sign in again to send your changes; they stay on this phone.';

  @override
  String get syncSignInAgain => 'Sign in again';

  @override
  String syncLastSynced(String time) {
    return 'Last synced $time';
  }

  @override
  String get syncNeverSynced => 'Not synced yet';

  @override
  String get syncStatusPending => 'Waiting to send';

  @override
  String get syncStatusConflict => 'Changed on the server';

  @override
  String get syncStatusRejected => 'Refused by the server';

  @override
  String syncAttempts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count failed attempts',
      one: '1 failed attempt',
    );
    return '$_temp0';
  }

  @override
  String get syncYourVersion => 'Your version';

  @override
  String get syncServerVersion => 'Server version';

  @override
  String get syncKeepMine => 'Keep mine';

  @override
  String get syncUseServer => 'Use server version';

  @override
  String get syncDiscard => 'Discard';

  @override
  String syncReason(String reason) {
    return 'Reason: $reason';
  }

  @override
  String get syncDemoTitle => 'Demo tools';

  @override
  String get syncDemoAdd => 'Add demo change';

  @override
  String get syncDemoConflict => 'Add demo conflict';

  @override
  String get syncDemoReject => 'Add demo rejection';

  @override
  String signOutUnsyncedWarning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count changes have not been sent yet and will be deleted from this phone.',
      one:
          '1 change has not been sent yet and will be deleted from this phone.',
    );
    return '$_temp0';
  }

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'Phone setting';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'العربية';
}
