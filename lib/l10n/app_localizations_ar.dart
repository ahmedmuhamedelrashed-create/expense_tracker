// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'متتبع المصروفات';

  @override
  String get tabExpenses => 'المصروفات';

  @override
  String get tabStats => 'الإحصائيات';

  @override
  String get tabBudget => 'الميزانية';

  @override
  String get tabSettings => 'الإعدادات';

  @override
  String get addExpense => 'إضافة مصروف';

  @override
  String get editExpense => 'تعديل المصروف';

  @override
  String get fieldTitle => 'العنوان';

  @override
  String get fieldAmount => 'المبلغ';

  @override
  String get fieldCategory => 'الفئة';

  @override
  String get fieldDate => 'التاريخ';

  @override
  String get fieldNote => 'ملاحظة (اختياري)';

  @override
  String get save => 'حفظ';

  @override
  String get delete => 'حذف';

  @override
  String get cancel => 'إلغاء';

  @override
  String get undo => 'تراجع';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get expenseDeleted => 'تم حذف المصروف';

  @override
  String get deleteConfirmTitle => 'حذف هذا المصروف؟';

  @override
  String get noExpenses => 'لا توجد مصروفات هذا الشهر';

  @override
  String get noExpensesHint => 'اضغط + لإضافة أول مصروف.';

  @override
  String get filterAll => 'الكل';

  @override
  String get monthTotal => 'الإجمالي';

  @override
  String get errorGeneric => 'حدث خطأ ما';

  @override
  String get expenseNotFound => 'المصروف غير موجود';

  @override
  String get validationRequired => 'مطلوب';

  @override
  String get validationAmount => 'أدخل مبلغًا صحيحًا، مثل 12.50';

  @override
  String get categoryFood => 'طعام';

  @override
  String get categoryTransport => 'مواصلات';

  @override
  String get categoryHousing => 'سكن';

  @override
  String get categoryBills => 'فواتير';

  @override
  String get categoryHealth => 'صحة';

  @override
  String get categoryShopping => 'تسوق';

  @override
  String get categoryEntertainment => 'ترفيه';

  @override
  String get categoryEducation => 'تعليم';

  @override
  String get categoryOther => 'أخرى';

  @override
  String get statsByCategory => 'حسب الفئة';

  @override
  String get statsDaily => 'الإنفاق اليومي';

  @override
  String get statsHistory => 'آخر 6 أشهر';

  @override
  String get statsNoData => 'لا توجد بيانات لهذا الشهر';

  @override
  String statsVsPrevious(String percent) {
    return '$percent مقارنة بالشهر الماضي';
  }

  @override
  String get budgetTitle => 'الميزانية الشهرية';

  @override
  String get budgetNotSet => 'لم تحدد ميزانية';

  @override
  String get budgetNotSetHint =>
      'حدد حدًا شهريًا لتصلك تنبيهات عند اقترابك منه.';

  @override
  String get budgetSet => 'تحديد الميزانية';

  @override
  String get budgetEdit => 'تغيير الميزانية';

  @override
  String get budgetClear => 'إزالة الميزانية';

  @override
  String get budgetSpent => 'المصروف';

  @override
  String get budgetRemaining => 'المتبقي';

  @override
  String get budgetOver => 'تجاوز الميزانية بمقدار';

  @override
  String budgetUsed(String percent) {
    return 'تم استخدام $percent من الميزانية';
  }

  @override
  String budgetWarningAlert(String percent, String remaining) {
    return 'استخدمت $percent من ميزانيتك الشهرية. المتبقي $remaining.';
  }

  @override
  String budgetExceededAlert(String amount) {
    return 'لقد تجاوزت ميزانيتك الشهرية بمقدار $amount.';
  }

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get settingsTheme => 'المظهر';

  @override
  String get themeSystem => 'النظام';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get currencySymbol => 'ج.م';
}
