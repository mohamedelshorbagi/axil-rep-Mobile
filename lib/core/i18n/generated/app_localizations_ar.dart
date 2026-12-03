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
  String get mockBanner => 'بيانات تجريبية';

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
}
