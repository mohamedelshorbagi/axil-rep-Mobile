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
}
