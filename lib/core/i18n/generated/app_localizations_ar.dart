// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'تطبيق الميدان';

  @override
  String get loading => 'جارٍ التحميل…';

  @override
  String get signInTitle => 'تسجيل الدخول';

  @override
  String get signInSubtitle =>
      'استخدم البريد الإلكتروني أو رقم الموبايل المسجل لك لدى شركتك.';

  @override
  String get identifierLabel => 'البريد الإلكتروني أو رقم الموبايل';

  @override
  String get passwordLabel => 'كلمة المرور';

  @override
  String get signInButton => 'دخول';

  @override
  String get fieldRequired => 'مطلوب';

  @override
  String get errorInvalidCredentials =>
      'البريد أو رقم الموبايل أو كلمة المرور غير صحيحة.';

  @override
  String get errorTooManyAttempts =>
      'محاولات كثيرة. انتظر دقيقة ثم حاول مرة أخرى.';

  @override
  String get errorNetwork =>
      'لا يوجد اتصال بالخادم. تحقق من الإنترنت وحاول مرة أخرى.';

  @override
  String get errorNotFieldUser =>
      'هذا الحساب ليس حساب مندوب طبي أو مندوب مبيعات.';

  @override
  String get errorUnexpected => 'حدث خطأ. حاول مرة أخرى.';

  @override
  String get tabToday => 'اليوم';

  @override
  String get tabPlan => 'الخطة';

  @override
  String get tabDoctors => 'الأطباء';

  @override
  String get tabSamples => 'العينات';

  @override
  String get tabPharmacies => 'الصيدليات';

  @override
  String get tabDeliveries => 'التوصيلات';

  @override
  String get tabReturns => 'المرتجعات';

  @override
  String get tabMore => 'المزيد';

  @override
  String get comingSoon => 'هذه الشاشة متاحة في تحديث قادم.';

  @override
  String get roleMedical => 'مندوب طبي';

  @override
  String get roleSales => 'مندوب مبيعات';

  @override
  String get workingAs => 'تعمل بصفة';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get signOutConfirmTitle => 'تسجيل الخروج؟';

  @override
  String get signOutConfirmBody =>
      'ستُحذف جلستك من هذا الهاتف. سجّل الدخول مرة أخرى لمتابعة العمل.';

  @override
  String get cancel => 'إلغاء';

  @override
  String get syncCentre => 'مركز المزامنة';

  @override
  String get syncAllDone => 'تمت مزامنة كل شيء.';

  @override
  String syncPendingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تغيير في انتظار الإرسال',
      few: '$count تغييرات في انتظار الإرسال',
      two: 'تغييران في انتظار الإرسال',
      one: 'تغيير واحد في انتظار الإرسال',
    );
    return '$_temp0';
  }

  @override
  String syncNeedsReview(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تغيير يحتاج إلى مراجعتك',
      few: '$count تغييرات تحتاج إلى مراجعتك',
      two: 'تغييران يحتاجان إلى مراجعتك',
      one: 'تغيير واحد يحتاج إلى مراجعتك',
    );
    return '$_temp0';
  }

  @override
  String get syncNow => 'زامن الآن';

  @override
  String get syncSyncing => 'جارٍ المزامنة…';

  @override
  String get syncOffline =>
      'لا يوجد اتصال. تغييراتك محفوظة على هذا الهاتف وستُرسل تلقائيًا.';

  @override
  String get syncServerError =>
      'لم يستجب الخادم. سيعيد التطبيق المحاولة تلقائيًا.';

  @override
  String get syncSessionExpired =>
      'انتهت جلستك. سجّل الدخول مرة أخرى لإرسال تغييراتك؛ ستبقى على هذا الهاتف.';

  @override
  String get syncSignInAgain => 'تسجيل الدخول مرة أخرى';

  @override
  String syncLastSynced(String time) {
    return 'آخر مزامنة $time';
  }

  @override
  String get syncNeverSynced => 'لم تتم المزامنة بعد';

  @override
  String get syncStatusPending => 'في انتظار الإرسال';

  @override
  String get syncStatusConflict => 'تم تغييره على الخادم';

  @override
  String get syncStatusRejected => 'رفضه الخادم';

  @override
  String syncAttempts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count محاولة فاشلة',
      few: '$count محاولات فاشلة',
      two: 'محاولتان فاشلتان',
      one: 'محاولة واحدة فاشلة',
    );
    return '$_temp0';
  }

  @override
  String get syncYourVersion => 'نسختك';

  @override
  String get syncServerVersion => 'نسخة الخادم';

  @override
  String get syncKeepMine => 'احتفظ بنسختي';

  @override
  String get syncUseServer => 'استخدم نسخة الخادم';

  @override
  String get syncDiscard => 'تجاهل';

  @override
  String syncReason(String reason) {
    return 'السبب: $reason';
  }

  @override
  String get syncDemoTitle => 'أدوات تجريبية';

  @override
  String get syncDemoAdd => 'إضافة تغيير تجريبي';

  @override
  String get syncDemoConflict => 'إضافة تعارض تجريبي';

  @override
  String get syncDemoReject => 'إضافة رفض تجريبي';

  @override
  String signOutUnsyncedWarning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تغيير لم يُرسل بعد وسيُحذف من هذا الهاتف.',
      few: '$count تغييرات لم تُرسل بعد وستُحذف من هذا الهاتف.',
      two: 'تغييران لم يُرسلا بعد وسيُحذفان من هذا الهاتف.',
      one: 'تغيير واحد لم يُرسل بعد وسيُحذف من هذا الهاتف.',
    );
    return '$_temp0';
  }

  @override
  String get language => 'اللغة';

  @override
  String get languageSystem => 'إعداد الهاتف';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'العربية';

  @override
  String planWeekOf(String range) {
    return 'أسبوع $range';
  }

  @override
  String planNoPlanTitle(String range) {
    return 'لا توجد خطة بعد لـ $range';
  }

  @override
  String get planNoPlanBody => 'يراجعها مديرك قبل بداية الأسبوع.';

  @override
  String get planAutoOptions => 'اقتراحات تلقائية';

  @override
  String get planAutoOptionsSub => 'مسارات حسب المسافة ومواعيد الزيارة';

  @override
  String get planFromScratch => 'البناء من البداية';

  @override
  String get planFromScratchSub => 'اختر الأطباء يومًا بيوم';

  @override
  String get planStatusDraft => 'مسودة محفوظة على الهاتف. أرسلها للاعتماد.';

  @override
  String get planStatusDraftResubmit =>
      'التعديلات محفوظة على الهاتف. أرسلها مرة أخرى.';

  @override
  String get planStatusWaitingToSend => 'تم الإرسال. ستصل عند توفر الاتصال.';

  @override
  String get planStatusSubmitted => 'بانتظار مديرك. يمكنك التعديل حتى يقرر.';

  @override
  String get planStatusApproved => 'معتمدة ومقفلة للتعديل.';

  @override
  String get planStatusRejected => 'أعادها مديرك';

  @override
  String planVisitCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count زيارة',
      few: '$count زيارات',
      two: 'زيارتان',
      one: 'زيارة واحدة',
      zero: 'لا زيارات',
    );
    return '$_temp0';
  }

  @override
  String get planStatVisits => 'زيارة';

  @override
  String get planStatDoctors => 'طبيب';

  @override
  String get planStatOffHours => 'خارج المواعيد';

  @override
  String get dayTypeField => 'ميداني';

  @override
  String get dayTypeTraining => 'تدريب';

  @override
  String get dayTypeLeave => 'إجازة';

  @override
  String get dayTypeMeeting => 'اجتماع';

  @override
  String get planEdit => 'تعديل';

  @override
  String get planSubmit => 'إرسال';

  @override
  String get planResubmit => 'إعادة الإرسال';

  @override
  String get planEditTitle => 'تعديل الخطة';

  @override
  String get planEditSaved => 'تُحفظ التعديلات على الهاتف';

  @override
  String get planDayType => 'نوع اليوم';

  @override
  String get planNoVisitsDayType =>
      'لا زيارات في هذا اليوم ولا يُحتسب في التغطية.';

  @override
  String get planNoVisitsYet => 'لا زيارات بعد.';

  @override
  String get planAddVisit => 'إضافة طبيب أو صيدلية';

  @override
  String planAllowed(String window) {
    return 'مسموح $window';
  }

  @override
  String get planOutsideHours => 'خارج المواعيد المسموحة';

  @override
  String planRemoved(String name) {
    return 'تمت إزالة $name';
  }

  @override
  String get planUndo => 'تراجع';

  @override
  String get planAllAdded => 'كل أطبائك في هذا اليوم بالفعل.';

  @override
  String get planNoAccounts =>
      'لم تصل قائمة أطبائك بعد. زامن عند توفر الاتصال.';

  @override
  String get planChangeTime => 'تغيير الوقت';

  @override
  String get planRemove => 'إزالة';

  @override
  String get planReviewTitle => 'مراجعة وإرسال';

  @override
  String get planReviewOffHours => 'زيارات خارج المواعيد المسموحة';

  @override
  String get planReviewOffHoursHelp => 'اكتب سببًا لكل زيارة؛ يراه مديرك.';

  @override
  String get planReasonLabel => 'السبب';

  @override
  String get planReviewEmpty => 'أضف زيارة واحدة على الأقل قبل الإرسال.';

  @override
  String get planSent => 'أُرسلت إلى مديرك';

  @override
  String planOption(int n) {
    return 'اقتراح $n';
  }

  @override
  String get planKm => 'كم';

  @override
  String get planHours => 'ساعة';

  @override
  String get planSelected => 'مختار';

  @override
  String get planUseOption => 'استخدم هذا الاقتراح';

  @override
  String get planOptionsHint =>
      'مسار جيد وليس مثاليًا. يمكنك تعديل أي زيارة بعد الاختيار.';

  @override
  String get planOptionsOffline =>
      'الاقتراحات تحتاج اتصالًا. حاول مرة أخرى عند الاتصال أو ابنِ الخطة بنفسك.';

  @override
  String get planRetry => 'حاول مرة أخرى';

  @override
  String get planDemoApprove => 'تجريبي: المدير يعتمد';

  @override
  String get planDemoReject => 'تجريبي: المدير يعيدها';

  @override
  String get planDemoRejectReason =>
      'انقل زيارة مسائية واحدة إلى الصباح من فضلك.';

  @override
  String get planThreeWeeks => 'ثلاثة أسابيع';

  @override
  String get planLastWeek => 'الأسبوع الماضي';

  @override
  String get planThisWeek => 'هذا الأسبوع';

  @override
  String get planNextWeek => 'الأسبوع القادم';

  @override
  String get planNoPlanShort => 'لا توجد خطة';

  @override
  String get planChipDraft => 'مسودة';

  @override
  String get planChipSubmitted => 'بانتظار المدير';

  @override
  String get planChipApproved => 'معتمدة';

  @override
  String get planChipRejected => 'أُعيدت';

  @override
  String get planCopyWeek => 'انسخ هذا الأسبوع';

  @override
  String get planCopyWeekSub =>
      'نفس الأطباء والمواعيد مثل هذا الأسبوع. غيّر ما تحتاجه.';

  @override
  String get planShortest => 'أقصر طريق';

  @override
  String get planManagerEdited => 'عدّل مديرك هذه الخطة';

  @override
  String planChangeAdded(String time) {
    return 'أُضيفت الساعة $time';
  }

  @override
  String planChangeRemoved(String time) {
    return 'أُزيلت (كانت $time)';
  }

  @override
  String planChangeMoved(String from, String to) {
    return 'نُقلت من $from إلى $to';
  }

  @override
  String get planGotIt => 'تم';

  @override
  String get planDemoEdit => 'تجربة: المدير يعدّل الخطة';

  @override
  String get todayNoVisits => 'لا توجد زيارات مجدولة اليوم';

  @override
  String get todayNoVisitsHelp =>
      'تأتي الزيارات من خطتك الأسبوعية المعتمدة. يمكنك إضافة زيارة غير مخططة.';

  @override
  String todayProgress(int done, int total) {
    return 'تمت $done من $total زيارات';
  }

  @override
  String get todayNext => 'الزيارة التالية';

  @override
  String get todayStops => 'محطات اليوم';

  @override
  String greetMorning(String name) {
    return 'صباح الخير يا $name';
  }

  @override
  String greetAfternoon(String name) {
    return 'مساء الخير يا $name';
  }

  @override
  String greetEvening(String name) {
    return 'مساء الخير يا $name';
  }

  @override
  String todayStopsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count محطة',
      many: '$count محطة',
      few: '$count محطات',
      two: 'محطتان',
      one: 'محطة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get visitStart => 'ابدأ الزيارة';

  @override
  String get visitContinue => 'متابعة الزيارة';

  @override
  String get visitAddUnplanned => 'إضافة زيارة غير مخططة';

  @override
  String get visitPickAccount => 'من تزور؟';

  @override
  String get visitStatusDone => 'تمت';

  @override
  String get visitStatusInProgress => 'جارية';

  @override
  String get visitUnplanned => 'غير مخططة';

  @override
  String get checkInTitle => 'تسجيل الوصول';

  @override
  String get checkInHelp =>
      'سجّل وصولك عند الوصول. يُقرأ موقعك مرة واحدة الآن.';

  @override
  String get checkInNoPin =>
      'لا يوجد موقع على الخريطة لهذا الطبيب بعد، لذلك يُسجَّل الوصول بدون مسافة.';

  @override
  String get checkInButton => 'سجّل الوصول هنا';

  @override
  String get checkInLocating => 'جارٍ تحديد موقعك…';

  @override
  String get checkInDenied =>
      'الموقع مطلوب لتسجيل الوصول. اسمح به عندما يطلبه الهاتف.';

  @override
  String get checkInDeniedForever =>
      'الموقع محظور لهذا التطبيق. اسمح به من الإعدادات ثم حاول مرة أخرى.';

  @override
  String get checkInOff =>
      'الموقع مغلق على هذا الهاتف. شغّله ثم حاول مرة أخرى.';

  @override
  String get checkInUnavailable =>
      'تعذر تحديد موقعك. اقترب من نافذة أو اخرج وحاول مرة أخرى.';

  @override
  String get checkInOpenSettings => 'فتح الإعدادات';

  @override
  String get checkInTryAgain => 'حاول مرة أخرى';

  @override
  String checkInFar(int distance, int radius) {
    return 'أنت على بعد $distance م من العيادة (النطاق $radius م).';
  }

  @override
  String get checkInFarHelp =>
      'يمكنك تسجيل الوصول مع ذكر السبب، وسيظهر لمشرفك.';

  @override
  String get checkInFarReason => 'السبب';

  @override
  String get checkInAnyway => 'سجّل الوصول على أي حال';

  @override
  String checkInDone(String time, int distance) {
    return 'تم تسجيل الوصول $time · على بعد $distance م من العيادة';
  }

  @override
  String checkInDoneNoPin(String time) {
    return 'تم تسجيل الوصول $time';
  }

  @override
  String get checkInFlagged => 'خارج النطاق. سيرى مشرفك السبب.';

  @override
  String get checkInMocked => 'تم اكتشاف موقع وهمي. سيظهر لمشرفك.';

  @override
  String get visitProducts => 'المنتجات المعروضة';

  @override
  String get visitFeedback => 'رأي الطبيب';

  @override
  String get feedbackPositive => 'إيجابي';

  @override
  String get feedbackNeutral => 'محايد';

  @override
  String get feedbackConcerned => 'متحفظ';

  @override
  String get visitNotes => 'ملاحظات';

  @override
  String get visitVoiceNotes => 'ملاحظات صوتية';

  @override
  String get visitRecord => 'اضغط للتسجيل';

  @override
  String get visitStopRecording => 'إيقاف التسجيل';

  @override
  String get visitRecording => 'جارٍ التسجيل';

  @override
  String get visitVoiceLimit => 'حتى دقيقتين لكل ملاحظة.';

  @override
  String visitVoiceNote(int n) {
    return 'ملاحظة $n';
  }

  @override
  String get visitDeleteNote => 'حذف';

  @override
  String get visitMicDenied =>
      'الميكروفون مطلوب للملاحظات الصوتية. اسمح به من الإعدادات.';

  @override
  String get visitFinish => 'إنهاء الزيارة';

  @override
  String get visitRatingHelp => 'قيّم كل منتج قدّمته من 1 إلى 5 نجوم.';

  @override
  String visitStars(int count) {
    return '$count من 5 نجوم';
  }

  @override
  String get visitJoint => 'حضر مديري هذه الزيارة';

  @override
  String get visitRequests => 'طلبات الطبيب';

  @override
  String get visitAddRequest => 'إضافة طلب';

  @override
  String get visitReminders => 'تذكيرات';

  @override
  String get visitAddReminder => 'إضافة تذكير';

  @override
  String get visitSaveItem => 'حفظ';

  @override
  String get requestSamples => 'عينات';

  @override
  String get requestLiterature => 'مطبوعات علمية';

  @override
  String get requestMedicalInfo => 'معلومة طبية';

  @override
  String get requestMeeting => 'اجتماع أو فعالية';

  @override
  String get requestOther => 'أخرى';

  @override
  String get requestNote => 'تفاصيل (اختياري)';

  @override
  String get reminderNote => 'ما الذي تتابعه';

  @override
  String get reminderTomorrow => 'غدًا';

  @override
  String get reminderNextWeek => 'بعد أسبوع';

  @override
  String get reminderTwoWeeks => 'بعد أسبوعين';

  @override
  String reminderDue(String date) {
    return 'موعده $date';
  }

  @override
  String get finishNoProduct => 'اختر منتجًا واحدًا على الأقل قدّمته.';

  @override
  String get finishUnrated => 'قيّم كل منتج قدّمته من 1 إلى 5 نجوم.';

  @override
  String get followUps => 'المتابعات';

  @override
  String followUpsDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تذكيرًا مستحقًا',
      few: '$count تذكيرات مستحقة',
      two: 'تذكيران مستحقان',
      one: 'تذكير واحد مستحق',
      zero: 'لا شيء مستحق اليوم',
    );
    return '$_temp0';
  }

  @override
  String get followUpsNoReminders => 'لا توجد تذكيرات مفتوحة.';

  @override
  String get followUpsNoRequests => 'لا توجد طلبات من الأطباء بعد.';

  @override
  String get requestSending => 'بانتظار الإرسال';

  @override
  String get requestOpen => 'مفتوح';

  @override
  String get requestDone => 'تم';

  @override
  String get reminderMarkDone => 'تم';

  @override
  String get checkInNoPinPharmacy =>
      'لا يوجد موقع على الخريطة لهذه الصيدلية بعد، لذا يُسجَّل الوصول بدون مسافة.';

  @override
  String checkInFarPharmacy(int distance, int radius) {
    return 'أنت على بعد $distance م من الصيدلية (النطاق $radius م).';
  }

  @override
  String checkInDonePharmacy(String time, int distance) {
    return 'تم تسجيل الوصول $time · على بعد $distance م من الصيدلية';
  }

  @override
  String egp(String amount) {
    return '$amount ج.م';
  }

  @override
  String get payCash => 'نقدًا عند الاستلام';

  @override
  String get payCredit => 'آجل';

  @override
  String get salesDeliveriesToday => 'توصيلات اليوم';

  @override
  String deliveriesDone(int done, int total) {
    return 'تم تسليم $done من $total';
  }

  @override
  String get deliveriesNone => 'لا توصيلات اليوم.';

  @override
  String get salesSuggested => 'زيارات مقترحة';

  @override
  String get salesNoSuggestions => 'لا اقتراحات اليوم.';

  @override
  String suggestStaleStock(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'آخر تحديث للمخزون منذ $days يومًا',
      few: 'آخر تحديث للمخزون منذ $days أيام',
      two: 'آخر تحديث للمخزون منذ يومين',
      one: 'آخر تحديث للمخزون أمس',
    );
    return '$_temp0';
  }

  @override
  String suggestNoVisit(int days) {
    return 'لا زيارة منذ $days يومًا';
  }

  @override
  String get deliveryPreparing => 'قيد التجهيز';

  @override
  String get deliveryOnTheWay => 'في الطريق';

  @override
  String get deliveryDelivered => 'تم التسليم';

  @override
  String get deliveryNotSent => 'لم يُرسل بعد؛ تتم المزامنة عند توفر الشبكة.';

  @override
  String deliveryProducts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count منتجًا',
      few: '$count منتجات',
      two: 'منتجان',
      one: 'منتج واحد',
    );
    return '$_temp0';
  }

  @override
  String get deliveryStart => 'بدء التوصيل';

  @override
  String get deliveryStarted => 'في الطريق. تُبلَّغ الصيدلية عند المزامنة.';

  @override
  String get deliveryCheckInDeliver => 'تسجيل الوصول والتسليم';

  @override
  String deliveryDeliveredAt(String time) {
    return 'تم التسليم $time';
  }

  @override
  String deliveryTitle(String id) {
    return 'الطلب #$id';
  }

  @override
  String get deliveryItems => 'الأصناف';

  @override
  String get deliveryProof => 'إثبات التسليم';

  @override
  String get deliveryPhotoHelp => 'صورة الطلب المسلّم (مطلوبة).';

  @override
  String get deliveryTakePhoto => 'التقاط صورة';

  @override
  String get deliveryRetake => 'إعادة التصوير';

  @override
  String get deliveryPhotoMissing => 'أضف صورة التسليم أولًا.';

  @override
  String get deliveryCameraDenied =>
      'الكاميرا محظورة لهذا التطبيق. اسمح بها من الإعدادات ثم حاول مرة أخرى.';

  @override
  String get deliveryConfirm => 'تأكيد التسليم';

  @override
  String get deliveryDone => 'تم التسليم. تتم المزامنة عند توفر الشبكة.';

  @override
  String get pharmaciesSearch => 'ابحث عن صيدلية';

  @override
  String get pharmaciesEmpty => 'لا صيدليات بعد. ستصل مع المزامنة القادمة.';

  @override
  String get pharmaciesNoMatch => 'لا توجد صيدلية مطابقة لبحثك.';

  @override
  String pharmacyStockUpdated(String date) {
    return 'تحديث المخزون $date';
  }

  @override
  String get pharmacyContact => 'المسؤول';

  @override
  String get pharmacyPhone => 'الهاتف';

  @override
  String get pharmacyBestTime => 'أفضل وقت للتواصل';

  @override
  String get pharmacyStock => 'المخزون';

  @override
  String get pharmacyNoStock => 'لم يُسجَّل مخزون بعد.';

  @override
  String pharmacyVisited(String time) {
    return 'تمت الزيارة اليوم $time';
  }

  @override
  String get pharmacyVisitTitle => 'زيارة صيدلية';

  @override
  String get visitCheckDisplayed => 'المنتجات معروضة جيدًا';

  @override
  String get visitCheckStock => 'تم فحص المخزون وتحديثه';

  @override
  String get visitCheckOffer => 'تم شرح العرض للصيدلي';

  @override
  String get pharmacyVisitNote => 'ملاحظة';

  @override
  String get pharmacyVisitSave => 'حفظ الزيارة';

  @override
  String get pharmacyVisitSaved =>
      'تم حفظ زيارة الصيدلية. تتم المزامنة عند توفر الشبكة.';

  @override
  String get orderOnBehalf => 'طلب نيابة عن الصيدلية';

  @override
  String get orderNoProducts => 'لا توجد منتجات متاحة للطلب بعد.';

  @override
  String orderDiscount(String pct) {
    return 'خصم $pct%';
  }

  @override
  String get orderLess => 'أقل';

  @override
  String get orderMore => 'أكثر';

  @override
  String get orderSetQty => 'موافق';

  @override
  String get orderToTeleSales => 'يذهب للمبيعات الهاتفية مثل أي طلب صيدلية.';

  @override
  String get orderEstimate => 'الإجمالي التقديري قبل الخصم النقدي';

  @override
  String get orderEstimateNote => 'تحدد الشركة السعر النهائي.';

  @override
  String get orderSend => 'إرسال الطلب';

  @override
  String get orderSent =>
      'أُرسل الطلب للمبيعات الهاتفية. تتم المزامنة عند توفر الشبكة.';

  @override
  String orderNumber(String number) {
    return 'طلب #$number';
  }

  @override
  String get orderNotSent => 'في انتظار الإرسال';

  @override
  String orderPacks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عبوة',
      few: '$count عبوات',
      two: 'عبوتان',
      one: 'عبوة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get orderStatusPreorder => 'طلب مسبق';

  @override
  String get orderStatusRequested => 'تم الطلب';

  @override
  String get orderStatusAwaiting => 'بانتظار قرار الخصم';

  @override
  String get orderStatusAccepted => 'مقبول';

  @override
  String get orderStatusPreparing => 'قيد التجهيز';

  @override
  String get orderStatusOnTheWay => 'في الطريق';

  @override
  String get orderStatusDelivered => 'تم التسليم';

  @override
  String get orderStatusCancelled => 'ملغي';

  @override
  String get orderStatusRejected => 'مرفوض';

  @override
  String get pharmacyOrders => 'طلبات نيابة عن الصيدلية';

  @override
  String get pharmacyReturns => 'المرتجعات';

  @override
  String get pharmacyNoOrders => 'لا توجد طلبات بعد.';

  @override
  String get pharmacyNoReturns => 'لا توجد مرتجعات بعد.';

  @override
  String get returnNew => 'مرتجع جديد';

  @override
  String get returnTitle => 'مرتجع منتهي الصلاحية';

  @override
  String get returnPickPharmacy => 'لأي صيدلية هذا المرتجع؟';

  @override
  String get returnProduct => 'المنتج';

  @override
  String get returnQty => 'الكمية (عبوات)';

  @override
  String get returnExpiry => 'شهر انتهاء الصلاحية';

  @override
  String get returnBatch => 'رقم التشغيلة';

  @override
  String get returnPhoto => 'صورة العبوات (اختياري)';

  @override
  String get returnPhotoAdded => 'تمت إضافة الصورة';

  @override
  String get returnSend => 'إرسال للاعتماد';

  @override
  String get returnSent =>
      'أُرسل المرتجع للاعتماد. تتم المزامنة عند توفر الشبكة.';

  @override
  String get returnNeedProduct => 'اختر المنتج';

  @override
  String get returnNeedQty => 'أدخل من 1 إلى 9999 عبوة';

  @override
  String get returnNeedExpiry => 'اختر شهر انتهاء الصلاحية';

  @override
  String get returnNeedBatch => 'أدخل رقم التشغيلة';

  @override
  String returnLine(String product, int qty) {
    return '$product × $qty';
  }

  @override
  String returnDetails(String month, String batch) {
    return 'الصلاحية $month · التشغيلة $batch';
  }

  @override
  String get returnStatusPending => 'بانتظار الاعتماد';

  @override
  String get returnStatusApproved => 'معتمد';

  @override
  String get returnStatusRejected => 'مرفوض';

  @override
  String get returnReplacement => 'البديل في التوصيل القادم';

  @override
  String get returnsEmpty =>
      'لا توجد مرتجعات بعد. أنشئ مرتجعًا من هنا أو من صفحة الصيدلية.';

  @override
  String get visitShelfTitle => 'المنتجات على الرف';

  @override
  String get visitShelfHelp =>
      'عُدّ العبوات على الرف. اترك – للمنتج الذي لم تعدّه.';

  @override
  String get visitNotCounted => 'لم يُحسب';

  @override
  String get visitNotOnShelf => 'غير موجود على الرف';

  @override
  String get visitOnShelf => 'متوفر على الرف';

  @override
  String visitLastCount(int qty, String date) {
    return 'آخر عدّ $qty · $date';
  }

  @override
  String get visitShelfPhoto => 'صورة الرف (اختياري)';

  @override
  String get visitNoProducts => 'لا توجد منتجات للعدّ بعد.';

  @override
  String doctorsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count طبيبًا',
      few: '$count أطباء',
      two: 'طبيبان',
      one: 'طبيب واحد',
    );
    return '$_temp0';
  }

  @override
  String get doctorsSearch => 'ابحث بالاسم أو العيادة';

  @override
  String get doctorsAll => 'الكل';

  @override
  String doctorsClass(String cls) {
    return 'الفئة $cls';
  }

  @override
  String get doctorsAllSpecialties => 'كل التخصصات';

  @override
  String get doctorsEmpty => 'لا يوجد أطباء بعد. يصلون مع المزامنة القادمة.';

  @override
  String get doctorsNoMatch => 'لا يوجد طبيب مطابق.';

  @override
  String doctorSpecClass(String specialty, String cls) {
    return '$specialty · الفئة $cls';
  }

  @override
  String get doctorVisitsAllowed => 'الزيارة مسموحة';

  @override
  String get doctorProfile => 'الملف';

  @override
  String get doctorFactTitle => 'اللقب';

  @override
  String get doctorFactStaff => 'عضو هيئة تدريس';

  @override
  String get doctorFactPatients => 'المرضى';

  @override
  String get doctorFactPatientClass => 'فئة المرضى';

  @override
  String get doctorFactPrescriber => 'يكتب الوصفات';

  @override
  String get doctorFactVisitClass => 'فئة الزيارة';

  @override
  String get doctorFactArea => 'المنطقة';

  @override
  String get doctorFactGovernorate => 'المحافظة';

  @override
  String get doctorFactPhone => 'الهاتف';

  @override
  String get doctorNotAdded => 'غير مضاف';

  @override
  String get doctorYes => 'نعم';

  @override
  String get doctorNo => 'لا';

  @override
  String get doctorTitleProf => 'أستاذ';

  @override
  String get doctorTitleAprof => 'أستاذ مساعد';

  @override
  String get doctorTitleLect => 'مدرس';

  @override
  String get doctorTitleCons => 'استشاري';

  @override
  String get doctorTitleSpec => 'أخصائي';

  @override
  String get doctorTitleRes => 'مقيم';

  @override
  String get doctorTitleGp => 'ممارس عام';

  @override
  String get doctorPatientsA => 'أقل من 10 يوميًا';

  @override
  String get doctorPatientsB => '10–20 يوميًا';

  @override
  String get doctorPatientsC => '20–40 يوميًا';

  @override
  String get doctorPatientsD => 'أكثر من 40 يوميًا';

  @override
  String get doctorLinkedPharmacies => 'الصيدليات المرتبطة';

  @override
  String get doctorNoPharmacies => 'لا توجد صيدليات مرتبطة بعد.';

  @override
  String get doctorLastVisits => 'آخر الزيارات';

  @override
  String get doctorNoVisits => 'لا توجد زيارات بعد.';

  @override
  String doctorVisitSamples(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عينة',
      few: '$count عينات',
      two: 'عينتان',
      one: 'عينة واحدة',
      zero: 'بدون عينات',
    );
    return '$_temp0';
  }

  @override
  String get doctorVisitWaiting => 'بانتظار الإرسال';

  @override
  String doctorOpenRequest(String note) {
    return 'طلب مفتوح: $note';
  }

  @override
  String get doctorSuggestChange => 'اقتراح تعديل';

  @override
  String get doctorChangeHelp => 'يعتمده مديرك قبل التغيير.';

  @override
  String get doctorSendToManager => 'إرسال إلى مديري';

  @override
  String get doctorChangePending =>
      'اقترحت تعديلات على هذا الملف. بانتظار مديرك.';

  @override
  String get doctorChangeNothing => 'عدّل شيئًا أولًا.';

  @override
  String get doctorSuggestNew => 'اقتراح طبيب';

  @override
  String get doctorSuggestTitle => 'اقتراح طبيب جديد';

  @override
  String get doctorSuggestName => 'الاسم';

  @override
  String get doctorSuggestSpecialty => 'التخصص';

  @override
  String get doctorSuggestPlace => 'العيادة أو المنطقة';

  @override
  String doctorSuggestSent(String name) {
    return 'تم اقتراح $name. بانتظار مديرك.';
  }

  @override
  String get doctorPhoneOptional => 'الهاتف (اختياري)';

  @override
  String pastVisitCheckedIn(String time) {
    return 'الوصول $time';
  }

  @override
  String pastVisitMetres(int n) {
    return '$n م';
  }

  @override
  String pastVisitMinutes(int n) {
    return '$n دقيقة في العيادة';
  }

  @override
  String get pastVisitNoProducts => 'لم تُسجل منتجات.';

  @override
  String get pastVisitTimePerSlide => 'الوقت لكل شريحة';

  @override
  String get pastVisitSamplesGiven => 'العينات المسلّمة';

  @override
  String pastVisitSampleLine(int qty, String name) {
    return '$qty × $name';
  }

  @override
  String get pastVisitSigned => 'موقّعة من الطبيب';

  @override
  String get pastVisitNoSamples => 'لم تُسلّم عينات.';

  @override
  String get pastVisitFeedback => 'الرأي';

  @override
  String pastVisitRequest(String request) {
    return 'طلب: $request';
  }

  @override
  String get pastVisitVoiceNote => 'ملاحظة صوتية';

  @override
  String get requestButton => 'طلب';

  @override
  String get requestTitle => 'طلب الطبيب';

  @override
  String get requestNormal => 'عادي';

  @override
  String get requestNormalHint => 'تذكير';

  @override
  String get requestManager => 'المدير';

  @override
  String get requestManagerHint => 'زيارة مشتركة';

  @override
  String get requestMarketing => 'تسويقي';

  @override
  String get requestMarketingHint => 'يحتاج اعتماد';

  @override
  String get requestWhat => 'ماذا طلب الطبيب؟';

  @override
  String get requestWhatHint => 'نشرات للمرضى بالعربية';

  @override
  String get requestDay => 'اليوم';

  @override
  String get requestTime => 'الوقت';

  @override
  String get requestMarketingType => 'النوع';

  @override
  String get requestProducts => 'المنتجات المدعومة';

  @override
  String get requestPickProduct => 'اختر منتجًا واحدًا على الأقل.';

  @override
  String get requestEstimate => 'التكلفة التقديرية (ج.م)';

  @override
  String get requestPurpose => 'ما الغرض؟';

  @override
  String get requestPurposeHint => 'يوم توعية في العيادة لحوالي 60 مريضًا';

  @override
  String get requestActualLater => 'بعد النشاط تسجل المبلغ الفعلي مع الإيصال.';

  @override
  String get requestSave => 'حفظ الطلب';

  @override
  String get requestSendManager => 'إرسال للمدير';

  @override
  String get requestSavedNormal => 'تم الحفظ ويظهر في الزيارة القادمة.';

  @override
  String get requestSentJoint => 'أُرسل إلى مديرك لجدولة زيارة مشتركة.';

  @override
  String get requestSentMarketing => 'أُرسل إلى مديرك للاعتماد.';

  @override
  String get marketingConf => 'رعاية مؤتمر';

  @override
  String get marketingLecture => 'محاضرة أو تعليم طبي';

  @override
  String get marketingGift => 'هدية أو جهاز طبي';

  @override
  String get marketingClinic => 'دعم العيادة';

  @override
  String get marketingOther => 'أخرى';

  @override
  String doctorJointPending(String when) {
    return 'طلبت زيارة مشتركة $when. بانتظار مديرك.';
  }

  @override
  String doctorMarketingPending(String type) {
    return 'طلب تسويقي: $type. بانتظار مديرك.';
  }

  @override
  String get visitPresentations => 'العروض التقديمية';

  @override
  String get visitNoDecks =>
      'لا توجد عروض على هذا الهاتف بعد. تصل مع المزامنة القادمة.';

  @override
  String visitDeckInfo(int count) {
    return '$count شرائح · على هذا الهاتف';
  }

  @override
  String get visitPresent => 'عرض';

  @override
  String visitPresented(String time) {
    return 'تم العرض · $time';
  }

  @override
  String deckProgress(String name, int index, int count) {
    return '$name · $index/$count';
  }

  @override
  String get deckClose => 'إغلاق';

  @override
  String get deckBack => 'السابق';

  @override
  String get deckNext => 'التالي';

  @override
  String get deckFinish => 'إنهاء';

  @override
  String get deckSaved => 'تم حفظ وقت كل شريحة في الزيارة';

  @override
  String get visitSamples => 'العينات المسلّمة';

  @override
  String get visitSamplesAdd => 'إضافة منتج';

  @override
  String get visitSamplesNoBag => 'لا توجد عينات في حقيبتك.';

  @override
  String get visitSamplesNone => 'لم تُسلَّم عينات بعد.';

  @override
  String samplesLeftInBag(int count) {
    return 'متبقي $count في حقيبتك';
  }

  @override
  String get visitSignature => 'توقيع الطبيب';

  @override
  String visitSignedAt(String name, String time) {
    return 'وقّع $name · $time';
  }

  @override
  String get visitSignatureNeeded => 'مطلوب لكل عينة يتم تسليمها';

  @override
  String get visitSignatureCollect => 'تحصيل';

  @override
  String get finishUnsigned => 'احصل على توقيع الطبيب على العينات.';

  @override
  String get signatureTitle => 'توقيع الطبيب';

  @override
  String get signatureClear => 'مسح';

  @override
  String signatureHelp(String name, int units) {
    return 'يوقّع $name على $units وحدة عينات.';
  }

  @override
  String get signatureHint => 'وقّع هنا';

  @override
  String get signatureSave => 'حفظ التوقيع';

  @override
  String get summaryTitle => 'تم حفظ الزيارة';

  @override
  String summaryDone(String name) {
    return '$name · تمت';
  }

  @override
  String summarySavedSamples(int units) {
    return 'تم تسجيل $units وحدة عينات وخصمها من حقيبتك. محفوظة على الهاتف وستتم المزامنة عند توفر الشبكة.';
  }

  @override
  String get summarySaved =>
      'محفوظة على الهاتف وستتم المزامنة عند توفر الشبكة.';

  @override
  String summaryMinutes(int minutes) {
    return '$minutes دقيقة في العيادة';
  }

  @override
  String summaryCheckedIn(String time) {
    return 'الوصول $time';
  }

  @override
  String summaryCheckedInAt(String time, int distance) {
    return 'الوصول $time · $distance م';
  }

  @override
  String summaryUnits(int count) {
    return '$count وحدة عينات';
  }

  @override
  String summaryVoice(int count) {
    return '$count ملاحظات صوتية';
  }

  @override
  String get summaryBack => 'العودة إلى اليوم';

  @override
  String get samplesTitle => 'عيناتي';

  @override
  String get samplesSubtitle => 'حصة هذا الشهر';

  @override
  String samplesUnitsLeftOf(int total) {
    return 'وحدة متبقية من $total';
  }

  @override
  String samplesGiven(int count) {
    return 'تم توزيع $count';
  }

  @override
  String samplesInBag(int count) {
    return 'في الحقيبة $count';
  }

  @override
  String samplesLow(String products) {
    return 'على وشك النفاد: $products.';
  }

  @override
  String samplesRequestWaiting(int qty, String product) {
    return 'تم إرسال الطلب: $qty × $product. بانتظار مديرك.';
  }

  @override
  String get samplesRequestMore => 'طلب عينات إضافية';

  @override
  String get samplesInYourBag => 'في حقيبتك';

  @override
  String get samplesRecent => 'آخر التسليمات';

  @override
  String get samplesNoHandouts => 'لم تُسلَّم عينات بعد.';

  @override
  String get samplesOnPhone => 'على الهاتف';

  @override
  String get samplesSigned => 'موقّع';

  @override
  String samplesBatch(String batch) {
    return 'تشغيلة $batch';
  }

  @override
  String samplesExpiry(String date) {
    return 'صلاحية $date';
  }

  @override
  String samplesOf(int total) {
    return 'من $total';
  }

  @override
  String get samplesRequestQty => 'الوحدات';

  @override
  String get samplesRequestQtyError => 'أدخل من 1 إلى 9999 وحدة.';

  @override
  String get samplesRequestNote => 'ملاحظة (اختياري)';

  @override
  String get samplesRequestSend => 'إرسال للمدير';

  @override
  String get samplesRequestSent => 'أُرسل إلى مديرك.';

  @override
  String get visitAvailability => 'المنتجات المتوفرة';

  @override
  String get visitPharmacistFeedback => 'رأي الصيدلي';

  @override
  String pharmacyLinkedTo(String doctors) {
    return 'مرتبطة بـ $doctors';
  }

  @override
  String get historyTitle => 'سجل الزيارات';

  @override
  String get historySearch => 'ابحث عن طبيب';

  @override
  String get historyAll => 'الكل';

  @override
  String get historyWeek => 'آخر 7 أيام';

  @override
  String get historyMonth => 'آخر 30 يومًا';

  @override
  String historyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count زيارة',
      few: '$count زيارات',
      two: 'زيارتان',
      one: 'زيارة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get historyEmpty => 'لا توجد زيارات لهذا الاختيار.';

  @override
  String get historySynced => 'متزامنة';

  @override
  String get targetsTitle => 'مستهدفاتي';

  @override
  String get targetsEmpty => 'لا توجد مستهدفات لهذا الشهر بعد';

  @override
  String get targetsEmptyHelp => 'يحددها مديرك وتظهر هنا بعد المزامنة القادمة.';

  @override
  String targetsPeriod(String month) {
    return '$month · يحددها مديرك';
  }

  @override
  String get targetsPharmacyOnce =>
      'تُحسب مبيعات كل صيدلية مرتبطة مرة واحدة حتى لو ارتبطت بأكثر من طبيب لديك.';

  @override
  String targetEgp(String actual, String goal) {
    return '$actual / $goal ج.م';
  }

  @override
  String targetCount(String actual, String goal) {
    return '$actual / $goal';
  }

  @override
  String targetAchieved(int percent) {
    return '$percent% محقق';
  }

  @override
  String get targetClosesToday => 'ينتهي الشهر اليوم';

  @override
  String targetClosesIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'ينتهي الشهر بعد $days يومًا',
      few: 'ينتهي الشهر بعد $days أيام',
      two: 'ينتهي الشهر بعد يومين',
      one: 'ينتهي الشهر غدًا',
    );
    return '$_temp0';
  }

  @override
  String get expensesTitle => 'المصروفات';

  @override
  String get expensesPaidOutside => 'تُصرف خارج التطبيق';

  @override
  String get expensesEmpty => 'لا توجد مصروفات بعد';

  @override
  String get expenseNew => 'مصروف جديد';

  @override
  String get expenseFuel => 'وقود';

  @override
  String get expenseTransport => 'مواصلات';

  @override
  String get expenseParking => 'انتظار سيارات';

  @override
  String get expenseHospitality => 'ضيافة';

  @override
  String get expenseConference => 'رسوم مؤتمر';

  @override
  String get expenseOther => 'أخرى';

  @override
  String get expensePending => 'بانتظار الاعتماد';

  @override
  String get expenseApproved => 'معتمد';

  @override
  String get expenseRejected => 'مُعاد';

  @override
  String get expenseType => 'النوع';

  @override
  String get expenseNeedType => 'اختر النوع.';

  @override
  String get expenseAmount => 'المبلغ (ج.م)';

  @override
  String get expenseNeedAmount => 'أدخل مبلغًا من 0.01 إلى 100,000.';

  @override
  String expenseDate(String date) {
    return 'التاريخ: $date';
  }

  @override
  String get expenseNote => 'ملاحظة (اختياري)';

  @override
  String get expenseReceipt => 'صورة الإيصال';

  @override
  String get expenseNeedReceipt => 'أضف صورة الإيصال.';

  @override
  String get expenseSend => 'إرسال للاعتماد';

  @override
  String get expenseSent => 'تم حفظ المصروف ويُرسل إلى مديرك عند توفر الشبكة.';

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String get notificationsEmpty => 'لا توجد إشعارات';

  @override
  String get notificationsEmptyHelp =>
      'تظهر هنا الاعتمادات والمرتجعات ورسائل مديرك.';

  @override
  String get notificationsReadAll => 'تعليم الكل كمقروء';

  @override
  String notificationsUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count إشعارًا غير مقروء',
      few: '$count إشعارات غير مقروءة',
      two: 'إشعاران غير مقروءين',
      one: 'إشعار غير مقروء',
    );
    return '$_temp0';
  }

  @override
  String notificationsBell(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'الإشعارات، $count غير مقروءة',
      one: 'الإشعارات، واحد غير مقروء',
      zero: 'الإشعارات',
    );
    return '$_temp0';
  }

  @override
  String get notificationJustNow => 'الآن';

  @override
  String notificationMinutesAgo(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'منذ $minutes دقيقة',
      few: 'منذ $minutes دقائق',
      two: 'منذ دقيقتين',
      one: 'منذ دقيقة',
    );
    return '$_temp0';
  }

  @override
  String notificationHoursAgo(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'منذ $hours ساعة',
      few: 'منذ $hours ساعات',
      two: 'منذ ساعتين',
      one: 'منذ ساعة',
    );
    return '$_temp0';
  }

  @override
  String get notificationYesterday => 'أمس';

  @override
  String get notificationUnreadLabel => 'غير مقروء';

  @override
  String planWeekTitle(int week) {
    return 'خطة الأسبوع $week';
  }

  @override
  String get planWeekTabs => 'الأسبوع';

  @override
  String planDayKm(String km) {
    return '$km كم';
  }

  @override
  String planDayDone(int count) {
    return 'تمت $count';
  }

  @override
  String planWeekClosed(int done, int total) {
    return 'مغلق · تمت $done من $total زيارة';
  }

  @override
  String planWeekMissed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count زيارة فائتة بسبب',
      few: '$count زيارات فائتة بسبب',
      two: 'زيارتان فائتتان بسبب',
      one: 'زيارة فائتة بسبب',
    );
    return '$_temp0';
  }

  @override
  String get planWeekRunning =>
      'معتمدة من مديرك ومقفلة؛ أضف زيارات غير مخططة من اليوم.';

  @override
  String get planWeekNone => 'لا توجد خطة لهذا الأسبوع';

  @override
  String get planWeekNoneHelp => 'تظهر الخطط هنا عندما تصل من مديرك.';

  @override
  String get planVisitDone => 'تمت';

  @override
  String get planVisitMissed => 'فائتة';

  @override
  String get planVisitNext => 'التالية';

  @override
  String get planVisitSingle => 'فردية';

  @override
  String get planVisitDouble => 'ثنائية';

  @override
  String get planVisitTriple => 'ثلاثية';

  @override
  String planVisitWith(String names) => 'مع $names';

  @override
  String planCoreRate(int actual, int target, String percent) => 'معدلي الأساسي اليوم: $actual من $target زيارة ($percent)';

  @override
  String get planToday => 'اليوم';

  @override
  String get planEditDay => 'تعديل اليوم';

  @override
  String planDaySheetTitle(String day, int week) {
    return '$day · الأسبوع $week';
  }

  @override
  String get planNoVisitsThisDay => 'لا زيارات في هذا اليوم.';
}
