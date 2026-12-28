import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// Generic app title used until the company config supplies the branded name.
  ///
  /// In en, this message translates to:
  /// **'Field app'**
  String get appTitle;

  /// Shown while the app starts.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInTitle;

  /// No description provided for @signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use the email or mobile number your company registered for you.'**
  String get signInSubtitle;

  /// No description provided for @identifierLabel.
  ///
  /// In en, this message translates to:
  /// **'Email or mobile number'**
  String get identifierLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @signInButton.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInButton;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get fieldRequired;

  /// No description provided for @errorInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Wrong email, mobile number or password.'**
  String get errorInvalidCredentials;

  /// No description provided for @errorTooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Wait a minute and try again.'**
  String get errorTooManyAttempts;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'No connection to the server. Check your internet and try again.'**
  String get errorNetwork;

  /// No description provided for @errorNotFieldUser.
  ///
  /// In en, this message translates to:
  /// **'This account is not a medical rep or sales rep account.'**
  String get errorNotFieldUser;

  /// No description provided for @errorUnexpected.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get errorUnexpected;

  /// No description provided for @tabToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get tabToday;

  /// No description provided for @tabPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get tabPlan;

  /// No description provided for @tabDoctors.
  ///
  /// In en, this message translates to:
  /// **'Doctors'**
  String get tabDoctors;

  /// No description provided for @tabSamples.
  ///
  /// In en, this message translates to:
  /// **'Samples'**
  String get tabSamples;

  /// No description provided for @tabPharmacies.
  ///
  /// In en, this message translates to:
  /// **'Pharmacies'**
  String get tabPharmacies;

  /// No description provided for @tabDeliveries.
  ///
  /// In en, this message translates to:
  /// **'Deliveries'**
  String get tabDeliveries;

  /// No description provided for @tabReturns.
  ///
  /// In en, this message translates to:
  /// **'Returns'**
  String get tabReturns;

  /// No description provided for @tabMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get tabMore;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'This screen arrives in a later update.'**
  String get comingSoon;

  /// No description provided for @roleMedical.
  ///
  /// In en, this message translates to:
  /// **'Medical rep'**
  String get roleMedical;

  /// No description provided for @roleSales.
  ///
  /// In en, this message translates to:
  /// **'Sales rep'**
  String get roleSales;

  /// No description provided for @workingAs.
  ///
  /// In en, this message translates to:
  /// **'Working as'**
  String get workingAs;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signOutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get signOutConfirmTitle;

  /// No description provided for @signOutConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Your session is removed from this phone. Sign in again to keep working.'**
  String get signOutConfirmBody;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @syncCentre.
  ///
  /// In en, this message translates to:
  /// **'Sync centre'**
  String get syncCentre;

  /// No description provided for @syncAllDone.
  ///
  /// In en, this message translates to:
  /// **'Everything is synced.'**
  String get syncAllDone;

  /// No description provided for @syncPendingCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change waiting to send} other{{count} changes waiting to send}}'**
  String syncPendingCount(int count);

  /// No description provided for @syncNeedsReview.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change needs your review} other{{count} changes need your review}}'**
  String syncNeedsReview(int count);

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNow;

  /// No description provided for @syncSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get syncSyncing;

  /// No description provided for @syncOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection. Your changes are safe on this phone and will be sent automatically.'**
  String get syncOffline;

  /// No description provided for @syncServerError.
  ///
  /// In en, this message translates to:
  /// **'The server did not respond. The app will retry automatically.'**
  String get syncServerError;

  /// No description provided for @syncSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has ended. Sign in again to send your changes; they stay on this phone.'**
  String get syncSessionExpired;

  /// No description provided for @syncSignInAgain.
  ///
  /// In en, this message translates to:
  /// **'Sign in again'**
  String get syncSignInAgain;

  /// No description provided for @syncLastSynced.
  ///
  /// In en, this message translates to:
  /// **'Last synced {time}'**
  String syncLastSynced(String time);

  /// No description provided for @syncNeverSynced.
  ///
  /// In en, this message translates to:
  /// **'Not synced yet'**
  String get syncNeverSynced;

  /// No description provided for @syncStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting to send'**
  String get syncStatusPending;

  /// No description provided for @syncStatusConflict.
  ///
  /// In en, this message translates to:
  /// **'Changed on the server'**
  String get syncStatusConflict;

  /// No description provided for @syncStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Refused by the server'**
  String get syncStatusRejected;

  /// No description provided for @syncAttempts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 failed attempt} other{{count} failed attempts}}'**
  String syncAttempts(int count);

  /// No description provided for @syncYourVersion.
  ///
  /// In en, this message translates to:
  /// **'Your version'**
  String get syncYourVersion;

  /// No description provided for @syncServerVersion.
  ///
  /// In en, this message translates to:
  /// **'Server version'**
  String get syncServerVersion;

  /// No description provided for @syncKeepMine.
  ///
  /// In en, this message translates to:
  /// **'Keep mine'**
  String get syncKeepMine;

  /// No description provided for @syncUseServer.
  ///
  /// In en, this message translates to:
  /// **'Use server version'**
  String get syncUseServer;

  /// No description provided for @syncDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get syncDiscard;

  /// No description provided for @syncReason.
  ///
  /// In en, this message translates to:
  /// **'Reason: {reason}'**
  String syncReason(String reason);

  /// No description provided for @syncDemoTitle.
  ///
  /// In en, this message translates to:
  /// **'Demo tools'**
  String get syncDemoTitle;

  /// No description provided for @syncDemoAdd.
  ///
  /// In en, this message translates to:
  /// **'Add demo change'**
  String get syncDemoAdd;

  /// No description provided for @syncDemoConflict.
  ///
  /// In en, this message translates to:
  /// **'Add demo conflict'**
  String get syncDemoConflict;

  /// No description provided for @syncDemoReject.
  ///
  /// In en, this message translates to:
  /// **'Add demo rejection'**
  String get syncDemoReject;

  /// No description provided for @signOutUnsyncedWarning.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change has not been sent yet and will be deleted from this phone.} other{{count} changes have not been sent yet and will be deleted from this phone.}}'**
  String signOutUnsyncedWarning(int count);

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// Follow the phone language.
  ///
  /// In en, this message translates to:
  /// **'Phone setting'**
  String get languageSystem;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// Always written in Arabic, the language own name.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// No description provided for @planWeekOf.
  ///
  /// In en, this message translates to:
  /// **'Week of {range}'**
  String planWeekOf(String range);

  /// No description provided for @planNoPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'No plan yet for {range}'**
  String planNoPlanTitle(String range);

  /// No description provided for @planNoPlanBody.
  ///
  /// In en, this message translates to:
  /// **'Your manager reviews it before the week starts.'**
  String get planNoPlanBody;

  /// No description provided for @planAutoOptions.
  ///
  /// In en, this message translates to:
  /// **'Automatic options'**
  String get planAutoOptions;

  /// No description provided for @planAutoOptionsSub.
  ///
  /// In en, this message translates to:
  /// **'Routes by road distance and visit hours'**
  String get planAutoOptionsSub;

  /// No description provided for @planFromScratch.
  ///
  /// In en, this message translates to:
  /// **'Build from scratch'**
  String get planFromScratch;

  /// No description provided for @planFromScratchSub.
  ///
  /// In en, this message translates to:
  /// **'Pick doctors day by day'**
  String get planFromScratchSub;

  /// No description provided for @planStatusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft saved on this phone. Submit it for approval.'**
  String get planStatusDraft;

  /// No description provided for @planStatusDraftResubmit.
  ///
  /// In en, this message translates to:
  /// **'Changes saved on this phone. Submit again to send them.'**
  String get planStatusDraftResubmit;

  /// No description provided for @planStatusWaitingToSend.
  ///
  /// In en, this message translates to:
  /// **'Submitted. It will be sent when you have a connection.'**
  String get planStatusWaitingToSend;

  /// No description provided for @planStatusSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your manager. You can still edit until they decide.'**
  String get planStatusSubmitted;

  /// No description provided for @planStatusApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved. Locked for editing.'**
  String get planStatusApproved;

  /// No description provided for @planStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Sent back by your manager'**
  String get planStatusRejected;

  /// No description provided for @planVisitCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No visits} =1{1 visit} other{{count} visits}}'**
  String planVisitCount(int count);

  /// No description provided for @planStatVisits.
  ///
  /// In en, this message translates to:
  /// **'visits'**
  String get planStatVisits;

  /// No description provided for @planStatDoctors.
  ///
  /// In en, this message translates to:
  /// **'doctors'**
  String get planStatDoctors;

  /// No description provided for @planStatOffHours.
  ///
  /// In en, this message translates to:
  /// **'off-hours'**
  String get planStatOffHours;

  /// No description provided for @dayTypeField.
  ///
  /// In en, this message translates to:
  /// **'Field'**
  String get dayTypeField;

  /// No description provided for @dayTypeTraining.
  ///
  /// In en, this message translates to:
  /// **'Training'**
  String get dayTypeTraining;

  /// No description provided for @dayTypeLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get dayTypeLeave;

  /// No description provided for @dayTypeMeeting.
  ///
  /// In en, this message translates to:
  /// **'Meeting'**
  String get dayTypeMeeting;

  /// No description provided for @planEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get planEdit;

  /// No description provided for @planSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get planSubmit;

  /// No description provided for @planResubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit again'**
  String get planResubmit;

  /// No description provided for @planEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit plan'**
  String get planEditTitle;

  /// No description provided for @planEditSaved.
  ///
  /// In en, this message translates to:
  /// **'Changes save on this phone'**
  String get planEditSaved;

  /// No description provided for @planDayType.
  ///
  /// In en, this message translates to:
  /// **'Day type'**
  String get planDayType;

  /// No description provided for @planNoVisitsDayType.
  ///
  /// In en, this message translates to:
  /// **'No visits this day. Coverage targets ignore it.'**
  String get planNoVisitsDayType;

  /// No description provided for @planNoVisitsYet.
  ///
  /// In en, this message translates to:
  /// **'No visits yet.'**
  String get planNoVisitsYet;

  /// No description provided for @planAddVisit.
  ///
  /// In en, this message translates to:
  /// **'Add doctor or pharmacy'**
  String get planAddVisit;

  /// No description provided for @planAllowed.
  ///
  /// In en, this message translates to:
  /// **'Allowed {window}'**
  String planAllowed(String window);

  /// No description provided for @planOutsideHours.
  ///
  /// In en, this message translates to:
  /// **'Outside allowed hours'**
  String get planOutsideHours;

  /// No description provided for @planRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed {name}'**
  String planRemoved(String name);

  /// No description provided for @planUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get planUndo;

  /// No description provided for @planAllAdded.
  ///
  /// In en, this message translates to:
  /// **'All your doctors are already on this day.'**
  String get planAllAdded;

  /// No description provided for @planNoAccounts.
  ///
  /// In en, this message translates to:
  /// **'Your doctors have not arrived yet. Sync when you have a connection.'**
  String get planNoAccounts;

  /// No description provided for @planChangeTime.
  ///
  /// In en, this message translates to:
  /// **'Change time'**
  String get planChangeTime;

  /// No description provided for @planRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get planRemove;

  /// No description provided for @planReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Review and submit'**
  String get planReviewTitle;

  /// No description provided for @planReviewOffHours.
  ///
  /// In en, this message translates to:
  /// **'Visits outside allowed hours'**
  String get planReviewOffHours;

  /// No description provided for @planReviewOffHoursHelp.
  ///
  /// In en, this message translates to:
  /// **'Give a reason for each one; your manager sees it.'**
  String get planReviewOffHoursHelp;

  /// No description provided for @planReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get planReasonLabel;

  /// No description provided for @planReviewEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add at least one visit before submitting.'**
  String get planReviewEmpty;

  /// No description provided for @planSent.
  ///
  /// In en, this message translates to:
  /// **'Sent to your manager'**
  String get planSent;

  /// No description provided for @planOption.
  ///
  /// In en, this message translates to:
  /// **'Option {n}'**
  String planOption(int n);

  /// No description provided for @planKm.
  ///
  /// In en, this message translates to:
  /// **'km'**
  String get planKm;

  /// No description provided for @planHours.
  ///
  /// In en, this message translates to:
  /// **'hours'**
  String get planHours;

  /// No description provided for @planSelected.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get planSelected;

  /// No description provided for @planUseOption.
  ///
  /// In en, this message translates to:
  /// **'Use this option'**
  String get planUseOption;

  /// No description provided for @planOptionsHint.
  ///
  /// In en, this message translates to:
  /// **'A good route, not a perfect one. You can change any visit after choosing.'**
  String get planOptionsHint;

  /// No description provided for @planOptionsOffline.
  ///
  /// In en, this message translates to:
  /// **'Route options need a connection. Try again when you are online, or build the plan yourself.'**
  String get planOptionsOffline;

  /// No description provided for @planRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get planRetry;

  /// No description provided for @planDemoApprove.
  ///
  /// In en, this message translates to:
  /// **'Demo: manager approves'**
  String get planDemoApprove;

  /// No description provided for @planDemoReject.
  ///
  /// In en, this message translates to:
  /// **'Demo: manager sends back'**
  String get planDemoReject;

  /// No description provided for @planDemoRejectReason.
  ///
  /// In en, this message translates to:
  /// **'Please move one evening visit to the morning.'**
  String get planDemoRejectReason;

  /// No description provided for @planThreeWeeks.
  ///
  /// In en, this message translates to:
  /// **'Three weeks'**
  String get planThreeWeeks;

  /// No description provided for @planLastWeek.
  ///
  /// In en, this message translates to:
  /// **'Last week'**
  String get planLastWeek;

  /// No description provided for @planThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get planThisWeek;

  /// No description provided for @planNextWeek.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get planNextWeek;

  /// No description provided for @planNoPlanShort.
  ///
  /// In en, this message translates to:
  /// **'No plan'**
  String get planNoPlanShort;

  /// No description provided for @planChipDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get planChipDraft;

  /// No description provided for @planChipSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get planChipSubmitted;

  /// No description provided for @planChipApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get planChipApproved;

  /// No description provided for @planChipRejected.
  ///
  /// In en, this message translates to:
  /// **'Sent back'**
  String get planChipRejected;

  /// No description provided for @planCopyWeek.
  ///
  /// In en, this message translates to:
  /// **'Copy this week'**
  String get planCopyWeek;

  /// No description provided for @planCopyWeekSub.
  ///
  /// In en, this message translates to:
  /// **'Same doctors and times as this week. Change what you need.'**
  String get planCopyWeekSub;

  /// No description provided for @planShortest.
  ///
  /// In en, this message translates to:
  /// **'Shortest route'**
  String get planShortest;

  /// No description provided for @planManagerEdited.
  ///
  /// In en, this message translates to:
  /// **'Your manager changed this plan'**
  String get planManagerEdited;

  /// No description provided for @planChangeAdded.
  ///
  /// In en, this message translates to:
  /// **'Added at {time}'**
  String planChangeAdded(String time);

  /// No description provided for @planChangeRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed (was {time})'**
  String planChangeRemoved(String time);

  /// No description provided for @planChangeMoved.
  ///
  /// In en, this message translates to:
  /// **'Moved from {from} to {to}'**
  String planChangeMoved(String from, String to);

  /// No description provided for @planGotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get planGotIt;

  /// No description provided for @planDemoEdit.
  ///
  /// In en, this message translates to:
  /// **'Demo: manager changes the plan'**
  String get planDemoEdit;

  /// No description provided for @todayNoVisits.
  ///
  /// In en, this message translates to:
  /// **'No visits scheduled today'**
  String get todayNoVisits;

  /// No description provided for @todayNoVisitsHelp.
  ///
  /// In en, this message translates to:
  /// **'Visits come from your approved weekly plan. You can still add an unplanned visit.'**
  String get todayNoVisitsHelp;

  /// No description provided for @todayProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} visits done'**
  String todayProgress(int done, int total);

  /// No description provided for @todayNext.
  ///
  /// In en, this message translates to:
  /// **'Next visit'**
  String get todayNext;

  /// No description provided for @todayStops.
  ///
  /// In en, this message translates to:
  /// **'Today\'s stops'**
  String get todayStops;

  /// No description provided for @greetMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning, {name}'**
  String greetMorning(String name);

  /// No description provided for @greetAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon, {name}'**
  String greetAfternoon(String name);

  /// No description provided for @greetEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening, {name}'**
  String greetEvening(String name);

  /// No description provided for @todayStopsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 stop} other{{count} stops}}'**
  String todayStopsCount(int count);

  /// No description provided for @visitStart.
  ///
  /// In en, this message translates to:
  /// **'Start visit'**
  String get visitStart;

  /// No description provided for @visitContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue visit'**
  String get visitContinue;

  /// No description provided for @visitAddUnplanned.
  ///
  /// In en, this message translates to:
  /// **'Add unplanned visit'**
  String get visitAddUnplanned;

  /// No description provided for @visitPickAccount.
  ///
  /// In en, this message translates to:
  /// **'Who are you visiting?'**
  String get visitPickAccount;

  /// No description provided for @visitStatusDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get visitStatusDone;

  /// No description provided for @visitStatusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get visitStatusInProgress;

  /// No description provided for @visitUnplanned.
  ///
  /// In en, this message translates to:
  /// **'Unplanned'**
  String get visitUnplanned;

  /// No description provided for @checkInTitle.
  ///
  /// In en, this message translates to:
  /// **'Check in'**
  String get checkInTitle;

  /// No description provided for @checkInHelp.
  ///
  /// In en, this message translates to:
  /// **'Check in when you arrive. Your location is read once, now.'**
  String get checkInHelp;

  /// No description provided for @checkInNoPin.
  ///
  /// In en, this message translates to:
  /// **'This doctor has no map pin yet, so the check-in is recorded without a distance.'**
  String get checkInNoPin;

  /// No description provided for @checkInButton.
  ///
  /// In en, this message translates to:
  /// **'Check in here'**
  String get checkInButton;

  /// No description provided for @checkInLocating.
  ///
  /// In en, this message translates to:
  /// **'Finding your location…'**
  String get checkInLocating;

  /// No description provided for @checkInDenied.
  ///
  /// In en, this message translates to:
  /// **'Location is needed to check in. Allow it when the phone asks.'**
  String get checkInDenied;

  /// No description provided for @checkInDeniedForever.
  ///
  /// In en, this message translates to:
  /// **'Location is blocked for this app. Allow it in Settings, then try again.'**
  String get checkInDeniedForever;

  /// No description provided for @checkInOff.
  ///
  /// In en, this message translates to:
  /// **'Location is off on this phone. Turn it on, then try again.'**
  String get checkInOff;

  /// No description provided for @checkInUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not find your location. Move near a window or outside and try again.'**
  String get checkInUnavailable;

  /// No description provided for @checkInOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get checkInOpenSettings;

  /// No description provided for @checkInTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get checkInTryAgain;

  /// No description provided for @checkInFar.
  ///
  /// In en, this message translates to:
  /// **'You are {distance} m from the clinic (zone {radius} m).'**
  String checkInFar(int distance, int radius);

  /// No description provided for @checkInFarHelp.
  ///
  /// In en, this message translates to:
  /// **'You can still check in. Give a reason; your supervisor will see it.'**
  String get checkInFarHelp;

  /// No description provided for @checkInFarReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get checkInFarReason;

  /// No description provided for @checkInAnyway.
  ///
  /// In en, this message translates to:
  /// **'Check in anyway'**
  String get checkInAnyway;

  /// No description provided for @checkInDone.
  ///
  /// In en, this message translates to:
  /// **'Checked in at {time} · {distance} m from the clinic'**
  String checkInDone(String time, int distance);

  /// No description provided for @checkInDoneNoPin.
  ///
  /// In en, this message translates to:
  /// **'Checked in at {time}'**
  String checkInDoneNoPin(String time);

  /// No description provided for @checkInFlagged.
  ///
  /// In en, this message translates to:
  /// **'Outside the zone. Your supervisor will see your reason.'**
  String get checkInFlagged;

  /// No description provided for @checkInMocked.
  ///
  /// In en, this message translates to:
  /// **'Mock location detected. Your supervisor will see it.'**
  String get checkInMocked;

  /// No description provided for @visitProducts.
  ///
  /// In en, this message translates to:
  /// **'Products presented'**
  String get visitProducts;

  /// No description provided for @visitFeedback.
  ///
  /// In en, this message translates to:
  /// **'Doctor\'s feedback'**
  String get visitFeedback;

  /// No description provided for @feedbackPositive.
  ///
  /// In en, this message translates to:
  /// **'Positive'**
  String get feedbackPositive;

  /// No description provided for @feedbackNeutral.
  ///
  /// In en, this message translates to:
  /// **'Neutral'**
  String get feedbackNeutral;

  /// No description provided for @feedbackConcerned.
  ///
  /// In en, this message translates to:
  /// **'Concerned'**
  String get feedbackConcerned;

  /// No description provided for @visitNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get visitNotes;

  /// No description provided for @visitVoiceNotes.
  ///
  /// In en, this message translates to:
  /// **'Voice notes'**
  String get visitVoiceNotes;

  /// No description provided for @visitRecord.
  ///
  /// In en, this message translates to:
  /// **'Tap to record'**
  String get visitRecord;

  /// No description provided for @visitStopRecording.
  ///
  /// In en, this message translates to:
  /// **'Stop recording'**
  String get visitStopRecording;

  /// No description provided for @visitRecording.
  ///
  /// In en, this message translates to:
  /// **'Recording'**
  String get visitRecording;

  /// No description provided for @visitVoiceLimit.
  ///
  /// In en, this message translates to:
  /// **'Up to 2 minutes each.'**
  String get visitVoiceLimit;

  /// No description provided for @visitVoiceNote.
  ///
  /// In en, this message translates to:
  /// **'Note {n}'**
  String visitVoiceNote(int n);

  /// No description provided for @visitDeleteNote.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get visitDeleteNote;

  /// No description provided for @visitMicDenied.
  ///
  /// In en, this message translates to:
  /// **'The microphone is needed for voice notes. Allow it in Settings.'**
  String get visitMicDenied;

  /// No description provided for @visitFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish visit'**
  String get visitFinish;

  /// No description provided for @visitRatingHelp.
  ///
  /// In en, this message translates to:
  /// **'Rate each product you presented, 1 to 5 stars.'**
  String get visitRatingHelp;

  /// No description provided for @visitStars.
  ///
  /// In en, this message translates to:
  /// **'{count} of 5 stars'**
  String visitStars(int count);

  /// No description provided for @visitJoint.
  ///
  /// In en, this message translates to:
  /// **'My manager joined this visit'**
  String get visitJoint;

  /// No description provided for @visitRequests.
  ///
  /// In en, this message translates to:
  /// **'Doctor requests'**
  String get visitRequests;

  /// No description provided for @visitAddRequest.
  ///
  /// In en, this message translates to:
  /// **'Add request'**
  String get visitAddRequest;

  /// No description provided for @visitReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get visitReminders;

  /// No description provided for @visitAddReminder.
  ///
  /// In en, this message translates to:
  /// **'Add reminder'**
  String get visitAddReminder;

  /// No description provided for @visitSaveItem.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get visitSaveItem;

  /// No description provided for @requestSamples.
  ///
  /// In en, this message translates to:
  /// **'Samples'**
  String get requestSamples;

  /// No description provided for @requestLiterature.
  ///
  /// In en, this message translates to:
  /// **'Literature'**
  String get requestLiterature;

  /// No description provided for @requestMedicalInfo.
  ///
  /// In en, this message translates to:
  /// **'Medical information'**
  String get requestMedicalInfo;

  /// No description provided for @requestMeeting.
  ///
  /// In en, this message translates to:
  /// **'Meeting or event'**
  String get requestMeeting;

  /// No description provided for @requestOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get requestOther;

  /// No description provided for @requestNote.
  ///
  /// In en, this message translates to:
  /// **'Details (optional)'**
  String get requestNote;

  /// No description provided for @reminderNote.
  ///
  /// In en, this message translates to:
  /// **'What to follow up'**
  String get reminderNote;

  /// No description provided for @reminderTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get reminderTomorrow;

  /// No description provided for @reminderNextWeek.
  ///
  /// In en, this message translates to:
  /// **'In a week'**
  String get reminderNextWeek;

  /// No description provided for @reminderTwoWeeks.
  ///
  /// In en, this message translates to:
  /// **'In 2 weeks'**
  String get reminderTwoWeeks;

  /// No description provided for @reminderDue.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String reminderDue(String date);

  /// No description provided for @finishNoProduct.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one product you presented.'**
  String get finishNoProduct;

  /// No description provided for @finishUnrated.
  ///
  /// In en, this message translates to:
  /// **'Rate every product you presented, 1 to 5 stars.'**
  String get finishUnrated;

  /// No description provided for @followUps.
  ///
  /// In en, this message translates to:
  /// **'Follow-ups'**
  String get followUps;

  /// No description provided for @followUpsDue.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing due today} =1{1 reminder due} other{{count} reminders due}}'**
  String followUpsDue(int count);

  /// No description provided for @followUpsNoReminders.
  ///
  /// In en, this message translates to:
  /// **'No open reminders.'**
  String get followUpsNoReminders;

  /// No description provided for @followUpsNoRequests.
  ///
  /// In en, this message translates to:
  /// **'No doctor requests yet.'**
  String get followUpsNoRequests;

  /// No description provided for @requestSending.
  ///
  /// In en, this message translates to:
  /// **'Waiting to send'**
  String get requestSending;

  /// No description provided for @requestOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get requestOpen;

  /// No description provided for @requestDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get requestDone;

  /// No description provided for @reminderMarkDone.
  ///
  /// In en, this message translates to:
  /// **'Mark done'**
  String get reminderMarkDone;

  /// No description provided for @checkInNoPinPharmacy.
  ///
  /// In en, this message translates to:
  /// **'This pharmacy has no map pin yet, so the check-in is recorded without a distance.'**
  String get checkInNoPinPharmacy;

  /// No description provided for @checkInFarPharmacy.
  ///
  /// In en, this message translates to:
  /// **'You are {distance} m from the pharmacy (zone {radius} m).'**
  String checkInFarPharmacy(int distance, int radius);

  /// No description provided for @checkInDonePharmacy.
  ///
  /// In en, this message translates to:
  /// **'Checked in at {time} · {distance} m from the pharmacy'**
  String checkInDonePharmacy(String time, int distance);

  /// No description provided for @egp.
  ///
  /// In en, this message translates to:
  /// **'EGP {amount}'**
  String egp(String amount);

  /// No description provided for @payCash.
  ///
  /// In en, this message translates to:
  /// **'Cash on delivery'**
  String get payCash;

  /// No description provided for @payCredit.
  ///
  /// In en, this message translates to:
  /// **'Credit'**
  String get payCredit;

  /// No description provided for @salesDeliveriesToday.
  ///
  /// In en, this message translates to:
  /// **'Deliveries today'**
  String get salesDeliveriesToday;

  /// No description provided for @deliveriesDone.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} delivered'**
  String deliveriesDone(int done, int total);

  /// No description provided for @deliveriesNone.
  ///
  /// In en, this message translates to:
  /// **'No deliveries today.'**
  String get deliveriesNone;

  /// No description provided for @salesSuggested.
  ///
  /// In en, this message translates to:
  /// **'Suggested visits'**
  String get salesSuggested;

  /// No description provided for @salesNoSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Nothing to suggest today.'**
  String get salesNoSuggestions;

  /// No description provided for @suggestStaleStock.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Stock last updated yesterday} other{Stock last updated {days} days ago}}'**
  String suggestStaleStock(int days);

  /// No description provided for @suggestNoVisit.
  ///
  /// In en, this message translates to:
  /// **'No visit for {days} days'**
  String suggestNoVisit(int days);

  /// No description provided for @deliveryPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing'**
  String get deliveryPreparing;

  /// No description provided for @deliveryOnTheWay.
  ///
  /// In en, this message translates to:
  /// **'On the way'**
  String get deliveryOnTheWay;

  /// No description provided for @deliveryDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get deliveryDelivered;

  /// No description provided for @deliveryNotSent.
  ///
  /// In en, this message translates to:
  /// **'Not sent yet; it syncs when you have signal.'**
  String get deliveryNotSent;

  /// No description provided for @deliveryProducts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 product} other{{count} products}}'**
  String deliveryProducts(int count);

  /// No description provided for @deliveryStart.
  ///
  /// In en, this message translates to:
  /// **'Start delivery'**
  String get deliveryStart;

  /// No description provided for @deliveryStarted.
  ///
  /// In en, this message translates to:
  /// **'On the way. The pharmacy is told when this syncs.'**
  String get deliveryStarted;

  /// No description provided for @deliveryCheckInDeliver.
  ///
  /// In en, this message translates to:
  /// **'Check in and deliver'**
  String get deliveryCheckInDeliver;

  /// No description provided for @deliveryDeliveredAt.
  ///
  /// In en, this message translates to:
  /// **'Delivered at {time}'**
  String deliveryDeliveredAt(String time);

  /// No description provided for @deliveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Order #{id}'**
  String deliveryTitle(String id);

  /// No description provided for @deliveryItems.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get deliveryItems;

  /// No description provided for @deliveryProof.
  ///
  /// In en, this message translates to:
  /// **'Proof of delivery'**
  String get deliveryProof;

  /// No description provided for @deliveryPhotoHelp.
  ///
  /// In en, this message translates to:
  /// **'Photo of the delivered order (required).'**
  String get deliveryPhotoHelp;

  /// No description provided for @deliveryTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get deliveryTakePhoto;

  /// No description provided for @deliveryRetake.
  ///
  /// In en, this message translates to:
  /// **'Retake photo'**
  String get deliveryRetake;

  /// No description provided for @deliveryPhotoMissing.
  ///
  /// In en, this message translates to:
  /// **'Add the delivery photo first.'**
  String get deliveryPhotoMissing;

  /// No description provided for @deliveryCameraDenied.
  ///
  /// In en, this message translates to:
  /// **'The camera is blocked for this app. Allow it in Settings, then try again.'**
  String get deliveryCameraDenied;

  /// No description provided for @deliveryConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm delivered'**
  String get deliveryConfirm;

  /// No description provided for @deliveryDone.
  ///
  /// In en, this message translates to:
  /// **'Delivered. It syncs when you have signal.'**
  String get deliveryDone;

  /// No description provided for @pharmaciesSearch.
  ///
  /// In en, this message translates to:
  /// **'Search pharmacy'**
  String get pharmaciesSearch;

  /// No description provided for @pharmaciesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No pharmacies yet. They arrive with the next sync.'**
  String get pharmaciesEmpty;

  /// No description provided for @pharmaciesNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No pharmacy matches your search.'**
  String get pharmaciesNoMatch;

  /// No description provided for @pharmacyStockUpdated.
  ///
  /// In en, this message translates to:
  /// **'Stock updated {date}'**
  String pharmacyStockUpdated(String date);

  /// No description provided for @pharmacyContact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get pharmacyContact;

  /// No description provided for @pharmacyPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get pharmacyPhone;

  /// No description provided for @pharmacyBestTime.
  ///
  /// In en, this message translates to:
  /// **'Best time to reach'**
  String get pharmacyBestTime;

  /// No description provided for @pharmacyStock.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get pharmacyStock;

  /// No description provided for @pharmacyNoStock.
  ///
  /// In en, this message translates to:
  /// **'No stock reported yet.'**
  String get pharmacyNoStock;

  /// No description provided for @pharmacyVisited.
  ///
  /// In en, this message translates to:
  /// **'Visited today at {time}'**
  String pharmacyVisited(String time);

  /// No description provided for @pharmacyVisitTitle.
  ///
  /// In en, this message translates to:
  /// **'Pharmacy visit'**
  String get pharmacyVisitTitle;

  /// No description provided for @visitCheckDisplayed.
  ///
  /// In en, this message translates to:
  /// **'Products displayed well'**
  String get visitCheckDisplayed;

  /// No description provided for @visitCheckStock.
  ///
  /// In en, this message translates to:
  /// **'Stock checked and updated'**
  String get visitCheckStock;

  /// No description provided for @visitCheckOffer.
  ///
  /// In en, this message translates to:
  /// **'Offer explained to the pharmacist'**
  String get visitCheckOffer;

  /// No description provided for @pharmacyVisitNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get pharmacyVisitNote;

  /// No description provided for @pharmacyVisitSave.
  ///
  /// In en, this message translates to:
  /// **'Save visit'**
  String get pharmacyVisitSave;

  /// No description provided for @pharmacyVisitSaved.
  ///
  /// In en, this message translates to:
  /// **'Pharmacy visit saved. It syncs when you have signal.'**
  String get pharmacyVisitSaved;

  /// No description provided for @orderOnBehalf.
  ///
  /// In en, this message translates to:
  /// **'Order on behalf'**
  String get orderOnBehalf;

  /// No description provided for @orderNoProducts.
  ///
  /// In en, this message translates to:
  /// **'No products can be ordered yet.'**
  String get orderNoProducts;

  /// No description provided for @orderDiscount.
  ///
  /// In en, this message translates to:
  /// **'{pct}% off'**
  String orderDiscount(String pct);

  /// No description provided for @orderLess.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get orderLess;

  /// No description provided for @orderMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get orderMore;

  /// No description provided for @orderSetQty.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get orderSetQty;

  /// No description provided for @orderToTeleSales.
  ///
  /// In en, this message translates to:
  /// **'Goes to tele sales like any pharmacy order.'**
  String get orderToTeleSales;

  /// No description provided for @orderEstimate.
  ///
  /// In en, this message translates to:
  /// **'Estimated total before cash discount'**
  String get orderEstimate;

  /// No description provided for @orderEstimateNote.
  ///
  /// In en, this message translates to:
  /// **'The company sets the final price.'**
  String get orderEstimateNote;

  /// No description provided for @orderSend.
  ///
  /// In en, this message translates to:
  /// **'Send order'**
  String get orderSend;

  /// No description provided for @orderSent.
  ///
  /// In en, this message translates to:
  /// **'Order sent to tele sales. It syncs when you have signal.'**
  String get orderSent;

  /// No description provided for @orderNumber.
  ///
  /// In en, this message translates to:
  /// **'Order #{number}'**
  String orderNumber(String number);

  /// No description provided for @orderNotSent.
  ///
  /// In en, this message translates to:
  /// **'Waiting to send'**
  String get orderNotSent;

  /// No description provided for @orderPacks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 pack} other{{count} packs}}'**
  String orderPacks(int count);

  /// No description provided for @orderStatusPreorder.
  ///
  /// In en, this message translates to:
  /// **'Pre-order'**
  String get orderStatusPreorder;

  /// No description provided for @orderStatusRequested.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get orderStatusRequested;

  /// No description provided for @orderStatusAwaiting.
  ///
  /// In en, this message translates to:
  /// **'Awaiting discount decision'**
  String get orderStatusAwaiting;

  /// No description provided for @orderStatusAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get orderStatusAccepted;

  /// No description provided for @orderStatusPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing'**
  String get orderStatusPreparing;

  /// No description provided for @orderStatusOnTheWay.
  ///
  /// In en, this message translates to:
  /// **'On the way'**
  String get orderStatusOnTheWay;

  /// No description provided for @orderStatusDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get orderStatusDelivered;

  /// No description provided for @orderStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get orderStatusCancelled;

  /// No description provided for @orderStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get orderStatusRejected;

  /// No description provided for @pharmacyOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders on behalf'**
  String get pharmacyOrders;

  /// No description provided for @pharmacyReturns.
  ///
  /// In en, this message translates to:
  /// **'Returns'**
  String get pharmacyReturns;

  /// No description provided for @pharmacyNoOrders.
  ///
  /// In en, this message translates to:
  /// **'No orders yet.'**
  String get pharmacyNoOrders;

  /// No description provided for @pharmacyNoReturns.
  ///
  /// In en, this message translates to:
  /// **'No returns yet.'**
  String get pharmacyNoReturns;

  /// No description provided for @returnNew.
  ///
  /// In en, this message translates to:
  /// **'New return'**
  String get returnNew;

  /// No description provided for @returnTitle.
  ///
  /// In en, this message translates to:
  /// **'Expired-stock return'**
  String get returnTitle;

  /// No description provided for @returnPickPharmacy.
  ///
  /// In en, this message translates to:
  /// **'Which pharmacy is the return for?'**
  String get returnPickPharmacy;

  /// No description provided for @returnProduct.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get returnProduct;

  /// No description provided for @returnQty.
  ///
  /// In en, this message translates to:
  /// **'Quantity (packs)'**
  String get returnQty;

  /// No description provided for @returnExpiry.
  ///
  /// In en, this message translates to:
  /// **'Expiry month'**
  String get returnExpiry;

  /// No description provided for @returnBatch.
  ///
  /// In en, this message translates to:
  /// **'Batch number'**
  String get returnBatch;

  /// No description provided for @returnPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo of the packs (optional)'**
  String get returnPhoto;

  /// No description provided for @returnPhotoAdded.
  ///
  /// In en, this message translates to:
  /// **'Photo added'**
  String get returnPhotoAdded;

  /// No description provided for @returnSend.
  ///
  /// In en, this message translates to:
  /// **'Send for approval'**
  String get returnSend;

  /// No description provided for @returnSent.
  ///
  /// In en, this message translates to:
  /// **'Return sent for approval. It syncs when you have signal.'**
  String get returnSent;

  /// No description provided for @returnNeedProduct.
  ///
  /// In en, this message translates to:
  /// **'Choose the product'**
  String get returnNeedProduct;

  /// No description provided for @returnNeedQty.
  ///
  /// In en, this message translates to:
  /// **'Enter 1 to 9999 packs'**
  String get returnNeedQty;

  /// No description provided for @returnNeedExpiry.
  ///
  /// In en, this message translates to:
  /// **'Choose the expiry month'**
  String get returnNeedExpiry;

  /// No description provided for @returnNeedBatch.
  ///
  /// In en, this message translates to:
  /// **'Enter the batch number'**
  String get returnNeedBatch;

  /// No description provided for @returnLine.
  ///
  /// In en, this message translates to:
  /// **'{product} × {qty}'**
  String returnLine(String product, int qty);

  /// No description provided for @returnDetails.
  ///
  /// In en, this message translates to:
  /// **'Expiry {month} · batch {batch}'**
  String returnDetails(String month, String batch);

  /// No description provided for @returnStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting for approval'**
  String get returnStatusPending;

  /// No description provided for @returnStatusApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get returnStatusApproved;

  /// No description provided for @returnStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get returnStatusRejected;

  /// No description provided for @returnReplacement.
  ///
  /// In en, this message translates to:
  /// **'Replacement on the next delivery'**
  String get returnReplacement;

  /// No description provided for @returnsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No returns yet. Raise one from here or from a pharmacy.'**
  String get returnsEmpty;

  /// No description provided for @visitShelfTitle.
  ///
  /// In en, this message translates to:
  /// **'Products on the shelf'**
  String get visitShelfTitle;

  /// No description provided for @visitShelfHelp.
  ///
  /// In en, this message translates to:
  /// **'Count the packs on the shelf. Leave – for a product you did not count.'**
  String get visitShelfHelp;

  /// No description provided for @visitNotCounted.
  ///
  /// In en, this message translates to:
  /// **'Not counted'**
  String get visitNotCounted;

  /// No description provided for @visitNotOnShelf.
  ///
  /// In en, this message translates to:
  /// **'Not on the shelf'**
  String get visitNotOnShelf;

  /// No description provided for @visitOnShelf.
  ///
  /// In en, this message translates to:
  /// **'On the shelf'**
  String get visitOnShelf;

  /// No description provided for @visitLastCount.
  ///
  /// In en, this message translates to:
  /// **'Last count {qty} · {date}'**
  String visitLastCount(int qty, String date);

  /// No description provided for @visitShelfPhoto.
  ///
  /// In en, this message translates to:
  /// **'Shelf photo (optional)'**
  String get visitShelfPhoto;

  /// No description provided for @visitNoProducts.
  ///
  /// In en, this message translates to:
  /// **'No products to count yet.'**
  String get visitNoProducts;

  /// No description provided for @doctorsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 doctor} other{{count} doctors}}'**
  String doctorsCount(int count);

  /// No description provided for @doctorsSearch.
  ///
  /// In en, this message translates to:
  /// **'Search name or clinic'**
  String get doctorsSearch;

  /// No description provided for @doctorsAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get doctorsAll;

  /// No description provided for @doctorsClass.
  ///
  /// In en, this message translates to:
  /// **'Class {cls}'**
  String doctorsClass(String cls);

  /// No description provided for @doctorsAllSpecialties.
  ///
  /// In en, this message translates to:
  /// **'All specialties'**
  String get doctorsAllSpecialties;

  /// No description provided for @doctorsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No doctors yet. They arrive with your next sync.'**
  String get doctorsEmpty;

  /// No description provided for @doctorsNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No doctor matches.'**
  String get doctorsNoMatch;

  /// No description provided for @doctorSpecClass.
  ///
  /// In en, this message translates to:
  /// **'{specialty} · Class {cls}'**
  String doctorSpecClass(String specialty, String cls);

  /// No description provided for @doctorVisitsAllowed.
  ///
  /// In en, this message translates to:
  /// **'Visits allowed'**
  String get doctorVisitsAllowed;

  /// No description provided for @doctorProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get doctorProfile;

  /// No description provided for @doctorFactTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get doctorFactTitle;

  /// No description provided for @doctorFactStaff.
  ///
  /// In en, this message translates to:
  /// **'University staff'**
  String get doctorFactStaff;

  /// No description provided for @doctorFactPatients.
  ///
  /// In en, this message translates to:
  /// **'Patients'**
  String get doctorFactPatients;

  /// No description provided for @doctorFactPatientClass.
  ///
  /// In en, this message translates to:
  /// **'Patient class'**
  String get doctorFactPatientClass;

  /// No description provided for @doctorFactPrescriber.
  ///
  /// In en, this message translates to:
  /// **'Prescriber'**
  String get doctorFactPrescriber;

  /// No description provided for @doctorFactVisitClass.
  ///
  /// In en, this message translates to:
  /// **'Visit class'**
  String get doctorFactVisitClass;

  /// No description provided for @doctorFactArea.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get doctorFactArea;

  /// No description provided for @doctorFactGovernorate.
  ///
  /// In en, this message translates to:
  /// **'Governorate'**
  String get doctorFactGovernorate;

  /// No description provided for @doctorFactPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get doctorFactPhone;

  /// No description provided for @doctorNotAdded.
  ///
  /// In en, this message translates to:
  /// **'Not added'**
  String get doctorNotAdded;

  /// No description provided for @doctorYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get doctorYes;

  /// No description provided for @doctorNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get doctorNo;

  /// No description provided for @doctorTitleProf.
  ///
  /// In en, this message translates to:
  /// **'Professor'**
  String get doctorTitleProf;

  /// No description provided for @doctorTitleAprof.
  ///
  /// In en, this message translates to:
  /// **'Assistant professor'**
  String get doctorTitleAprof;

  /// No description provided for @doctorTitleLect.
  ///
  /// In en, this message translates to:
  /// **'Lecturer'**
  String get doctorTitleLect;

  /// No description provided for @doctorTitleCons.
  ///
  /// In en, this message translates to:
  /// **'Consultant'**
  String get doctorTitleCons;

  /// No description provided for @doctorTitleSpec.
  ///
  /// In en, this message translates to:
  /// **'Specialist'**
  String get doctorTitleSpec;

  /// No description provided for @doctorTitleRes.
  ///
  /// In en, this message translates to:
  /// **'Resident'**
  String get doctorTitleRes;

  /// No description provided for @doctorTitleGp.
  ///
  /// In en, this message translates to:
  /// **'General practitioner'**
  String get doctorTitleGp;

  /// No description provided for @doctorPatientsA.
  ///
  /// In en, this message translates to:
  /// **'Under 10 a day'**
  String get doctorPatientsA;

  /// No description provided for @doctorPatientsB.
  ///
  /// In en, this message translates to:
  /// **'10–20 a day'**
  String get doctorPatientsB;

  /// No description provided for @doctorPatientsC.
  ///
  /// In en, this message translates to:
  /// **'20–40 a day'**
  String get doctorPatientsC;

  /// No description provided for @doctorPatientsD.
  ///
  /// In en, this message translates to:
  /// **'Over 40 a day'**
  String get doctorPatientsD;

  /// No description provided for @doctorLinkedPharmacies.
  ///
  /// In en, this message translates to:
  /// **'Linked pharmacies'**
  String get doctorLinkedPharmacies;

  /// No description provided for @doctorNoPharmacies.
  ///
  /// In en, this message translates to:
  /// **'No linked pharmacies yet.'**
  String get doctorNoPharmacies;

  /// No description provided for @doctorLastVisits.
  ///
  /// In en, this message translates to:
  /// **'Last visits'**
  String get doctorLastVisits;

  /// No description provided for @doctorNoVisits.
  ///
  /// In en, this message translates to:
  /// **'No visits yet.'**
  String get doctorNoVisits;

  /// No description provided for @doctorVisitSamples.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{no samples} =1{1 sample} other{{count} samples}}'**
  String doctorVisitSamples(int count);

  /// No description provided for @doctorVisitWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting to send'**
  String get doctorVisitWaiting;

  /// No description provided for @doctorOpenRequest.
  ///
  /// In en, this message translates to:
  /// **'Open request: {note}'**
  String doctorOpenRequest(String note);

  /// No description provided for @doctorSuggestChange.
  ///
  /// In en, this message translates to:
  /// **'Suggest a change'**
  String get doctorSuggestChange;

  /// No description provided for @doctorChangeHelp.
  ///
  /// In en, this message translates to:
  /// **'Your manager approves it before it changes.'**
  String get doctorChangeHelp;

  /// No description provided for @doctorSendToManager.
  ///
  /// In en, this message translates to:
  /// **'Send to my manager'**
  String get doctorSendToManager;

  /// No description provided for @doctorChangePending.
  ///
  /// In en, this message translates to:
  /// **'You suggested changes to this profile. Waiting for your manager.'**
  String get doctorChangePending;

  /// No description provided for @doctorChangeNothing.
  ///
  /// In en, this message translates to:
  /// **'Change something first.'**
  String get doctorChangeNothing;

  /// No description provided for @doctorSuggestNew.
  ///
  /// In en, this message translates to:
  /// **'Suggest a doctor'**
  String get doctorSuggestNew;

  /// No description provided for @doctorSuggestTitle.
  ///
  /// In en, this message translates to:
  /// **'Suggest a new doctor'**
  String get doctorSuggestTitle;

  /// No description provided for @doctorSuggestName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get doctorSuggestName;

  /// No description provided for @doctorSuggestSpecialty.
  ///
  /// In en, this message translates to:
  /// **'Specialty'**
  String get doctorSuggestSpecialty;

  /// No description provided for @doctorSuggestPlace.
  ///
  /// In en, this message translates to:
  /// **'Clinic or area'**
  String get doctorSuggestPlace;

  /// No description provided for @doctorSuggestSent.
  ///
  /// In en, this message translates to:
  /// **'Suggested {name}. Waiting for your manager.'**
  String doctorSuggestSent(String name);

  /// No description provided for @doctorPhoneOptional.
  ///
  /// In en, this message translates to:
  /// **'Phone (optional)'**
  String get doctorPhoneOptional;

  /// No description provided for @pastVisitCheckedIn.
  ///
  /// In en, this message translates to:
  /// **'Checked in {time}'**
  String pastVisitCheckedIn(String time);

  /// No description provided for @pastVisitMetres.
  ///
  /// In en, this message translates to:
  /// **'{n} m'**
  String pastVisitMetres(int n);

  /// No description provided for @pastVisitMinutes.
  ///
  /// In en, this message translates to:
  /// **'{n} min in the clinic'**
  String pastVisitMinutes(int n);

  /// No description provided for @pastVisitNoProducts.
  ///
  /// In en, this message translates to:
  /// **'No products recorded.'**
  String get pastVisitNoProducts;

  /// No description provided for @pastVisitTimePerSlide.
  ///
  /// In en, this message translates to:
  /// **'Time per slide'**
  String get pastVisitTimePerSlide;

  /// No description provided for @pastVisitSamplesGiven.
  ///
  /// In en, this message translates to:
  /// **'Samples given'**
  String get pastVisitSamplesGiven;

  /// No description provided for @pastVisitSampleLine.
  ///
  /// In en, this message translates to:
  /// **'{qty} × {name}'**
  String pastVisitSampleLine(int qty, String name);

  /// No description provided for @pastVisitSigned.
  ///
  /// In en, this message translates to:
  /// **'Signed by the doctor'**
  String get pastVisitSigned;

  /// No description provided for @pastVisitNoSamples.
  ///
  /// In en, this message translates to:
  /// **'No samples given.'**
  String get pastVisitNoSamples;

  /// No description provided for @pastVisitFeedback.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get pastVisitFeedback;

  /// No description provided for @pastVisitRequest.
  ///
  /// In en, this message translates to:
  /// **'Request: {request}'**
  String pastVisitRequest(String request);

  /// No description provided for @pastVisitVoiceNote.
  ///
  /// In en, this message translates to:
  /// **'Voice note'**
  String get pastVisitVoiceNote;

  /// No description provided for @requestButton.
  ///
  /// In en, this message translates to:
  /// **'Request'**
  String get requestButton;

  /// No description provided for @requestTitle.
  ///
  /// In en, this message translates to:
  /// **'Doctor request'**
  String get requestTitle;

  /// No description provided for @requestNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get requestNormal;

  /// No description provided for @requestNormalHint.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get requestNormalHint;

  /// No description provided for @requestManager.
  ///
  /// In en, this message translates to:
  /// **'My manager'**
  String get requestManager;

  /// No description provided for @requestManagerHint.
  ///
  /// In en, this message translates to:
  /// **'Joint visit'**
  String get requestManagerHint;

  /// No description provided for @requestMarketing.
  ///
  /// In en, this message translates to:
  /// **'Marketing'**
  String get requestMarketing;

  /// No description provided for @requestMarketingHint.
  ///
  /// In en, this message translates to:
  /// **'Needs approval'**
  String get requestMarketingHint;

  /// No description provided for @requestWhat.
  ///
  /// In en, this message translates to:
  /// **'What did the doctor ask for?'**
  String get requestWhat;

  /// No description provided for @requestWhatHint.
  ///
  /// In en, this message translates to:
  /// **'Patient leaflets in Arabic'**
  String get requestWhatHint;

  /// No description provided for @requestDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get requestDay;

  /// No description provided for @requestTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get requestTime;

  /// No description provided for @requestMarketingType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get requestMarketingType;

  /// No description provided for @requestProducts.
  ///
  /// In en, this message translates to:
  /// **'Products it supports'**
  String get requestProducts;

  /// No description provided for @requestPickProduct.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one product.'**
  String get requestPickProduct;

  /// No description provided for @requestEstimate.
  ///
  /// In en, this message translates to:
  /// **'Estimated cost (EGP)'**
  String get requestEstimate;

  /// No description provided for @requestPurpose.
  ///
  /// In en, this message translates to:
  /// **'What is it for?'**
  String get requestPurpose;

  /// No description provided for @requestPurposeHint.
  ///
  /// In en, this message translates to:
  /// **'Awareness day at the clinic, about 60 patients'**
  String get requestPurposeHint;

  /// No description provided for @requestActualLater.
  ///
  /// In en, this message translates to:
  /// **'After the activity you record what was actually spent, with the receipt.'**
  String get requestActualLater;

  /// No description provided for @requestSave.
  ///
  /// In en, this message translates to:
  /// **'Save request'**
  String get requestSave;

  /// No description provided for @requestSendManager.
  ///
  /// In en, this message translates to:
  /// **'Send to my manager'**
  String get requestSendManager;

  /// No description provided for @requestSavedNormal.
  ///
  /// In en, this message translates to:
  /// **'Saved. It shows at your next visit.'**
  String get requestSavedNormal;

  /// No description provided for @requestSentJoint.
  ///
  /// In en, this message translates to:
  /// **'Sent to your manager to schedule a joint visit.'**
  String get requestSentJoint;

  /// No description provided for @requestSentMarketing.
  ///
  /// In en, this message translates to:
  /// **'Sent to your manager for approval.'**
  String get requestSentMarketing;

  /// No description provided for @marketingConf.
  ///
  /// In en, this message translates to:
  /// **'Conference sponsorship'**
  String get marketingConf;

  /// No description provided for @marketingLecture.
  ///
  /// In en, this message translates to:
  /// **'Lecture or CME event'**
  String get marketingLecture;

  /// No description provided for @marketingGift.
  ///
  /// In en, this message translates to:
  /// **'Medical gift or equipment'**
  String get marketingGift;

  /// No description provided for @marketingClinic.
  ///
  /// In en, this message translates to:
  /// **'Clinic support'**
  String get marketingClinic;

  /// No description provided for @marketingOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get marketingOther;

  /// No description provided for @doctorJointPending.
  ///
  /// In en, this message translates to:
  /// **'Joint visit asked for {when}. Waiting for your manager.'**
  String doctorJointPending(String when);

  /// No description provided for @doctorMarketingPending.
  ///
  /// In en, this message translates to:
  /// **'Marketing request: {type}. Waiting for your manager.'**
  String doctorMarketingPending(String type);

  /// No description provided for @visitPresentations.
  ///
  /// In en, this message translates to:
  /// **'Presentations'**
  String get visitPresentations;

  /// No description provided for @visitNoDecks.
  ///
  /// In en, this message translates to:
  /// **'No decks on this phone yet. They arrive with the next sync.'**
  String get visitNoDecks;

  /// No description provided for @visitDeckInfo.
  ///
  /// In en, this message translates to:
  /// **'{count} slides · on this phone'**
  String visitDeckInfo(int count);

  /// No description provided for @visitPresent.
  ///
  /// In en, this message translates to:
  /// **'Present'**
  String get visitPresent;

  /// No description provided for @visitPresented.
  ///
  /// In en, this message translates to:
  /// **'Presented · {time}'**
  String visitPresented(String time);

  /// No description provided for @deckProgress.
  ///
  /// In en, this message translates to:
  /// **'{name} · {index}/{count}'**
  String deckProgress(String name, int index, int count);

  /// No description provided for @deckClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get deckClose;

  /// No description provided for @deckBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get deckBack;

  /// No description provided for @deckNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get deckNext;

  /// No description provided for @deckFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get deckFinish;

  /// No description provided for @deckSaved.
  ///
  /// In en, this message translates to:
  /// **'Time per slide saved to this visit'**
  String get deckSaved;

  /// No description provided for @visitSamples.
  ///
  /// In en, this message translates to:
  /// **'Samples given'**
  String get visitSamples;

  /// No description provided for @visitSamplesAdd.
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get visitSamplesAdd;

  /// No description provided for @visitSamplesNoBag.
  ///
  /// In en, this message translates to:
  /// **'No samples in your bag.'**
  String get visitSamplesNoBag;

  /// No description provided for @visitSamplesNone.
  ///
  /// In en, this message translates to:
  /// **'No samples handed out yet.'**
  String get visitSamplesNone;

  /// No description provided for @samplesLeftInBag.
  ///
  /// In en, this message translates to:
  /// **'{count} left in your bag'**
  String samplesLeftInBag(int count);

  /// No description provided for @visitSignature.
  ///
  /// In en, this message translates to:
  /// **'Doctor\'s signature'**
  String get visitSignature;

  /// No description provided for @visitSignedAt.
  ///
  /// In en, this message translates to:
  /// **'Signed by {name} · {time}'**
  String visitSignedAt(String name, String time);

  /// No description provided for @visitSignatureNeeded.
  ///
  /// In en, this message translates to:
  /// **'Needed for every sample handed out'**
  String get visitSignatureNeeded;

  /// No description provided for @visitSignatureCollect.
  ///
  /// In en, this message translates to:
  /// **'Collect'**
  String get visitSignatureCollect;

  /// No description provided for @finishUnsigned.
  ///
  /// In en, this message translates to:
  /// **'Collect the doctor\'s signature for the samples.'**
  String get finishUnsigned;

  /// No description provided for @signatureTitle.
  ///
  /// In en, this message translates to:
  /// **'Doctor\'s signature'**
  String get signatureTitle;

  /// No description provided for @signatureClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get signatureClear;

  /// No description provided for @signatureHelp.
  ///
  /// In en, this message translates to:
  /// **'{name} signs for {units} sample units.'**
  String signatureHelp(String name, int units);

  /// No description provided for @signatureHint.
  ///
  /// In en, this message translates to:
  /// **'Sign here'**
  String get signatureHint;

  /// No description provided for @signatureSave.
  ///
  /// In en, this message translates to:
  /// **'Save signature'**
  String get signatureSave;

  /// No description provided for @summaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Visit saved'**
  String get summaryTitle;

  /// No description provided for @summaryDone.
  ///
  /// In en, this message translates to:
  /// **'{name} · done'**
  String summaryDone(String name);

  /// No description provided for @summarySavedSamples.
  ///
  /// In en, this message translates to:
  /// **'{units} sample units recorded and taken from your bag. Saved on the phone; it syncs when you have signal.'**
  String summarySavedSamples(int units);

  /// No description provided for @summarySaved.
  ///
  /// In en, this message translates to:
  /// **'Saved on the phone; it syncs when you have signal.'**
  String get summarySaved;

  /// No description provided for @summaryMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min in the clinic'**
  String summaryMinutes(int minutes);

  /// No description provided for @summaryCheckedIn.
  ///
  /// In en, this message translates to:
  /// **'Checked in {time}'**
  String summaryCheckedIn(String time);

  /// No description provided for @summaryCheckedInAt.
  ///
  /// In en, this message translates to:
  /// **'Checked in {time} · {distance} m'**
  String summaryCheckedInAt(String time, int distance);

  /// No description provided for @summaryUnits.
  ///
  /// In en, this message translates to:
  /// **'{count} sample units'**
  String summaryUnits(int count);

  /// No description provided for @summaryVoice.
  ///
  /// In en, this message translates to:
  /// **'{count} voice notes'**
  String summaryVoice(int count);

  /// No description provided for @summaryBack.
  ///
  /// In en, this message translates to:
  /// **'Back to today'**
  String get summaryBack;

  /// No description provided for @samplesTitle.
  ///
  /// In en, this message translates to:
  /// **'My samples'**
  String get samplesTitle;

  /// No description provided for @samplesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'This month\'s allocation'**
  String get samplesSubtitle;

  /// No description provided for @samplesUnitsLeftOf.
  ///
  /// In en, this message translates to:
  /// **'units left of {total}'**
  String samplesUnitsLeftOf(int total);

  /// No description provided for @samplesGiven.
  ///
  /// In en, this message translates to:
  /// **'Given {count}'**
  String samplesGiven(int count);

  /// No description provided for @samplesInBag.
  ///
  /// In en, this message translates to:
  /// **'In your bag {count}'**
  String samplesInBag(int count);

  /// No description provided for @samplesLow.
  ///
  /// In en, this message translates to:
  /// **'Running low: {products}.'**
  String samplesLow(String products);

  /// No description provided for @samplesRequestWaiting.
  ///
  /// In en, this message translates to:
  /// **'Request sent: {qty} × {product}. Waiting for your manager.'**
  String samplesRequestWaiting(int qty, String product);

  /// No description provided for @samplesRequestMore.
  ///
  /// In en, this message translates to:
  /// **'Request more samples'**
  String get samplesRequestMore;

  /// No description provided for @samplesInYourBag.
  ///
  /// In en, this message translates to:
  /// **'In your bag'**
  String get samplesInYourBag;

  /// No description provided for @samplesRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent handouts'**
  String get samplesRecent;

  /// No description provided for @samplesNoHandouts.
  ///
  /// In en, this message translates to:
  /// **'No samples handed out yet.'**
  String get samplesNoHandouts;

  /// No description provided for @samplesOnPhone.
  ///
  /// In en, this message translates to:
  /// **'On the phone'**
  String get samplesOnPhone;

  /// No description provided for @samplesSigned.
  ///
  /// In en, this message translates to:
  /// **'Signed'**
  String get samplesSigned;

  /// No description provided for @samplesBatch.
  ///
  /// In en, this message translates to:
  /// **'Batch {batch}'**
  String samplesBatch(String batch);

  /// No description provided for @samplesExpiry.
  ///
  /// In en, this message translates to:
  /// **'exp {date}'**
  String samplesExpiry(String date);

  /// No description provided for @samplesOf.
  ///
  /// In en, this message translates to:
  /// **'of {total}'**
  String samplesOf(int total);

  /// No description provided for @samplesRequestQty.
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get samplesRequestQty;

  /// No description provided for @samplesRequestQtyError.
  ///
  /// In en, this message translates to:
  /// **'Enter 1 to 9999 units.'**
  String get samplesRequestQtyError;

  /// No description provided for @samplesRequestNote.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get samplesRequestNote;

  /// No description provided for @samplesRequestSend.
  ///
  /// In en, this message translates to:
  /// **'Send to my manager'**
  String get samplesRequestSend;

  /// No description provided for @samplesRequestSent.
  ///
  /// In en, this message translates to:
  /// **'Sent to your manager.'**
  String get samplesRequestSent;

  /// No description provided for @visitAvailability.
  ///
  /// In en, this message translates to:
  /// **'Products available'**
  String get visitAvailability;

  /// No description provided for @visitPharmacistFeedback.
  ///
  /// In en, this message translates to:
  /// **'Pharmacist feedback'**
  String get visitPharmacistFeedback;

  /// No description provided for @pharmacyLinkedTo.
  ///
  /// In en, this message translates to:
  /// **'Linked to {doctors}'**
  String pharmacyLinkedTo(String doctors);

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'Visit history'**
  String get historyTitle;

  /// No description provided for @historySearch.
  ///
  /// In en, this message translates to:
  /// **'Search a doctor'**
  String get historySearch;

  /// No description provided for @historyAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get historyAll;

  /// No description provided for @historyWeek.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get historyWeek;

  /// No description provided for @historyMonth.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get historyMonth;

  /// No description provided for @historyCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 visit} other{{count} visits}}'**
  String historyCount(int count);

  /// No description provided for @historyEmpty.
  ///
  /// In en, this message translates to:
  /// **'No visits for this filter.'**
  String get historyEmpty;

  /// No description provided for @historySynced.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get historySynced;

  /// No description provided for @targetsTitle.
  ///
  /// In en, this message translates to:
  /// **'My targets'**
  String get targetsTitle;

  /// No description provided for @targetsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No targets for this month yet'**
  String get targetsEmpty;

  /// No description provided for @targetsEmptyHelp.
  ///
  /// In en, this message translates to:
  /// **'Your manager sets them. They show here after the next sync.'**
  String get targetsEmptyHelp;

  /// No description provided for @targetsPeriod.
  ///
  /// In en, this message translates to:
  /// **'{month} · set by your manager'**
  String targetsPeriod(String month);

  /// No description provided for @targetsPharmacyOnce.
  ///
  /// In en, this message translates to:
  /// **'Linked pharmacy sales count each pharmacy once, even when it is linked to several of your doctors.'**
  String get targetsPharmacyOnce;

  /// No description provided for @targetEgp.
  ///
  /// In en, this message translates to:
  /// **'{actual} / {goal} EGP'**
  String targetEgp(String actual, String goal);

  /// No description provided for @targetCount.
  ///
  /// In en, this message translates to:
  /// **'{actual} / {goal}'**
  String targetCount(String actual, String goal);

  /// No description provided for @targetAchieved.
  ///
  /// In en, this message translates to:
  /// **'{percent}% achieved'**
  String targetAchieved(int percent);

  /// No description provided for @targetClosesToday.
  ///
  /// In en, this message translates to:
  /// **'Month closes today'**
  String get targetClosesToday;

  /// No description provided for @targetClosesIn.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Month closes tomorrow} other{Month closes in {days} days}}'**
  String targetClosesIn(int days);

  /// No description provided for @expensesTitle.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get expensesTitle;

  /// No description provided for @expensesPaidOutside.
  ///
  /// In en, this message translates to:
  /// **'Paid back outside the app'**
  String get expensesPaidOutside;

  /// No description provided for @expensesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No expenses yet'**
  String get expensesEmpty;

  /// No description provided for @expenseNew.
  ///
  /// In en, this message translates to:
  /// **'New expense'**
  String get expenseNew;

  /// No description provided for @expenseFuel.
  ///
  /// In en, this message translates to:
  /// **'Fuel'**
  String get expenseFuel;

  /// No description provided for @expenseTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get expenseTransport;

  /// No description provided for @expenseParking.
  ///
  /// In en, this message translates to:
  /// **'Parking'**
  String get expenseParking;

  /// No description provided for @expenseHospitality.
  ///
  /// In en, this message translates to:
  /// **'Hospitality'**
  String get expenseHospitality;

  /// No description provided for @expenseConference.
  ///
  /// In en, this message translates to:
  /// **'Conference fees'**
  String get expenseConference;

  /// No description provided for @expenseOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get expenseOther;

  /// No description provided for @expensePending.
  ///
  /// In en, this message translates to:
  /// **'Waiting for approval'**
  String get expensePending;

  /// No description provided for @expenseApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get expenseApproved;

  /// No description provided for @expenseRejected.
  ///
  /// In en, this message translates to:
  /// **'Sent back'**
  String get expenseRejected;

  /// No description provided for @expenseType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get expenseType;

  /// No description provided for @expenseNeedType.
  ///
  /// In en, this message translates to:
  /// **'Pick the type.'**
  String get expenseNeedType;

  /// No description provided for @expenseAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount (EGP)'**
  String get expenseAmount;

  /// No description provided for @expenseNeedAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount from 0.01 to 100,000.'**
  String get expenseNeedAmount;

  /// No description provided for @expenseDate.
  ///
  /// In en, this message translates to:
  /// **'Date: {date}'**
  String expenseDate(String date);

  /// No description provided for @expenseNote.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get expenseNote;

  /// No description provided for @expenseReceipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt photo'**
  String get expenseReceipt;

  /// No description provided for @expenseNeedReceipt.
  ///
  /// In en, this message translates to:
  /// **'Add a photo of the receipt.'**
  String get expenseNeedReceipt;

  /// No description provided for @expenseSend.
  ///
  /// In en, this message translates to:
  /// **'Send for approval'**
  String get expenseSend;

  /// No description provided for @expenseSent.
  ///
  /// In en, this message translates to:
  /// **'Expense saved. It goes to your manager when you have signal.'**
  String get expenseSent;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No notifications'**
  String get notificationsEmpty;

  /// No description provided for @notificationsEmptyHelp.
  ///
  /// In en, this message translates to:
  /// **'Approvals, returns and messages from your manager show here.'**
  String get notificationsEmptyHelp;

  /// No description provided for @notificationsReadAll.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get notificationsReadAll;

  /// No description provided for @notificationsUnread.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 unread} other{{count} unread}}'**
  String notificationsUnread(int count);

  /// No description provided for @notificationsBell.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Notifications} =1{Notifications, 1 unread} other{Notifications, {count} unread}}'**
  String notificationsBell(int count);

  /// No description provided for @notificationJustNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get notificationJustNow;

  /// No description provided for @notificationMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =1{1 min ago} other{{minutes} min ago}}'**
  String notificationMinutesAgo(int minutes);

  /// No description provided for @notificationHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{hours, plural, =1{1 h ago} other{{hours} h ago}}'**
  String notificationHoursAgo(int hours);

  /// No description provided for @notificationYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get notificationYesterday;

  /// No description provided for @notificationUnreadLabel.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get notificationUnreadLabel;

  /// No description provided for @planWeekTitle.
  ///
  /// In en, this message translates to:
  /// **'Week {week} plan'**
  String planWeekTitle(int week);

  /// No description provided for @planWeekTabs.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get planWeekTabs;

  /// No description provided for @planDayKm.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String planDayKm(String km);

  /// No description provided for @planDayDone.
  ///
  /// In en, this message translates to:
  /// **'{count} done'**
  String planDayDone(int count);

  /// No description provided for @planWeekClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed · {done} of {total} visits done'**
  String planWeekClosed(int done, int total);

  /// No description provided for @planWeekMissed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 missed with a reason} other{{count} missed with a reason}}'**
  String planWeekMissed(int count);

  /// No description provided for @planWeekRunning.
  ///
  /// In en, this message translates to:
  /// **'Approved by your manager. Locked; add unplanned visits from Today.'**
  String get planWeekRunning;

  /// No description provided for @planWeekNone.
  ///
  /// In en, this message translates to:
  /// **'No plan for this week'**
  String get planWeekNone;

  /// No description provided for @planWeekNoneHelp.
  ///
  /// In en, this message translates to:
  /// **'Plans show here once your manager has them.'**
  String get planWeekNoneHelp;

  /// No description provided for @planVisitDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get planVisitDone;

  /// No description provided for @planVisitMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get planVisitMissed;

  /// No description provided for @planVisitNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get planVisitNext;

  /// No description provided for @planVisitSingle.
  ///
  /// In en, this message translates to:
  /// **'Single'**
  String get planVisitSingle;

  /// No description provided for @planVisitDouble.
  ///
  /// In en, this message translates to:
  /// **'Double'**
  String get planVisitDouble;

  /// No description provided for @planVisitTriple.
  ///
  /// In en, this message translates to:
  /// **'Triple'**
  String get planVisitTriple;

  /// No description provided for @planVisitWith.
  ///
  /// In en, this message translates to:
  /// **'with {names}'**
  String planVisitWith(String names);

  /// No description provided for @planCoreRate.
  ///
  /// In en, this message translates to:
  /// **'My Core Rate today: {actual} of {target} visits ({percent})'**
  String planCoreRate(int actual, int target, String percent);

  /// No description provided for @planToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get planToday;

  /// No description provided for @planEditDay.
  ///
  /// In en, this message translates to:
  /// **'Edit day'**
  String get planEditDay;

  /// No description provided for @planDaySheetTitle.
  ///
  /// In en, this message translates to:
  /// **'{day} · week {week}'**
  String planDaySheetTitle(String day, int week);

  /// No description provided for @planNoVisitsThisDay.
  ///
  /// In en, this message translates to:
  /// **'No visits on this day.'**
  String get planNoVisitsThisDay;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
