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

  @override
  String get planThreeWeeks => 'Three weeks';

  @override
  String get planLastWeek => 'Last week';

  @override
  String get planThisWeek => 'This week';

  @override
  String get planNextWeek => 'Next week';

  @override
  String get planNoPlanShort => 'No plan';

  @override
  String get planChipDraft => 'Draft';

  @override
  String get planChipSubmitted => 'Waiting';

  @override
  String get planChipApproved => 'Approved';

  @override
  String get planChipRejected => 'Sent back';

  @override
  String get planCopyWeek => 'Copy this week';

  @override
  String get planCopyWeekSub =>
      'Same doctors and times as this week. Change what you need.';

  @override
  String get planShortest => 'Shortest route';

  @override
  String get planManagerEdited => 'Your manager changed this plan';

  @override
  String planChangeAdded(String time) {
    return 'Added at $time';
  }

  @override
  String planChangeRemoved(String time) {
    return 'Removed (was $time)';
  }

  @override
  String planChangeMoved(String from, String to) {
    return 'Moved from $from to $to';
  }

  @override
  String get planGotIt => 'Got it';

  @override
  String get planDemoEdit => 'Demo: manager changes the plan';

  @override
  String get todayNoVisits => 'No visits scheduled today';

  @override
  String get todayNoVisitsHelp =>
      'Visits come from your approved weekly plan. You can still add an unplanned visit.';

  @override
  String todayProgress(int done, int total) {
    return '$done of $total visits done';
  }

  @override
  String get todayNext => 'Next visit';

  @override
  String get todayStops => 'Today\'s stops';

  @override
  String greetMorning(String name) {
    return 'Good morning, $name';
  }

  @override
  String greetAfternoon(String name) {
    return 'Good afternoon, $name';
  }

  @override
  String greetEvening(String name) {
    return 'Good evening, $name';
  }

  @override
  String todayStopsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stops',
      one: '1 stop',
    );
    return '$_temp0';
  }

  @override
  String get visitStart => 'Start visit';

  @override
  String get visitContinue => 'Continue visit';

  @override
  String get visitAddUnplanned => 'Add unplanned visit';

  @override
  String get visitPickAccount => 'Who are you visiting?';

  @override
  String get visitStatusDone => 'Done';

  @override
  String get visitStatusInProgress => 'In progress';

  @override
  String get visitUnplanned => 'Unplanned';

  @override
  String get checkInTitle => 'Check in';

  @override
  String get checkInHelp =>
      'Check in when you arrive. Your location is read once, now.';

  @override
  String get checkInNoPin =>
      'This doctor has no map pin yet, so the check-in is recorded without a distance.';

  @override
  String get checkInButton => 'Check in here';

  @override
  String get checkInLocating => 'Finding your location…';

  @override
  String get checkInDenied =>
      'Location is needed to check in. Allow it when the phone asks.';

  @override
  String get checkInDeniedForever =>
      'Location is blocked for this app. Allow it in Settings, then try again.';

  @override
  String get checkInOff =>
      'Location is off on this phone. Turn it on, then try again.';

  @override
  String get checkInUnavailable =>
      'Could not find your location. Move near a window or outside and try again.';

  @override
  String get checkInOpenSettings => 'Open settings';

  @override
  String get checkInTryAgain => 'Try again';

  @override
  String checkInFar(int distance, int radius) {
    return 'You are $distance m from the clinic (zone $radius m).';
  }

  @override
  String get checkInFarHelp =>
      'You can still check in. Give a reason; your supervisor will see it.';

  @override
  String get checkInFarReason => 'Reason';

  @override
  String get checkInAnyway => 'Check in anyway';

  @override
  String checkInDone(String time, int distance) {
    return 'Checked in at $time · $distance m from the clinic';
  }

  @override
  String checkInDoneNoPin(String time) {
    return 'Checked in at $time';
  }

  @override
  String get checkInFlagged =>
      'Outside the zone. Your supervisor will see your reason.';

  @override
  String get checkInMocked =>
      'Mock location detected. Your supervisor will see it.';

  @override
  String get visitProducts => 'Products presented';

  @override
  String get visitFeedback => 'Doctor\'s feedback';

  @override
  String get feedbackPositive => 'Positive';

  @override
  String get feedbackNeutral => 'Neutral';

  @override
  String get feedbackConcerned => 'Concerned';

  @override
  String get visitNotes => 'Notes';

  @override
  String get visitVoiceNotes => 'Voice notes';

  @override
  String get visitRecord => 'Tap to record';

  @override
  String get visitStopRecording => 'Stop recording';

  @override
  String get visitRecording => 'Recording';

  @override
  String get visitVoiceLimit => 'Up to 2 minutes each.';

  @override
  String visitVoiceNote(int n) {
    return 'Note $n';
  }

  @override
  String get visitDeleteNote => 'Delete';

  @override
  String get visitMicDenied =>
      'The microphone is needed for voice notes. Allow it in Settings.';

  @override
  String get visitFinish => 'Finish visit';

  @override
  String get visitRatingHelp =>
      'Rate each product you presented, 1 to 5 stars.';

  @override
  String visitStars(int count) {
    return '$count of 5 stars';
  }

  @override
  String get visitJoint => 'My manager joined this visit';

  @override
  String get visitRequests => 'Doctor requests';

  @override
  String get visitAddRequest => 'Add request';

  @override
  String get visitReminders => 'Reminders';

  @override
  String get visitAddReminder => 'Add reminder';

  @override
  String get visitSaveItem => 'Save';

  @override
  String get requestSamples => 'Samples';

  @override
  String get requestLiterature => 'Literature';

  @override
  String get requestMedicalInfo => 'Medical information';

  @override
  String get requestMeeting => 'Meeting or event';

  @override
  String get requestOther => 'Other';

  @override
  String get requestNote => 'Details (optional)';

  @override
  String get reminderNote => 'What to follow up';

  @override
  String get reminderTomorrow => 'Tomorrow';

  @override
  String get reminderNextWeek => 'In a week';

  @override
  String get reminderTwoWeeks => 'In 2 weeks';

  @override
  String reminderDue(String date) {
    return 'Due $date';
  }

  @override
  String get finishNoProduct => 'Pick at least one product you presented.';

  @override
  String get finishUnrated => 'Rate every product you presented, 1 to 5 stars.';

  @override
  String get followUps => 'Follow-ups';

  @override
  String followUpsDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reminders due',
      one: '1 reminder due',
      zero: 'Nothing due today',
    );
    return '$_temp0';
  }

  @override
  String get followUpsNoReminders => 'No open reminders.';

  @override
  String get followUpsNoRequests => 'No doctor requests yet.';

  @override
  String get requestSending => 'Waiting to send';

  @override
  String get requestOpen => 'Open';

  @override
  String get requestDone => 'Done';

  @override
  String get reminderMarkDone => 'Mark done';

  @override
  String get checkInNoPinPharmacy =>
      'This pharmacy has no map pin yet, so the check-in is recorded without a distance.';

  @override
  String checkInFarPharmacy(int distance, int radius) {
    return 'You are $distance m from the pharmacy (zone $radius m).';
  }

  @override
  String checkInDonePharmacy(String time, int distance) {
    return 'Checked in at $time · $distance m from the pharmacy';
  }

  @override
  String egp(String amount) {
    return 'EGP $amount';
  }

  @override
  String get payCash => 'Cash on delivery';

  @override
  String get payCredit => 'Credit';

  @override
  String get salesDeliveriesToday => 'Deliveries today';

  @override
  String deliveriesDone(int done, int total) {
    return '$done of $total delivered';
  }

  @override
  String get deliveriesNone => 'No deliveries today.';

  @override
  String get salesSuggested => 'Suggested visits';

  @override
  String get salesNoSuggestions => 'Nothing to suggest today.';

  @override
  String suggestStaleStock(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Stock last updated $days days ago',
      one: 'Stock last updated yesterday',
    );
    return '$_temp0';
  }

  @override
  String suggestNoVisit(int days) {
    return 'No visit for $days days';
  }

  @override
  String get deliveryPreparing => 'Preparing';

  @override
  String get deliveryOnTheWay => 'On the way';

  @override
  String get deliveryDelivered => 'Delivered';

  @override
  String get deliveryNotSent => 'Not sent yet; it syncs when you have signal.';

  @override
  String deliveryProducts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products',
      one: '1 product',
    );
    return '$_temp0';
  }

  @override
  String get deliveryStart => 'Start delivery';

  @override
  String get deliveryStarted =>
      'On the way. The pharmacy is told when this syncs.';

  @override
  String get deliveryCheckInDeliver => 'Check in and deliver';

  @override
  String deliveryDeliveredAt(String time) {
    return 'Delivered at $time';
  }

  @override
  String deliveryTitle(String id) {
    return 'Order #$id';
  }

  @override
  String get deliveryItems => 'Items';

  @override
  String get deliveryProof => 'Proof of delivery';

  @override
  String get deliveryPhotoHelp => 'Photo of the delivered order (required).';

  @override
  String get deliveryTakePhoto => 'Take photo';

  @override
  String get deliveryRetake => 'Retake photo';

  @override
  String get deliveryPhotoMissing => 'Add the delivery photo first.';

  @override
  String get deliveryCameraDenied =>
      'The camera is blocked for this app. Allow it in Settings, then try again.';

  @override
  String get deliveryConfirm => 'Confirm delivered';

  @override
  String get deliveryDone => 'Delivered. It syncs when you have signal.';

  @override
  String get pharmaciesSearch => 'Search pharmacy';

  @override
  String get pharmaciesEmpty =>
      'No pharmacies yet. They arrive with the next sync.';

  @override
  String get pharmaciesNoMatch => 'No pharmacy matches your search.';

  @override
  String pharmacyStockUpdated(String date) {
    return 'Stock updated $date';
  }

  @override
  String get pharmacyContact => 'Contact';

  @override
  String get pharmacyPhone => 'Phone';

  @override
  String get pharmacyBestTime => 'Best time to reach';

  @override
  String get pharmacyStock => 'Stock';

  @override
  String get pharmacyNoStock => 'No stock reported yet.';

  @override
  String pharmacyVisited(String time) {
    return 'Visited today at $time';
  }

  @override
  String get pharmacyVisitTitle => 'Pharmacy visit';

  @override
  String get visitCheckDisplayed => 'Products displayed well';

  @override
  String get visitCheckStock => 'Stock checked and updated';

  @override
  String get visitCheckOffer => 'Offer explained to the pharmacist';

  @override
  String get pharmacyVisitNote => 'Note';

  @override
  String get pharmacyVisitSave => 'Save visit';

  @override
  String get pharmacyVisitSaved =>
      'Pharmacy visit saved. It syncs when you have signal.';

  @override
  String get orderOnBehalf => 'Order on behalf';

  @override
  String get orderNoProducts => 'No products can be ordered yet.';

  @override
  String orderDiscount(String pct) {
    return '$pct% off';
  }

  @override
  String get orderLess => 'Less';

  @override
  String get orderMore => 'More';

  @override
  String get orderSetQty => 'OK';

  @override
  String get orderToTeleSales => 'Goes to tele sales like any pharmacy order.';

  @override
  String get orderEstimate => 'Estimated total before cash discount';

  @override
  String get orderEstimateNote => 'The company sets the final price.';

  @override
  String get orderSend => 'Send order';

  @override
  String get orderSent =>
      'Order sent to tele sales. It syncs when you have signal.';

  @override
  String orderNumber(String number) {
    return 'Order #$number';
  }

  @override
  String get orderNotSent => 'Waiting to send';

  @override
  String orderPacks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count packs',
      one: '1 pack',
    );
    return '$_temp0';
  }

  @override
  String get orderStatusPreorder => 'Pre-order';

  @override
  String get orderStatusRequested => 'Requested';

  @override
  String get orderStatusAwaiting => 'Awaiting discount decision';

  @override
  String get orderStatusAccepted => 'Accepted';

  @override
  String get orderStatusPreparing => 'Preparing';

  @override
  String get orderStatusOnTheWay => 'On the way';

  @override
  String get orderStatusDelivered => 'Delivered';

  @override
  String get orderStatusCancelled => 'Cancelled';

  @override
  String get orderStatusRejected => 'Rejected';

  @override
  String get pharmacyOrders => 'Orders on behalf';

  @override
  String get pharmacyReturns => 'Returns';

  @override
  String get pharmacyNoOrders => 'No orders yet.';

  @override
  String get pharmacyNoReturns => 'No returns yet.';

  @override
  String get returnNew => 'New return';

  @override
  String get returnTitle => 'Expired-stock return';

  @override
  String get returnPickPharmacy => 'Which pharmacy is the return for?';

  @override
  String get returnProduct => 'Product';

  @override
  String get returnQty => 'Quantity (packs)';

  @override
  String get returnExpiry => 'Expiry month';

  @override
  String get returnBatch => 'Batch number';

  @override
  String get returnPhoto => 'Photo of the packs (optional)';

  @override
  String get returnPhotoAdded => 'Photo added';

  @override
  String get returnSend => 'Send for approval';

  @override
  String get returnSent =>
      'Return sent for approval. It syncs when you have signal.';

  @override
  String get returnNeedProduct => 'Choose the product';

  @override
  String get returnNeedQty => 'Enter 1 to 9999 packs';

  @override
  String get returnNeedExpiry => 'Choose the expiry month';

  @override
  String get returnNeedBatch => 'Enter the batch number';

  @override
  String returnLine(String product, int qty) {
    return '$product × $qty';
  }

  @override
  String returnDetails(String month, String batch) {
    return 'Expiry $month · batch $batch';
  }

  @override
  String get returnStatusPending => 'Waiting for approval';

  @override
  String get returnStatusApproved => 'Approved';

  @override
  String get returnStatusRejected => 'Rejected';

  @override
  String get returnReplacement => 'Replacement on the next delivery';

  @override
  String get returnsEmpty =>
      'No returns yet. Raise one from here or from a pharmacy.';

  @override
  String get visitShelfTitle => 'Products on the shelf';

  @override
  String get visitShelfHelp =>
      'Count the packs on the shelf. Leave – for a product you did not count.';

  @override
  String get visitNotCounted => 'Not counted';

  @override
  String get visitNotOnShelf => 'Not on the shelf';

  @override
  String get visitOnShelf => 'On the shelf';

  @override
  String visitLastCount(int qty, String date) {
    return 'Last count $qty · $date';
  }

  @override
  String get visitShelfPhoto => 'Shelf photo (optional)';

  @override
  String get visitNoProducts => 'No products to count yet.';

  @override
  String doctorsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count doctors',
      one: '1 doctor',
    );
    return '$_temp0';
  }

  @override
  String get doctorsSearch => 'Search name or clinic';

  @override
  String get doctorsAll => 'All';

  @override
  String doctorsClass(String cls) {
    return 'Class $cls';
  }

  @override
  String get doctorsAllSpecialties => 'All specialties';

  @override
  String get doctorsEmpty => 'No doctors yet. They arrive with your next sync.';

  @override
  String get doctorsNoMatch => 'No doctor matches.';

  @override
  String doctorSpecClass(String specialty, String cls) {
    return '$specialty · Class $cls';
  }

  @override
  String get doctorVisitsAllowed => 'Visits allowed';

  @override
  String get doctorProfile => 'Profile';

  @override
  String get doctorFactTitle => 'Title';

  @override
  String get doctorFactStaff => 'University staff';

  @override
  String get doctorFactPatients => 'Patients';

  @override
  String get doctorFactPatientClass => 'Patient class';

  @override
  String get doctorFactPrescriber => 'Prescriber';

  @override
  String get doctorFactVisitClass => 'Visit class';

  @override
  String get doctorFactArea => 'Area';

  @override
  String get doctorFactGovernorate => 'Governorate';

  @override
  String get doctorFactPhone => 'Phone';

  @override
  String get doctorNotAdded => 'Not added';

  @override
  String get doctorYes => 'Yes';

  @override
  String get doctorNo => 'No';

  @override
  String get doctorTitleProf => 'Professor';

  @override
  String get doctorTitleAprof => 'Assistant professor';

  @override
  String get doctorTitleLect => 'Lecturer';

  @override
  String get doctorTitleCons => 'Consultant';

  @override
  String get doctorTitleSpec => 'Specialist';

  @override
  String get doctorTitleRes => 'Resident';

  @override
  String get doctorTitleGp => 'General practitioner';

  @override
  String get doctorPatientsA => 'Under 10 a day';

  @override
  String get doctorPatientsB => '10–20 a day';

  @override
  String get doctorPatientsC => '20–40 a day';

  @override
  String get doctorPatientsD => 'Over 40 a day';

  @override
  String get doctorLinkedPharmacies => 'Linked pharmacies';

  @override
  String get doctorNoPharmacies => 'No linked pharmacies yet.';

  @override
  String get doctorLastVisits => 'Last visits';

  @override
  String get doctorNoVisits => 'No visits yet.';

  @override
  String doctorVisitSamples(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count samples',
      one: '1 sample',
      zero: 'no samples',
    );
    return '$_temp0';
  }

  @override
  String get doctorVisitWaiting => 'Waiting to send';

  @override
  String doctorOpenRequest(String note) {
    return 'Open request: $note';
  }

  @override
  String get doctorSuggestChange => 'Suggest a change';

  @override
  String get doctorChangeHelp => 'Your manager approves it before it changes.';

  @override
  String get doctorSendToManager => 'Send to my manager';

  @override
  String get doctorChangePending =>
      'You suggested changes to this profile. Waiting for your manager.';

  @override
  String get doctorChangeNothing => 'Change something first.';

  @override
  String get doctorSuggestNew => 'Suggest a doctor';

  @override
  String get doctorSuggestTitle => 'Suggest a new doctor';

  @override
  String get doctorSuggestName => 'Name';

  @override
  String get doctorSuggestSpecialty => 'Specialty';

  @override
  String get doctorSuggestPlace => 'Clinic or area';

  @override
  String doctorSuggestSent(String name) {
    return 'Suggested $name. Waiting for your manager.';
  }

  @override
  String get doctorPhoneOptional => 'Phone (optional)';

  @override
  String pastVisitCheckedIn(String time) {
    return 'Checked in $time';
  }

  @override
  String pastVisitMetres(int n) {
    return '$n m';
  }

  @override
  String pastVisitMinutes(int n) {
    return '$n min in the clinic';
  }

  @override
  String get pastVisitNoProducts => 'No products recorded.';

  @override
  String get pastVisitTimePerSlide => 'Time per slide';

  @override
  String get pastVisitSamplesGiven => 'Samples given';

  @override
  String pastVisitSampleLine(int qty, String name) {
    return '$qty × $name';
  }

  @override
  String get pastVisitSigned => 'Signed by the doctor';

  @override
  String get pastVisitNoSamples => 'No samples given.';

  @override
  String get pastVisitFeedback => 'Feedback';

  @override
  String pastVisitRequest(String request) {
    return 'Request: $request';
  }

  @override
  String get pastVisitVoiceNote => 'Voice note';

  @override
  String get requestButton => 'Request';

  @override
  String get requestTitle => 'Doctor request';

  @override
  String get requestNormal => 'Normal';

  @override
  String get requestNormalHint => 'Reminder';

  @override
  String get requestManager => 'My manager';

  @override
  String get requestManagerHint => 'Joint visit';

  @override
  String get requestMarketing => 'Marketing';

  @override
  String get requestMarketingHint => 'Needs approval';

  @override
  String get requestWhat => 'What did the doctor ask for?';

  @override
  String get requestWhatHint => 'Patient leaflets in Arabic';

  @override
  String get requestDay => 'Day';

  @override
  String get requestTime => 'Time';

  @override
  String get requestMarketingType => 'Type';

  @override
  String get requestProducts => 'Products it supports';

  @override
  String get requestPickProduct => 'Pick at least one product.';

  @override
  String get requestEstimate => 'Estimated cost (EGP)';

  @override
  String get requestPurpose => 'What is it for?';

  @override
  String get requestPurposeHint =>
      'Awareness day at the clinic, about 60 patients';

  @override
  String get requestActualLater =>
      'After the activity you record what was actually spent, with the receipt.';

  @override
  String get requestSave => 'Save request';

  @override
  String get requestSendManager => 'Send to my manager';

  @override
  String get requestSavedNormal => 'Saved. It shows at your next visit.';

  @override
  String get requestSentJoint =>
      'Sent to your manager to schedule a joint visit.';

  @override
  String get requestSentMarketing => 'Sent to your manager for approval.';

  @override
  String get marketingConf => 'Conference sponsorship';

  @override
  String get marketingLecture => 'Lecture or CME event';

  @override
  String get marketingGift => 'Medical gift or equipment';

  @override
  String get marketingClinic => 'Clinic support';

  @override
  String get marketingOther => 'Other';

  @override
  String doctorJointPending(String when) {
    return 'Joint visit asked for $when. Waiting for your manager.';
  }

  @override
  String doctorMarketingPending(String type) {
    return 'Marketing request: $type. Waiting for your manager.';
  }

  @override
  String get visitPresentations => 'Presentations';

  @override
  String get visitNoDecks =>
      'No decks on this phone yet. They arrive with the next sync.';

  @override
  String visitDeckInfo(int count) {
    return '$count slides · on this phone';
  }

  @override
  String get visitPresent => 'Present';

  @override
  String visitPresented(String time) {
    return 'Presented · $time';
  }

  @override
  String deckProgress(String name, int index, int count) {
    return '$name · $index/$count';
  }

  @override
  String get deckClose => 'Close';

  @override
  String get deckBack => 'Back';

  @override
  String get deckNext => 'Next';

  @override
  String get deckFinish => 'Finish';

  @override
  String get deckSaved => 'Time per slide saved to this visit';

  @override
  String get visitSamples => 'Samples given';

  @override
  String get visitSamplesAdd => 'Add product';

  @override
  String get visitSamplesNoBag => 'No samples in your bag.';

  @override
  String get visitSamplesNone => 'No samples handed out yet.';

  @override
  String samplesLeftInBag(int count) {
    return '$count left in your bag';
  }

  @override
  String get visitSignature => 'Doctor\'s signature';

  @override
  String visitSignedAt(String name, String time) {
    return 'Signed by $name · $time';
  }

  @override
  String get visitSignatureNeeded => 'Needed for every sample handed out';

  @override
  String get visitSignatureCollect => 'Collect';

  @override
  String get finishUnsigned =>
      'Collect the doctor\'s signature for the samples.';

  @override
  String get signatureTitle => 'Doctor\'s signature';

  @override
  String get signatureClear => 'Clear';

  @override
  String signatureHelp(String name, int units) {
    return '$name signs for $units sample units.';
  }

  @override
  String get signatureHint => 'Sign here';

  @override
  String get signatureSave => 'Save signature';

  @override
  String get summaryTitle => 'Visit saved';

  @override
  String summaryDone(String name) {
    return '$name · done';
  }

  @override
  String summarySavedSamples(int units) {
    return '$units sample units recorded and taken from your bag. Saved on the phone; it syncs when you have signal.';
  }

  @override
  String get summarySaved =>
      'Saved on the phone; it syncs when you have signal.';

  @override
  String summaryMinutes(int minutes) {
    return '$minutes min in the clinic';
  }

  @override
  String summaryCheckedIn(String time) {
    return 'Checked in $time';
  }

  @override
  String summaryCheckedInAt(String time, int distance) {
    return 'Checked in $time · $distance m';
  }

  @override
  String summaryUnits(int count) {
    return '$count sample units';
  }

  @override
  String summaryVoice(int count) {
    return '$count voice notes';
  }

  @override
  String get summaryBack => 'Back to today';

  @override
  String get samplesTitle => 'My samples';

  @override
  String get samplesSubtitle => 'This month\'s allocation';

  @override
  String samplesUnitsLeftOf(int total) {
    return 'units left of $total';
  }

  @override
  String samplesGiven(int count) {
    return 'Given $count';
  }

  @override
  String samplesInBag(int count) {
    return 'In your bag $count';
  }

  @override
  String samplesLow(String products) {
    return 'Running low: $products.';
  }

  @override
  String samplesRequestWaiting(int qty, String product) {
    return 'Request sent: $qty × $product. Waiting for your manager.';
  }

  @override
  String get samplesRequestMore => 'Request more samples';

  @override
  String get samplesInYourBag => 'In your bag';

  @override
  String get samplesRecent => 'Recent handouts';

  @override
  String get samplesNoHandouts => 'No samples handed out yet.';

  @override
  String get samplesOnPhone => 'On the phone';

  @override
  String get samplesSigned => 'Signed';

  @override
  String samplesBatch(String batch) {
    return 'Batch $batch';
  }

  @override
  String samplesExpiry(String date) {
    return 'exp $date';
  }

  @override
  String samplesOf(int total) {
    return 'of $total';
  }

  @override
  String get samplesRequestQty => 'Units';

  @override
  String get samplesRequestQtyError => 'Enter 1 to 9999 units.';

  @override
  String get samplesRequestNote => 'Note (optional)';

  @override
  String get samplesRequestSend => 'Send to my manager';

  @override
  String get samplesRequestSent => 'Sent to your manager.';

  @override
  String get visitAvailability => 'Products available';

  @override
  String get visitPharmacistFeedback => 'Pharmacist feedback';

  @override
  String pharmacyLinkedTo(String doctors) {
    return 'Linked to $doctors';
  }

  @override
  String get historyTitle => 'Visit history';

  @override
  String get historySearch => 'Search a doctor';

  @override
  String get historyAll => 'All';

  @override
  String get historyWeek => 'Last 7 days';

  @override
  String get historyMonth => 'Last 30 days';

  @override
  String historyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count visits',
      one: '1 visit',
    );
    return '$_temp0';
  }

  @override
  String get historyEmpty => 'No visits for this filter.';

  @override
  String get historySynced => 'Synced';

  @override
  String get targetsTitle => 'My targets';

  @override
  String get targetsEmpty => 'No targets for this month yet';

  @override
  String get targetsEmptyHelp =>
      'Your manager sets them. They show here after the next sync.';

  @override
  String targetsPeriod(String month) {
    return '$month · set by your manager';
  }

  @override
  String get targetsPharmacyOnce =>
      'Linked pharmacy sales count each pharmacy once, even when it is linked to several of your doctors.';

  @override
  String targetEgp(String actual, String goal) {
    return '$actual / $goal EGP';
  }

  @override
  String targetCount(String actual, String goal) {
    return '$actual / $goal';
  }

  @override
  String targetAchieved(int percent) {
    return '$percent% achieved';
  }

  @override
  String get targetClosesToday => 'Month closes today';

  @override
  String targetClosesIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Month closes in $days days',
      one: 'Month closes tomorrow',
    );
    return '$_temp0';
  }

  @override
  String get expensesTitle => 'Expenses';

  @override
  String get expensesPaidOutside => 'Paid back outside the app';

  @override
  String get expensesEmpty => 'No expenses yet';

  @override
  String get expenseNew => 'New expense';

  @override
  String get expenseFuel => 'Fuel';

  @override
  String get expenseTransport => 'Transport';

  @override
  String get expenseParking => 'Parking';

  @override
  String get expenseHospitality => 'Hospitality';

  @override
  String get expenseConference => 'Conference fees';

  @override
  String get expenseOther => 'Other';

  @override
  String get expensePending => 'Waiting for approval';

  @override
  String get expenseApproved => 'Approved';

  @override
  String get expenseRejected => 'Sent back';

  @override
  String get expenseType => 'Type';

  @override
  String get expenseNeedType => 'Pick the type.';

  @override
  String get expenseAmount => 'Amount (EGP)';

  @override
  String get expenseNeedAmount => 'Enter an amount from 0.01 to 100,000.';

  @override
  String expenseDate(String date) {
    return 'Date: $date';
  }

  @override
  String get expenseNote => 'Note (optional)';

  @override
  String get expenseReceipt => 'Receipt photo';

  @override
  String get expenseNeedReceipt => 'Add a photo of the receipt.';

  @override
  String get expenseSend => 'Send for approval';

  @override
  String get expenseSent =>
      'Expense saved. It goes to your manager when you have signal.';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsEmpty => 'No notifications';

  @override
  String get notificationsEmptyHelp =>
      'Approvals, returns and messages from your manager show here.';

  @override
  String get notificationsReadAll => 'Mark all as read';

  @override
  String notificationsUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unread',
      one: '1 unread',
    );
    return '$_temp0';
  }

  @override
  String notificationsBell(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Notifications, $count unread',
      one: 'Notifications, 1 unread',
      zero: 'Notifications',
    );
    return '$_temp0';
  }

  @override
  String get notificationJustNow => 'Just now';

  @override
  String notificationMinutesAgo(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes min ago',
      one: '1 min ago',
    );
    return '$_temp0';
  }

  @override
  String notificationHoursAgo(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours h ago',
      one: '1 h ago',
    );
    return '$_temp0';
  }

  @override
  String get notificationYesterday => 'Yesterday';

  @override
  String get notificationUnreadLabel => 'Unread';

  @override
  String planWeekTitle(int week) {
    return 'Week $week plan';
  }

  @override
  String get planWeekTabs => 'Week';

  @override
  String planDayKm(String km) {
    return '$km km';
  }

  @override
  String planDayDone(int count) {
    return '$count done';
  }

  @override
  String planWeekClosed(int done, int total) {
    return 'Closed · $done of $total visits done';
  }

  @override
  String planWeekMissed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count missed with a reason',
      one: '1 missed with a reason',
    );
    return '$_temp0';
  }

  @override
  String get planWeekRunning =>
      'Approved by your manager. Locked; add unplanned visits from Today.';

  @override
  String get planWeekNone => 'No plan for this week';

  @override
  String get planWeekNoneHelp => 'Plans show here once your manager has them.';

  @override
  String get planVisitDone => 'Done';

  @override
  String get planVisitMissed => 'Missed';

  @override
  String get planVisitNext => 'Next';

  @override
  String get planVisitSingle => 'Single';

  @override
  String get planVisitDouble => 'Double';

  @override
  String get planVisitTriple => 'Triple';

  @override
  String planVisitWith(String names) => 'with $names';

  @override
  String planCoreRate(int actual, int target, String percent) => 'My Core Rate today: $actual of $target visits ($percent)';

  @override
  String get planToday => 'Today';

  @override
  String get planEditDay => 'Edit day';

  @override
  String planDaySheetTitle(String day, int week) {
    return '$day · week $week';
  }

  @override
  String get planNoVisitsThisDay => 'No visits on this day.';
}
