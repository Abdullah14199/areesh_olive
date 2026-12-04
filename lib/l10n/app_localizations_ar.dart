// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'زيتون العريش';

  @override
  String get tagline => 'ذهب سائل من بساتين العريش';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navShop => 'المتجر';

  @override
  String get navRecipes => 'وصفات';

  @override
  String get navBenefits => 'الفوائد';

  @override
  String get navAbout => 'قصتنا';

  @override
  String get navCart => 'السلة';

  @override
  String get navAccount => 'حسابي';

  @override
  String get heroTitle => 'زيت زيتون معصور على البارد من قلب سيناء';

  @override
  String get heroSubtitle => 'يُقطف يدويًا في العريش، ويُعصر خلال ساعات، ويصل إلى باب بيتك.';

  @override
  String get shopNow => 'تسوق الآن';

  @override
  String get discoverBenefits => 'لماذا زيت الزيتون؟';

  @override
  String get featuredProducts => 'زيوتنا';

  @override
  String get viewAll => 'عرض الكل';

  @override
  String get latestRecipes => 'اطبخ مع العريش';

  @override
  String get storyTeaser => 'ثلاثة أجيال من مزارعي الزيتون';

  @override
  String get readOurStory => 'اقرأ قصتنا';

  @override
  String get codBadge => 'الدفع عند الاستلام';

  @override
  String get codBadgeSubtitle => 'ادفع عندما يصلك الزيت';

  @override
  String get badgeColdPressed => 'معصور على البارد';

  @override
  String get badgeColdPressedSubtitle => 'أقل من ٢٧ درجة، عصرة أولى';

  @override
  String get badgeFresh => 'حصاد طازج';

  @override
  String get badgeFreshSubtitle => 'زيتون هذا الموسم';

  @override
  String get badgeDelivery => 'توصيل سريع';

  @override
  String get badgeDeliverySubtitle => 'لكل محافظات مصر';

  @override
  String get searchHint => 'ابحث عن زيت…';

  @override
  String get all => 'الكل';

  @override
  String get addToCart => 'أضف إلى السلة';

  @override
  String get addedToCart => 'تمت الإضافة إلى سلتك';

  @override
  String get outOfStock => 'نفدت الكمية';

  @override
  String get inStock => 'متوفر';

  @override
  String get quantity => 'الكمية';

  @override
  String get description => 'الوصف';

  @override
  String get highlights => 'المميزات';

  @override
  String get tastingNotes => 'النكهة';

  @override
  String price(String amount) {
    return '$amount ج.م';
  }

  @override
  String volume(int ml) {
    return '$ml مل';
  }

  @override
  String get noProducts => 'لا توجد زيوت مطابقة لبحثك';

  @override
  String get cartTitle => 'سلة التسوق';

  @override
  String get cartEmpty => 'سلتك فارغة';

  @override
  String get cartEmptySubtitle => 'املأها بزجاجة من الذهب السائل.';

  @override
  String get subtotal => 'المجموع الفرعي';

  @override
  String get deliveryFee => 'التوصيل';

  @override
  String get free => 'مجاني';

  @override
  String get total => 'الإجمالي';

  @override
  String get checkout => 'إتمام الطلب';

  @override
  String get remove => 'حذف';

  @override
  String freeDeliveryHint(String amount) {
    return 'أضف $amount ج.م للحصول على توصيل مجاني';
  }

  @override
  String get freeDeliveryUnlocked => 'حصلت على توصيل مجاني!';

  @override
  String itemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count منتج',
      many: '$count منتجًا',
      few: '$count منتجات',
      two: 'منتجان',
      one: 'منتج واحد',
      zero: 'لا منتجات',
    );
    return '$_temp0';
  }

  @override
  String get checkoutTitle => 'إتمام الطلب';

  @override
  String get deliveryDetails => 'بيانات التوصيل';

  @override
  String get fullName => 'الاسم بالكامل';

  @override
  String get phone => 'رقم الموبايل';

  @override
  String get city => 'المدينة / المحافظة';

  @override
  String get address => 'العنوان: الشارع، العمارة، الدور';

  @override
  String get notes => 'ملاحظات للمندوب (اختياري)';

  @override
  String get paymentMethod => 'طريقة الدفع';

  @override
  String get cashOnDelivery => 'الدفع عند الاستلام';

  @override
  String get codDescription => 'ادفع نقدًا عند استلام طلبك. الدفع الإلكتروني قريبًا.';

  @override
  String get orderSummary => 'ملخص الطلب';

  @override
  String get placeOrder => 'تأكيد الطلب';

  @override
  String get orderPlaced => 'تم استلام طلبك!';

  @override
  String orderPlacedSubtitle(String id) {
    return 'الطلب رقم #$id قيد التجهيز. سنتصل بك للتأكيد.';
  }

  @override
  String get continueShopping => 'متابعة التسوق';

  @override
  String get viewOrders => 'عرض طلباتي';

  @override
  String get fieldRequired => 'هذا الحقل مطلوب';

  @override
  String get invalidPhone => 'أدخل رقم موبايل مصري صحيح';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get signUp => 'إنشاء حساب';

  @override
  String get welcomeBack => 'أهلًا بعودتك';

  @override
  String get joinUs => 'انضم لعائلة العريش';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get confirmPassword => 'تأكيد كلمة المرور';

  @override
  String get forgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get resetEmailSent => 'أرسلنا رابط إعادة تعيين كلمة المرور إلى بريدك.';

  @override
  String get noAccount => 'جديد هنا؟ أنشئ حسابًا';

  @override
  String get haveAccount => 'لديك حساب؟ سجّل الدخول';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get signInToCheckout => 'سجّل الدخول لتأكيد طلبك ومتابعته.';

  @override
  String get invalidEmail => 'أدخل بريدًا إلكترونيًا صحيحًا';

  @override
  String get passwordTooShort => '٦ أحرف على الأقل';

  @override
  String get passwordsDontMatch => 'كلمتا المرور غير متطابقتين';

  @override
  String hello(String name) {
    return 'مرحبًا، $name';
  }

  @override
  String get guest => 'زائر';

  @override
  String get myOrders => 'طلباتي';

  @override
  String get noOrders => 'لم تطلب شيئًا بعد';

  @override
  String orderNumber(String id) {
    return 'طلب #$id';
  }

  @override
  String get statusPending => 'في انتظار التأكيد';

  @override
  String get statusConfirmed => 'تم التأكيد';

  @override
  String get statusShipped => 'خرج للتوصيل';

  @override
  String get statusDelivered => 'تم التسليم';

  @override
  String get statusCancelled => 'ملغي';

  @override
  String get settings => 'الإعدادات';

  @override
  String get language => 'اللغة';

  @override
  String get theme => 'المظهر';

  @override
  String get themeSystem => 'حسب الجهاز';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get english => 'English';

  @override
  String get arabic => 'العربية';

  @override
  String get recipesTitle => 'وصفات';

  @override
  String get recipesSubtitle => 'أطباق بسيطة يتألق فيها زيت الزيتون الأصيل.';

  @override
  String get ingredients => 'المكونات';

  @override
  String get steps => 'طريقة التحضير';

  @override
  String minutes(int count) {
    return '$count دقيقة';
  }

  @override
  String servings(int count) {
    return '$count أفراد';
  }

  @override
  String get difficultyEasy => 'سهلة';

  @override
  String get difficultyMedium => 'متوسطة';

  @override
  String get difficultyHard => 'صعبة';

  @override
  String get madeWith => 'محضّرة بـ';

  @override
  String get areeshTip => 'نصيحة العريش';

  @override
  String get shopThisOil => 'اطلب هذا الزيت';

  @override
  String get benefitsTitle => 'قيمة زيت الزيتون';

  @override
  String get benefitsSubtitle => 'تقليد يثق فيه أهل المتوسط منذ آلاف السنين، والعلم يؤكد ذلك.';

  @override
  String get healthNote => 'هذه المعلومات للتوعية فقط ولا تغني عن استشارة الطبيب.';

  @override
  String get aboutTitle => 'من نحن';

  @override
  String get ourValues => 'القيم التي نؤمن بها';

  @override
  String get ourJourney => 'من الشجرة إلى مائدتك';

  @override
  String get errorGeneric => 'حدث خطأ ما. حاول مرة أخرى.';

  @override
  String get errorNetwork => 'لا يوجد اتصال. تحقق من الإنترنت وحاول مجددًا.';

  @override
  String get errorWrongCredentials => 'البريد الإلكتروني أو كلمة المرور غير صحيحة.';

  @override
  String get errorEmailInUse => 'هذا البريد مسجل بالفعل.';

  @override
  String get errorWeakPassword => 'اختر كلمة مرور أقوى.';

  @override
  String get errorTooManyRequests => 'محاولات كثيرة. حاول بعد قليل.';

  @override
  String get errorFirebaseNotConfigured => 'الحسابات والطلب ستتاح قريبًا. يمكنك تصفح المتجر الآن.';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get close => 'إغلاق';

  @override
  String footerRights(int year) {
    return '© $year زيتون العريش. صُنع بحب في العريش، سيناء.';
  }

  @override
  String get back => 'رجوع';

  @override
  String get discount => 'الخصم';

  @override
  String get voucherLabel => 'كود الخصم';

  @override
  String get voucherApply => 'تطبيق';

  @override
  String get voucherRemove => 'إزالة';

  @override
  String voucherApplied(String code) {
    return 'تم تطبيق $code';
  }

  @override
  String get voucherNotFound => 'هذا الكود غير موجود. تأكد من كتابته.';

  @override
  String get voucherExpired => 'انتهت صلاحية هذا الكود.';

  @override
  String get voucherExhausted => 'وصل هذا الكود للحد الأقصى من الاستخدام.';

  @override
  String get voucherUsed => 'لقد استخدمت هذا الكود من قبل.';

  @override
  String voucherMinOrder(String amount) {
    return 'أضف المزيد للسلة: هذا الكود يتطلب مجموع $amount ج.م على الأقل.';
  }

  @override
  String get ordersPaused => 'لا نستقبل طلبات جديدة حاليًا. نرجو المحاولة لاحقًا.';

  @override
  String get errorPermission => 'ليس لديك صلاحية للقيام بذلك.';

  @override
  String get ownerDashboard => 'لوحة تحكم المالك';

  @override
  String get ownerDashboardSubtitle => 'المبيعات والطلبات والمنتجات والكوبونات';

  @override
  String get contactUs => 'تواصل معنا';
}
