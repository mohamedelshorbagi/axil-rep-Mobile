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

  @override
  String planWeekOf(String range) {
    return 'Week of $range';
  }

  @override
  String planNoPlanTitle(String range) {
    return 'No plan yet for $range';
  }

  @override
  String get planNoPlanBody =>
      'Your manager reviews it before the week starts.';

  @override
  String get planAutoOptions => 'Automatic options';

  @override
  String get planAutoOptionsSub => 'Routes by road distance and visit hours';

  @override
  String get planFromScratch => 'Build from scratch';

  @override
  String get planFromScratchSub => 'Pick doctors day by day';

  @override
  String get planStatusDraft =>
      'Draft saved on this phone. Submit it for approval.';

  @override
  String get planStatusDraftResubmit =>
      'Changes saved on this phone. Submit again to send them.';

  @override
  String get planStatusWaitingToSend =>
      'Submitted. It will be sent when you have a connection.';

  @override
  String get planStatusSubmitted =>
      'Waiting for your manager. You can still edit until they decide.';

  @override
  String get planStatusApproved => 'Approved. Locked for editing.';

  @override
  String get planStatusRejected => 'Sent back by your manager';

  @override
  String planVisitCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count visits',
      one: '1 visit',
      zero: 'No visits',
    );
    return '$_temp0';
  }

  @override
  String get planStatVisits => 'visits';

  @override
  String get planStatDoctors => 'doctors';

  @override
  String get planStatOffHours => 'off-hours';

  @override
  String get dayTypeField => 'Field';

  @override
  String get dayTypeTraining => 'Training';

  @override
  String get dayTypeLeave => 'Leave';

  @override
  String get dayTypeMeeting => 'Meeting';

  @override
  String get planEdit => 'Edit';

  @override
  String get planSubmit => 'Submit';

  @override
  String get planResubmit => 'Submit again';

  @override
  String get planEditTitle => 'Edit plan';

  @override
  String get planEditSaved => 'Changes save on this phone';

  @override
  String get planDayType => 'Day type';

  @override
  String get planNoVisitsDayType =>
      'No visits this day. Coverage targets ignore it.';

  @override
  String get planNoVisitsYet => 'No visits yet.';

  @override
  String get planAddVisit => 'Add doctor or pharmacy';

  @override
  String planAllowed(String window) {
    return 'Allowed $window';
  }

  @override
  String get planOutsideHours => 'Outside allowed hours';

  @override
  String planRemoved(String name) {
    return 'Removed $name';
  }

  @override
  String get planUndo => 'Undo';

  @override
  String get planAllAdded => 'All your doctors are already on this day.';

  @override
  String get planNoAccounts =>
      'Your doctors have not arrived yet. Sync when you have a connection.';

  @override
  String get planChangeTime => 'Change time';

  @override
  String get planRemove => 'Remove';

  @override
  String get planReviewTitle => 'Review and submit';

  @override
  String get planReviewOffHours => 'Visits outside allowed hours';

  @override
  String get planReviewOffHoursHelp =>
      'Give a reason for each one; your manager sees it.';

  @override
  String get planReasonLabel => 'Reason';

  @override
  String get planReviewEmpty => 'Add at least one visit before submitting.';

  @override
  String get planSent => 'Sent to your manager';

  @override
  String planOption(int n) {
    return 'Option $n';
  }

  @override
  String get planKm => 'km';

  @override
  String get planHours => 'hours';

  @override
  String get planSelected => 'Selected';

  @override
  String get planUseOption => 'Use this option';

  @override
  String get planOptionsHint =>
      'A good route, not a perfect one. You can change any visit after choosing.';

  @override
  String get planOptionsOffline =>
      'Route options need a connection. Try again when you are online, or build the plan yourself.';

  @override
  String get planRetry => 'Try again';

  @override
  String get planDemoApprove => 'Demo: manager approves';

  @override
  String get planDemoReject => 'Demo: manager sends back';

  @override
  String get planDemoRejectReason =>
      'Please move one evening visit to the morning.';
}
