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

  /// Corner banner shown when the app runs against the mock backend.
  ///
  /// In en, this message translates to:
  /// **'Demo data'**
  String get mockBanner;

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
