// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'سمارت بلانت';

  @override
  String get welcomeTitle => 'أهلاً بك في سمارت بلانت';

  @override
  String get welcomeSubtitle => 'رفيقك الذكي للعناية بالنباتات';

  @override
  String get getStarted => 'ابدأ الآن';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get signUp => 'إنشاء حساب';

  @override
  String get home => 'الرئيسية';

  @override
  String get store => 'المتجر';

  @override
  String get aiDoctor => 'طبيب النباتات الذكي';

  @override
  String get garden => 'حديقتي';

  @override
  String get profile => 'الملف الشخصي';

  @override
  String get settings => 'الإعدادات';

  @override
  String get language => 'اللغة';

  @override
  String get arabic => 'العربية';

  @override
  String get english => 'الإنجليزية';

  @override
  String get changeLanguage => 'تغيير اللغة';

  @override
  String get save => 'حفظ';

  @override
  String get cancel => 'إلغاء';

  @override
  String get search => 'بحث';

  @override
  String get cart => 'سلة التسوق';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get moisture => 'رطوبة التربة';

  @override
  String get light => 'الإضاءة';

  @override
  String get optimal => 'مثالي';

  @override
  String get refillSoon => 'تحتاج إلى ري قريباً';

  @override
  String get luxUnit => 'لوكس';

  @override
  String get alreadyHaveAccount => 'لديك حساب بالفعل؟';

  @override
  String get slide1Lead => 'استمتع بحياتك مع ';

  @override
  String get slide1Accent => 'النباتات';

  @override
  String get slide1Moisture => '68% مثالي';

  @override
  String get slide1Light => '1,850 لوكس';

  @override
  String get slide2Lead => 'لا تفوّت موعد ';

  @override
  String get slide2Accent => 'الري';

  @override
  String get slide2Moisture => '31% تحتاج إلى ري';

  @override
  String get slide2Light => '920 لوكس';

  @override
  String get slide3Lead => 'نباتات خضراء طازجة، ';

  @override
  String get slide3Accent => 'تصلك لبابك';

  @override
  String get slide3Moisture => '74% مثالي';

  @override
  String get slide3Light => '2,100 لوكس';

  @override
  String get letsGetStarted => 'لنبدأ رحلتنا!';

  @override
  String get emailAddress => 'البريد الإلكتروني';

  @override
  String get emailHint => 'name@example.com';

  @override
  String get password => 'كلمة المرور';

  @override
  String get passwordHint => 'أدخل كلمة المرور';

  @override
  String get rememberMe => 'تذكرني';

  @override
  String get forgotPassword => 'هل نسيت كلمة المرور؟';

  @override
  String get connectingGreenhouse => 'جارٍ تسجيل الدخول...';

  @override
  String get welcomeElena => 'أهلاً بك!';

  @override
  String get continueWithApple => 'المتابعة باستخدام Apple';

  @override
  String get continueWithGoogle => 'المتابعة باستخدام Google';

  @override
  String get or => 'أو';

  @override
  String get dontHaveAccount => 'ليس لديك حساب؟';

  @override
  String get forgotPasswordModule => 'استعادة كلمة المرور';

  @override
  String get appleSignInModule => 'تسجيل الدخول باستخدام Apple';

  @override
  String get googleSignInModule => 'تسجيل الدخول باستخدام Google';

  @override
  String get joinGreenSide => 'انضم إلى عالم النباتات';

  @override
  String get signUpSubtitle =>
      'أنشئ حسابك في سمارت بلانت وابدأ رحلتك مع النباتات اليوم.';

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get yourName => 'أدخل اسمك';

  @override
  String get createPasswordHint => 'أنشئ كلمة مرور (8 أحرف على الأقل)';

  @override
  String get weakPassword => 'ضعيفة';

  @override
  String get goodPassword => 'جيدة';

  @override
  String get strongPassword => 'قوية';

  @override
  String get agreeToThe => 'أوافق على ';

  @override
  String get termsOfService => 'شروط الاستخدام';

  @override
  String get and => ' و';

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get growingAccount => 'جارٍ إنشاء حسابك...';

  @override
  String get termsModule => 'شروط الاستخدام';

  @override
  String get privacyModule => 'سياسة الخصوصية';

  @override
  String get googleSignUpModule => 'التسجيل باستخدام Google';

  @override
  String get appleSignUpModule => 'التسجيل باستخدام Apple';

  @override
  String get yourPlantsHealthier => 'نباتاتك أكثر صحة.';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get shoppingCart => 'سلة التسوق';

  @override
  String get goodMorningElena => 'صباح الخير،\nإيلينا';

  @override
  String plantsHappyToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'لنجعل نباتاتك الـ $count سعيدة وتنمو بصحة اليوم.',
      two: 'لنجعل نبتتيك سعيدتين اليوم.',
      one: 'لنجعل نبتتك سعيدة وتنمو بصحة اليوم.',
      zero: 'أضف أول نبتة إلى حديقتك لنساعدك على العناية بها.',
    );
    return '$_temp0';
  }

  @override
  String get exposure => 'التعرض للضوء';

  @override
  String get roomTemp => 'حرارة الغرفة';

  @override
  String get todaysPlantCare => 'العناية بنباتات اليوم';

  @override
  String get needsWater => 'يحتاج إلى الماء';

  @override
  String get fertilize => 'تسميد';

  @override
  String get taskCompleted => 'تم إكمال المهمة';

  @override
  String get markTaskDone => 'تحديد المهمة كمكتملة';

  @override
  String get smartTelemetry => 'المراقبة الذكية';

  @override
  String get accuracyLabel => 'دقة 98%';

  @override
  String get plantFeelingSick => 'هل يبدو نباتك مريضاً أو ذابلاً؟';

  @override
  String get aiDoctorDescription =>
      'افحص أوراق النبات بالكاميرا والذكاء الاصطناعي لاكتشاف نقص العناصر أو الآفات أو مشاكل الري خلال ثوانٍ.';

  @override
  String get scanMyPlant => 'افحص نباتي';

  @override
  String get recommendedForHome => 'نباتات مقترحة لمنزلك';

  @override
  String get handpickedPlants => 'نباتات مختارة بعناية لتناسب بيئة منزلك';

  @override
  String get seeAll => 'عرض الكل';

  @override
  String get brightLight => 'إضاءة قوية';

  @override
  String get petFriendly => 'آمن للحيوانات الأليفة';

  @override
  String get patioReady => 'مناسب للشرفة';

  @override
  String get certifiedPros => 'خبراء معتمدون';

  @override
  String get professionalGardenCare => 'هل تحتاج إلى عناية احترافية بحديقتك؟';

  @override
  String get gardenServicesDescription =>
      'احجز مع مصممي الحدائق والمتخصصين في نقل النباتات وفنيي أنظمة الري.';

  @override
  String get exploreServices => 'استكشف الخدمات';

  @override
  String get seasonalTip => 'نصيحة موسمية';

  @override
  String get springAwakening => 'بداية الربيع';

  @override
  String get seasonalTipDescription =>
      'حان وقت فحص تهوية التربة وزيادة مواعيد الري تدريجياً. تمتص البراعم الجديدة رطوبة أكثر بنسبة 25% هذا الشهر!';

  @override
  String get aiDiagnosisGuide => 'دليل تشخيص النباتات بالذكاء الاصطناعي';

  @override
  String get gardenServices => 'خدمات الحدائق';

  @override
  String moduleComingSoon(String module) {
    return 'ستتوفر ميزة $module قريباً.';
  }

  @override
  String plantAddedToCart(String plantName) {
    return 'تمت إضافة $plantName إلى سلة التسوق.';
  }

  @override
  String get storeCuratedMarketplace => 'من مشاتل البلد';

  @override
  String get storeFindYourPlant => 'المتجر';

  @override
  String get storeScanPlant => 'امسح نبتة';

  @override
  String get storeScan => 'مسح';

  @override
  String get storePhotoTo3d => 'من صورة إلى مجسّم';

  @override
  String get storeSearchHint => 'ابحث عن نباتات وأصص وأدوات عناية';

  @override
  String get storeAdvancedFilters => 'الفلاتر المتقدمة';

  @override
  String get storeRefinedFiltering => 'التصفية الدقيقة';

  @override
  String get storeCuratedCollections => 'المجموعات المختارة';

  @override
  String get storeGridListView => 'عرض شبكة / قائمة';

  @override
  String get storeCartCheckout => 'السلة والدفع';

  @override
  String get storeSort => 'ترتيب';

  @override
  String get storePopularity => 'الأكثر شيوعاً';

  @override
  String get storePrice => 'السعر';

  @override
  String get storeAll => 'الكل';

  @override
  String get storeLight => 'الإضاءة';

  @override
  String get storeAny => 'أي';

  @override
  String get storeDifficulty => 'الصعوبة';

  @override
  String get storeEasy => 'سهلة';

  @override
  String get storeLimitedOffer => 'موسم الزيتون';

  @override
  String get storeEndsSunday => 'حتى نهاية ديسمبر';

  @override
  String get storeSpringSale => 'خصم 10% على كل الطلبات';

  @override
  String get storeSpringSaleBody =>
      'استخدم الرمز OLIVE10 عند الدفع. يشمل النباتات والأصص ومستلزمات العناية.';

  @override
  String get storeOffPlanters => 'الرمز OLIVE10';

  @override
  String get storeShopCurated => 'عرض جميع العروض';

  @override
  String get storeFeatured => 'كل المنتجات';

  @override
  String get storeGridView => 'عرض شبكة';

  @override
  String get storeView => 'عرض';

  @override
  String get storeEmptyTitle => 'لا يوجد شيء في هذه الفئة بعد';

  @override
  String get storeEmptyBody => 'جرّب فلتراً آخر أو امسح البحث.';

  @override
  String get storeViewInSpace => 'اعرضها في مساحتك';

  @override
  String get storeViewCart => 'عرض السلة';

  @override
  String get catAllPlants => 'كل النباتات';

  @override
  String get catIndoor => 'داخلية';

  @override
  String get catLowLight => 'إضاءة منخفضة';

  @override
  String get catPetFriendly => 'آمنة للحيوانات';

  @override
  String get catAirPurifying => 'منقية للهواء';

  @override
  String get catSucculents => 'عصاريات';

  @override
  String get catOutdoor => 'خارجية';

  @override
  String get catCeramics => 'فخاريات';

  @override
  String get badgeBestSeller => 'الأكثر مبيعاً';

  @override
  String get badgeStatement => 'لافتة للنظر';

  @override
  String get badgeEasyCare => 'عناية سهلة';

  @override
  String get badgeLowWater => 'ري قليل';

  @override
  String get badgeCompact => 'صغيرة الحجم';

  @override
  String get badgeOrganic => 'عضوي';

  @override
  String get badgeArtisan => 'صناعة يدوية';

  @override
  String storeCartCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count منتجاً في السلة',
      few: '$count منتجات في السلة',
      two: 'منتجان في السلة',
      one: 'منتج واحد في السلة',
      zero: 'السلة فارغة',
    );
    return '$_temp0';
  }

  @override
  String storeCartTotal(String total) {
    return 'المجموع $total';
  }

  @override
  String storeModuleStub(String module) {
    return '$module سيتوفر قريباً.';
  }

  @override
  String get profileTitle => 'ملفي الشخصي';

  @override
  String get profileEyebrow => 'حسابك';

  @override
  String get profileName => 'اسمك';

  @override
  String get profileEmail => 'your.email@example.com';

  @override
  String get profileEdit => 'تعديل الملف';

  @override
  String get profilePlants => 'نباتات';

  @override
  String get profileOrders => 'طلبات';

  @override
  String get profileFavorites => 'مفضلة';

  @override
  String get profileMyAccount => 'حسابي';

  @override
  String get profileGeneral => 'عام';

  @override
  String get profileMyOrders => 'طلباتي';

  @override
  String get profileMyOrdersSub => 'تابع طلباتك';

  @override
  String get profileMyFavorites => 'المفضلة';

  @override
  String get profileMyFavoritesSub => 'نباتاتك المفضلة';

  @override
  String get profileMyAddresses => 'عناويني';

  @override
  String get profileMyAddressesSub => 'إدارة عناوين التوصيل';

  @override
  String get profilePlantCare => 'العناية بالنبات';

  @override
  String get profilePlantCareSub => 'إدارة نباتاتك';

  @override
  String get profileSettings => 'الإعدادات';

  @override
  String get profileSettingsSub => 'تفضيلات التطبيق';

  @override
  String get profileHelp => 'المساعدة والدعم';

  @override
  String get profileHelpSub => 'احصل على المساعدة';

  @override
  String get profileLogout => 'تسجيل الخروج';

  @override
  String get profileLogoutSub => 'الخروج من حسابك';

  @override
  String get helpHeroTitle => 'كيف يمكننا مساعدتك؟';

  @override
  String get helpHeroBody =>
      'اعثر على إجابات وتعرّف كيف تحصل على أفضل تجربة مع سمارت بلانت.';

  @override
  String get helpFaq => 'الأسئلة الشائعة';

  @override
  String get helpQ1 => 'كيف أشخّص مرض نبتتي؟';

  @override
  String get helpA1 =>
      'افتح طبيب النباتات، واختر صورة واضحة لنبتتك، ثم اضغط «تحليل النبتة». سيعرض لك التطبيق الحالات المحتملة ونصائح العناية.';

  @override
  String get helpQ2 => 'ما مدى دقة تشخيص الذكاء الاصطناعي؟';

  @override
  String get helpA2 =>
      'نتائج الذكاء الاصطناعي تقديرات مبنية على الصورة المرسلة، وقد لا تكون صحيحة دائماً. افحص نبتتك جيداً واستشر مختصاً إذا استمرت المشكلة.';

  @override
  String get helpQ3 => 'كيف أجد منتجاً؟';

  @override
  String get helpA3 =>
      'افتح المتجر وتصفّح الفئات، أو استخدم البحث للعثور على النباتات ومستلزمات الزراعة.';

  @override
  String get helpQ4 => 'كيف أقدّم طلباً؟';

  @override
  String get helpA4 =>
      'أضف المنتجات التي تريدها إلى السلة، ثم اتبع خطوات إتمام الطلب.';

  @override
  String get helpQ5 => 'كيف أصوّر نبتتي بشكل أفضل؟';

  @override
  String get helpA5 =>
      'استخدم إضاءة جيدة، واحرص على ظهور الأوراق المصابة بوضوح، وتجنّب الصور المهتزة أو المعتمة.';

  @override
  String get helpMore => 'هل تحتاج إلى مساعدة إضافية؟';

  @override
  String get helpOrders => 'الطلبات والتوصيل';

  @override
  String get helpOrdersSub => 'المساعدة في الشراء والتوصيل';

  @override
  String get helpOrdersBody =>
      'للاستفسار عن الطلبات والتوصيل، تواصل مع فريق دعم سمارت بلانت.';

  @override
  String get helpDoctor => 'طبيب النباتات الذكي';

  @override
  String get helpDoctorSub => 'المساعدة في تحليل النبتة';

  @override
  String get helpDoctorBody =>
      'اختر صورة واضحة للنبتة وانتظر حتى يكتمل التحليل. نتائج الذكاء الاصطناعي اقتراحات وليست تشخيصاً مؤكداً.';

  @override
  String get helpReport => 'الإبلاغ عن مشكلة';

  @override
  String get helpReportSub => 'حل مشاكل التطبيق';

  @override
  String get helpReportBody =>
      'إذا لم تعمل إحدى الميزات، أعد المحاولة مع اتصال إنترنت مستقر. يتطلب تحليل الذكاء الاصطناعي أيضاً أن يكون الخادم متاحاً.';

  @override
  String get helpTagline => 'معك للعناية بنباتاتك.';

  @override
  String get gotIt => 'حسناً';

  @override
  String get gardenEyebrow => 'حديقتي';

  @override
  String get gardenTitle => 'حديقتي';

  @override
  String get gardenSubtitle => 'مواعيد الري وسجل كل نبتة.';

  @override
  String get gardenHeroTitle => 'حديقتك في مكان واحد';

  @override
  String gardenHeroCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'لديك $count نبتة في حديقتك.',
      few: 'لديك $count نباتات في حديقتك.',
      two: 'لديك نبتتان في حديقتك.',
      one: 'لديك نبتة واحدة في حديقتك.',
      zero: 'حديقتك فارغة حالياً.',
    );
    return '$_temp0';
  }

  @override
  String get gardenHeroTip => 'القليل من الاهتمام يصنع فرقاً كبيراً.';

  @override
  String get gardenAddPlant => 'أضف نبتة';

  @override
  String get gardenMyPlants => 'نباتاتي';

  @override
  String gardenPlantsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count نبتة',
      few: '$count نباتات',
      two: 'نبتتان',
      one: 'نبتة واحدة',
      zero: 'لا توجد نباتات',
    );
    return '$_temp0';
  }

  @override
  String get gardenEmptyTitle => 'حديقتك بانتظارك';

  @override
  String get gardenEmptyBody => 'أضف نبتتك الأولى وابدأ.';

  @override
  String get gardenAddFirst => 'أضف نبتتك الأولى';

  @override
  String get gardenAddDialogTitle => 'إضافة نبتة جديدة';

  @override
  String get gardenPlantName => 'اسم النبتة';

  @override
  String get gardenPlantNameHint => 'مثال: وردتي';

  @override
  String get gardenPlantType => 'نوع النبتة';

  @override
  String get gardenPlantTypeHint => 'مثال: ورد';

  @override
  String get gardenAdded => 'تمت إضافة النبتة';

  @override
  String get gardenRemoveTitle => 'حذف النبتة؟';

  @override
  String gardenRemoveBody(String name) {
    return 'هل تريد حذف $name من حديقتك؟';
  }

  @override
  String get gardenRemove => 'حذف';

  @override
  String get gardenRemovePlant => 'حذف النبتة';

  @override
  String gardenRemoved(String name) {
    return 'تم حذف $name من حديقتك';
  }

  @override
  String get gardenPlantOptions => 'خيارات النبتة';

  @override
  String get gardenMyPlant => 'نبتتي';

  @override
  String gardenWaterIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'يجب ريّها بعد $days يوماً',
      few: 'يجب ريّها بعد $days أيام',
      two: 'يجب ريّها بعد يومين',
      one: 'يجب ريّها غداً',
      zero: 'يجب ريّها اليوم',
    );
    return '$_temp0';
  }

  @override
  String get gardenWaterUnset => 'حدّد موعد الري';

  @override
  String get gardenLightIndirect => 'ضوء غير مباشر';

  @override
  String get gardenLightLowBright => 'من ضوء خافت إلى قوي';

  @override
  String get gardenLightMedium => 'ضوء متوسط';

  @override
  String get gardenLightUnknown => 'أضف احتياج الضوء';

  @override
  String get doctorPlantDoctor => 'طبيب النباتات';

  @override
  String get doctorAiAssistant => 'مساعد ذكي';

  @override
  String get doctorAttachPhoto => 'أرفق صورة نبتة';

  @override
  String get doctorAddPhoto => 'أضف صورة نبتة';

  @override
  String get doctorTakePhoto => 'التقط صورة';

  @override
  String get doctorTakePhotoSub => 'صوّر النبتة أو الورقة';

  @override
  String get doctorGallery => 'اختر من المعرض';

  @override
  String get doctorGallerySub => 'اختر صورة من جهازك';

  @override
  String get doctorEyebrow => 'طبيب النباتات';

  @override
  String get doctorHeroTitle => 'صوّر الورقة وسنخبرك بحالتها.';

  @override
  String get doctorHeroBody => 'أو اسأل عن الري والضوء والتربة.';

  @override
  String get doctorAnalyzePhoto => 'حلّل صورة نبتة';

  @override
  String get doctorHowHelp => 'كيف يمكنني مساعدتك؟';

  @override
  String get doctorChooseTopic => 'اختر موضوعاً للبدء';

  @override
  String get doctorCheckProblem => 'افحص مشكلة نبتة';

  @override
  String get doctorCheckProblemSub => 'تعرّف على أمراض الأوراق المحتملة';

  @override
  String get doctorWatering => 'نصائح الري';

  @override
  String get doctorWateringSub => 'اسأل عن عدد مرات ري نباتاتك';

  @override
  String get doctorWateringQ => 'كم مرة يجب أن أروي نباتاتي؟';

  @override
  String get doctorLight => 'الضوء والمكان';

  @override
  String get doctorLightSub => 'اعرف الضوء المناسب لنبتتك';

  @override
  String get doctorLightQ => 'كيف أختار الضوء المناسب لنبتتي؟';

  @override
  String get doctorDisclaimer =>
      'اقتراحات الذكاء الاصطناعي تقديرية. تأكد من القرارات المهمة بمصادر زراعية موثوقة.';

  @override
  String get doctorChecking => 'جارٍ فحص نبتتك...';

  @override
  String get doctorSending => 'جارٍ إرسال رسالتك...';

  @override
  String get doctorPhotoAttached => 'تم إرفاق الصورة';

  @override
  String get doctorRemovePhoto => 'إزالة الصورة';

  @override
  String get doctorAskHint => 'اسأل عن نبتتك...';

  @override
  String get doctorFooter => 'سمارت بلانت | عناية بالنبات بالذكاء الاصطناعي';

  @override
  String get doctorSend => 'إرسال';

  @override
  String storeItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count منتجاً',
      few: '$count منتجات',
      two: 'منتجان',
      one: 'منتج واحد',
      zero: 'لا منتجات',
    );
    return '$_temp0';
  }

  @override
  String get lightLow => 'ضوء خافت';

  @override
  String get lightBright => 'ضوء قوي';

  @override
  String get difficultyEasy => 'سهلة';

  @override
  String get difficultyModerate => 'متوسطة';

  @override
  String get difficultyExpert => 'تحتاج إلى خبرة';

  @override
  String get badgeBrightLight => 'ضوء قوي';

  @override
  String get badgePetFriendly => 'آمنة للحيوانات';

  @override
  String get badgePatioReady => 'مناسبة للشرفة';

  @override
  String get cartTitle => 'سلة التسوق';

  @override
  String get cartEyebrow => 'سلة المشتريات';

  @override
  String get cartEmptyTitle => 'سلة التسوق فارغة';

  @override
  String get cartEmptyBody => 'تصفّح المتجر وأضف النباتات التي تعجبك.';

  @override
  String get cartBrowse => 'تصفّح المتجر';

  @override
  String get cartSubtotal => 'المجموع الفرعي';

  @override
  String get cartDelivery => 'التوصيل';

  @override
  String get cartFree => 'مجاني';

  @override
  String get cartTotal => 'المجموع';

  @override
  String cartFreeDeliveryHint(String amount) {
    return 'أضف $amount أخرى للحصول على توصيل مجاني';
  }

  @override
  String get cartFreeDeliveryReached => 'حصلت على توصيل مجاني';

  @override
  String get cartCheckout => 'إتمام الطلب';

  @override
  String get cartRemove => 'إزالة';

  @override
  String cartRemoved(String name) {
    return 'تم حذف $name من السلة';
  }

  @override
  String get cartSummary => 'ملخص الطلب';

  @override
  String get checkoutTitle => 'إتمام الطلب';

  @override
  String get checkoutEyebrow => 'خطوة أخيرة';

  @override
  String get checkoutAddress => 'عنوان التوصيل';

  @override
  String get checkoutAddAddress => 'أضف عنواناً';

  @override
  String get checkoutChange => 'إدارة';

  @override
  String get checkoutPayment => 'طريقة الدفع';

  @override
  String get payCash => 'الدفع نقداً عند الاستلام';

  @override
  String get payCashSub => 'ادفع لمندوب التوصيل عند الاستلام';

  @override
  String get payCard => 'بطاقة عند الاستلام';

  @override
  String get payCardSub => 'يحمل مندوب التوصيل جهاز دفع بالبطاقة';

  @override
  String get checkoutItems => 'المنتجات';

  @override
  String get checkoutPlace => 'تأكيد الطلب';

  @override
  String get checkoutNeedAddress => 'أضف عنوان توصيل أولاً';

  @override
  String get orderPlacedTitle => 'تم تقديم الطلب';

  @override
  String orderPlacedBody(String id) {
    return 'طلبك $id قيد التجهيز. سنُعلمك عند شحنه.';
  }

  @override
  String get orderPlacedView => 'عرض طلباتي';

  @override
  String get orderPlacedContinue => 'متابعة التسوق';

  @override
  String get productCare => 'دليل العناية';

  @override
  String get productLight => 'الضوء';

  @override
  String get productWater => 'الري';

  @override
  String productWaterEvery(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'كل $days يوماً',
      few: 'كل $days أيام',
      two: 'كل يومين',
      one: 'كل يوم',
    );
    return '$_temp0';
  }

  @override
  String get productDifficulty => 'مستوى العناية';

  @override
  String get productPets => 'الحيوانات الأليفة';

  @override
  String get productPetSafe => 'آمنة';

  @override
  String get productPetToxic => 'أبعدها عن الحيوانات';

  @override
  String get productAbout => 'عن المنتج';

  @override
  String get productAddToCart => 'أضف إلى السلة';

  @override
  String productAdded(String name) {
    return 'تمت إضافة $name إلى السلة';
  }

  @override
  String get productViewInSpace => 'اعرضها في مساحتك';

  @override
  String productReviews(int count) {
    return '$count تقييم';
  }

  @override
  String get productNotFound => 'هذا المنتج لم يعد متوفراً.';

  @override
  String get productYouMayLike => 'قد يعجبك أيضاً';

  @override
  String productInCart(int count) {
    return '$count في السلة';
  }

  @override
  String get ordersTitle => 'طلباتي';

  @override
  String get ordersEyebrow => 'سجل الطلبات';

  @override
  String get ordersEmptyTitle => 'لا توجد طلبات بعد';

  @override
  String get ordersEmptyBody => 'ستظهر طلباتك هنا.';

  @override
  String orderNumber(String id) {
    return 'طلب $id';
  }

  @override
  String orderItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count منتجاً',
      few: '$count منتجات',
      two: 'منتجان',
      one: 'منتج واحد',
    );
    return '$_temp0';
  }

  @override
  String get statusProcessing => 'قيد التجهيز';

  @override
  String get statusShipped => 'قيد التوصيل';

  @override
  String get statusDelivered => 'تم التوصيل';

  @override
  String get statusCancelled => 'ملغي';

  @override
  String get orderCancel => 'إلغاء الطلب';

  @override
  String orderCancelled(String id) {
    return 'تم إلغاء الطلب $id';
  }

  @override
  String get orderReorder => 'إعادة الطلب';

  @override
  String get orderReordered => 'تمت إضافة المنتجات إلى السلة';

  @override
  String orderPlacedOn(String date) {
    return 'بتاريخ $date';
  }

  @override
  String get orderTrackPlaced => 'تم الطلب';

  @override
  String get favoritesTitle => 'المفضلة';

  @override
  String get favoritesEyebrow => 'محفوظة لوقت لاحق';

  @override
  String get favoritesEmptyTitle => 'لا توجد عناصر في المفضلة';

  @override
  String get favoritesEmptyBody => 'اضغط على رمز القلب في أي منتج لحفظه هنا.';

  @override
  String get favoritesRemove => 'إزالة من المفضلة';

  @override
  String get addressesTitle => 'عناويني';

  @override
  String get addressesEyebrow => 'التوصيل';

  @override
  String get addressesEmptyTitle => 'لا توجد عناوين بعد';

  @override
  String get addressesEmptyBody => 'أضف العنوان الذي نوصل إليه طلباتك.';

  @override
  String get addressAdd => 'إضافة عنوان';

  @override
  String get addressDefault => 'الافتراضي';

  @override
  String get addressMakeDefault => 'اجعله الافتراضي';

  @override
  String get addressDelete => 'حذف';

  @override
  String get addressLabel => 'الاسم';

  @override
  String get addressLabelHint => 'المنزل، العمل...';

  @override
  String get addressCity => 'المدينة';

  @override
  String get addressCityHint => 'مثال: نابلس';

  @override
  String get addressStreet => 'الشارع والبناية';

  @override
  String get addressStreetHint => 'مثال: شارع رفيديا 14';

  @override
  String get addressPhone => 'رقم الجوال';

  @override
  String get addressSave => 'حفظ العنوان';

  @override
  String get addressSaved => 'تم حفظ العنوان';

  @override
  String get addressFillAll => 'يرجى تعبئة جميع الحقول';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsEyebrow => 'التفضيلات';

  @override
  String get settingsNotifications => 'الإشعارات';

  @override
  String get settingsWatering => 'تذكير الري';

  @override
  String get settingsWateringSub => 'ذكّرني عندما تحتاج نبتة إلى الري';

  @override
  String get settingsOrders => 'تحديثات الطلبات';

  @override
  String get settingsOrdersSub => 'عند شحن الطلب أو توصيله';

  @override
  String get settingsOffers => 'العروض والأخبار';

  @override
  String get settingsOffersSub => 'تخفيضات موسمية ونباتات جديدة';

  @override
  String get settingsUnits => 'الوحدات';

  @override
  String get settingsTemperature => 'الحرارة';

  @override
  String get settingsAbout => 'عن التطبيق';

  @override
  String settingsVersion(String version) {
    return 'الإصدار $version';
  }

  @override
  String get editProfileTitle => 'تعديل الملف';

  @override
  String get editProfileName => 'الاسم الكامل';

  @override
  String get editProfileEmail => 'البريد الإلكتروني';

  @override
  String get editProfilePhone => 'رقم الجوال';

  @override
  String get editProfileCity => 'المدينة';

  @override
  String get editProfileSave => 'حفظ التغييرات';

  @override
  String get editProfileSaved => 'تم تحديث الملف';

  @override
  String get editProfileNameRequired => 'لا يمكن ترك الاسم فارغاً';

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String get notificationsEyebrow => 'المستجدات';

  @override
  String get notificationsEmptyTitle => 'لا توجد إشعارات جديدة';

  @override
  String get notificationsEmptyBody =>
      'ستظهر هنا تذكيرات الري وتحديثات الطلبات.';

  @override
  String notifWaterTitle(String name) {
    return '$name بحاجة إلى الري';
  }

  @override
  String notifWaterBody(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'كان موعد ريّها قبل $days يوماً.',
      few: 'كان موعد ريّها قبل $days أيام.',
      two: 'كان موعد ريّها قبل يومين.',
      one: 'كان موعد ريّها أمس.',
      zero: 'موعد ريّها اليوم.',
    );
    return '$_temp0';
  }

  @override
  String notifWaterSoonTitle(String name) {
    return 'موعد ري $name غداً';
  }

  @override
  String get notifWaterSoonBody => 'جهّز أداة الري.';

  @override
  String notifOrderTitle(String id) {
    return 'الطلب $id';
  }

  @override
  String get notifTipTitle => 'الحديقة هذا الشهر';

  @override
  String get notifMarkRead => 'تعليم الكل كمقروء';

  @override
  String get notifWaterNow => 'تم الري';

  @override
  String get plantWaterNow => 'تم الري';

  @override
  String plantWatered(String name, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'بعد $days يوماً',
      few: 'بعد $days أيام',
      two: 'بعد يومين',
      one: 'غداً',
    );
    return 'تم ري $name. الموعد القادم $_temp0.';
  }

  @override
  String get plantSchedule => 'جدول الري';

  @override
  String get plantLastWatered => 'آخر ري';

  @override
  String get plantNever => 'لم تُروَ بعد';

  @override
  String get plantNext => 'الري القادم';

  @override
  String plantOverdue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'متأخر $days يوماً',
      few: 'متأخر $days أيام',
      two: 'متأخر يومين',
      one: 'متأخر يوماً واحداً',
    );
    return '$_temp0';
  }

  @override
  String get plantToday => 'اليوم';

  @override
  String get plantTomorrow => 'غداً';

  @override
  String plantInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'بعد $days يوماً',
      few: 'بعد $days أيام',
      two: 'بعد يومين',
      one: 'غداً',
    );
    return '$_temp0';
  }

  @override
  String get plantEvery => 'الري كل';

  @override
  String get plantDays => 'أيام';

  @override
  String get plantHistory => 'السجل';

  @override
  String get plantHistoryEmpty => 'لا يوجد شيء مسجّل بعد.';

  @override
  String get plantEventWatered => 'ري';

  @override
  String get plantEventDiagnosis => 'فحص ذكي';

  @override
  String get plantEventNote => 'ملاحظة';

  @override
  String get plantAddNote => 'أضف ملاحظة';

  @override
  String get plantNoteHint => 'ورقة جديدة، تغيير الأصيص، نقلها إلى النافذة...';

  @override
  String get plantCheckWithDoctor => 'افحصها لدى طبيب النباتات';

  @override
  String get plantNotFound => 'هذه النبتة غير موجودة في حديقتك.';

  @override
  String get plantDetails => 'التفاصيل';

  @override
  String gardenDueToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count نبتة تحتاج إلى الري اليوم',
      few: '$count نباتات تحتاج إلى الري اليوم',
      two: 'نبتتان تحتاجان إلى الري اليوم',
      one: 'نبتة واحدة تحتاج إلى الري اليوم',
    );
    return '$_temp0';
  }

  @override
  String get gardenAllWatered => 'جميع النباتات مرويّة';

  @override
  String get gardenWaterEvery => 'الري كل (أيام)';

  @override
  String get localTitle => 'نباتات من بلادنا';

  @override
  String get localEyebrow => 'من فلسطين';

  @override
  String get localSubtitle =>
      'نباتات تنمو في جبالنا وحقولنا ومطابخنا، وطريقة زراعتها في المنزل.';

  @override
  String get localSeeAll => 'عرض الكل';

  @override
  String get localUses => 'الاستخدامات';

  @override
  String get localHowToGrow => 'طريقة الزراعة';

  @override
  String get localPlantSeason => 'أفضل وقت للزراعة';

  @override
  String get localAddToGarden => 'أضف إلى حديقتي';

  @override
  String localAdded(String name) {
    return 'تمت إضافة $name إلى حديقتك';
  }

  @override
  String get localBuy => 'اشترها من المتجر';

  @override
  String get seasonTitle => 'التقويم الزراعي';

  @override
  String get seasonEyebrow => 'شهراً بشهر';

  @override
  String get seasonSubtitle =>
      'ماذا تزرع وكيف تعتني بحديقتك على مدار العام، بحسب مناخنا المحلي.';

  @override
  String get seasonThisMonth => 'هذا الشهر';

  @override
  String get seasonPlant => 'ازرع الآن';

  @override
  String get seasonCare => 'نصيحة عناية';

  @override
  String get seasonOpen => 'افتح التقويم';

  @override
  String get homeNotifications => 'الإشعارات';

  @override
  String get doctorAnalyzeRequest => 'يرجى تحليل هذه النبتة وفحص صحتها.';

  @override
  String get doctorReportTitle => 'فحص صحة النبتة';

  @override
  String get doctorNotPlant =>
      'تعذّر التعرف على نبتة في الصورة بشكل مؤكد. ارفع صورة واضحة للنبتة أو لأوراقها.';

  @override
  String get doctorHealthy => 'تبدو النبتة بصحة جيدة.';

  @override
  String get doctorUnhealthy => 'قد تعاني النبتة من مشكلة صحية.';

  @override
  String doctorConfidence(String value) {
    return 'نسبة الثقة: $value%';
  }

  @override
  String get doctorPossible => 'مشاكل محتملة';

  @override
  String get doctorNoDisease => 'لم يتم تحديد مرض معيّن.';

  @override
  String get doctorNoDetails =>
      'تم تحليل الصورة، لكن التفاصيل لم تكن كافية لتقييم محدد.';

  @override
  String get doctorBiological => 'علاج طبيعي';

  @override
  String get doctorChemical => 'علاج كيميائي';

  @override
  String get doctorPrevention => 'الوقاية';

  @override
  String get doctorNote =>
      'هذا تقدير من الذكاء الاصطناعي وليس تشخيصاً نهائياً. افحص النبتة وظروفها قبل العلاج.';

  @override
  String get doctorSaveToPlant => 'احفظ في سجل نبتتي';

  @override
  String get doctorChoosePlant => 'ما هي هذه النبتة؟';

  @override
  String doctorSaved(String name) {
    return 'تم الحفظ في سجل $name';
  }

  @override
  String get doctorSuggestedProduct => 'علاج مقترح';

  @override
  String get doctorView => 'عرض';

  @override
  String get doctorErrPick => 'تعذّر فتح الصورة. يرجى المحاولة مرة أخرى.';

  @override
  String get doctorErrNoImage => 'اختر صورة أولاً.';

  @override
  String get doctorErrFormat =>
      'نوع الصورة غير مدعوم. استخدم JPG أو PNG أو WEBP.';

  @override
  String get doctorErrConnect =>
      'تعذّر الاتصال بخدمة طبيب النباتات. يرجى المحاولة لاحقاً.';

  @override
  String get doctorErrTimeout =>
      'استغرق الطلب وقتاً طويلاً. يرجى المحاولة مرة أخرى.';

  @override
  String get doctorErrUnexpected => 'أعادت الخدمة رداً غير متوقع.';

  @override
  String get doctorErrEmpty => 'لم يصل رد من المساعد. يرجى المحاولة مرة أخرى.';

  @override
  String get doctorErrServer => 'حدث خطأ في الخدمة.';

  @override
  String get doctorErrUnknown => 'عذراً، حدث خطأ.';

  @override
  String get specAgronomist => 'مهندس زراعي';

  @override
  String get specPathologist => 'طبيب نبات';

  @override
  String get specLandscaper => 'مهندس تنسيق حدائق';

  @override
  String get specIrrigation => 'فني ري';

  @override
  String get specGardener => 'بستاني وفني أشجار';

  @override
  String get expertsTitle => 'المهندسون';

  @override
  String get expertsEyebrow => 'استشر المهندس';

  @override
  String get expertsSubtitle => 'تحدّث مع مهندس زراعي أو احجز زيارة.';

  @override
  String get expertsAll => 'الكل';

  @override
  String get expertsEmpty => 'لا يوجد مهندسون بعد.';

  @override
  String expertYears(int count) {
    return '$count سنة خبرة';
  }

  @override
  String get expertAvailable => 'متاح';

  @override
  String get expertBusy => 'مشغول';

  @override
  String get expertServices => 'الخدمات';

  @override
  String get expertAbout => 'نبذة';

  @override
  String get expertChat => 'ابدأ محادثة';

  @override
  String get expertContinueChat => 'متابعة المحادثة';

  @override
  String expertReviews(int count) {
    return '$count تقييم';
  }

  @override
  String get expertsHomeTitle => 'هل تحتاج إلى مهندس؟';

  @override
  String get expertsHomeBody =>
      'تحدّث مع مهندسنا الزراعي عن أي مشكلة في نباتاتك.';

  @override
  String get expertsSeeAll => 'تواصل مع المهندس';

  @override
  String get expertSuggested => 'يمكن للمهندس مساعدتك في ذلك';

  @override
  String get chatsTitle => 'الرسائل';

  @override
  String get chatsEyebrow => 'المحادثات';

  @override
  String get chatsEmptyTitle => 'لا توجد محادثات بعد';

  @override
  String get chatsEmptyBody => 'ابدأ محادثة من صفحة المهندس.';

  @override
  String get chatHint => 'اكتب رسالة...';

  @override
  String get chatSend => 'إرسال';

  @override
  String get chatAdmin => 'الإدارة';

  @override
  String get chatYou => 'أنت';

  @override
  String get chatStart => 'ابدأ بوصف مشكلة نبتتك.';

  @override
  String get chatAskAi => 'اقترح رداً بالذكاء الاصطناعي';

  @override
  String get chatDrafting => 'جارٍ كتابة المسودة...';

  @override
  String get chatNoThread => 'هذه المحادثة غير موجودة.';

  @override
  String get expertDashTitle => 'لوحة المهندس';

  @override
  String expertDashHello(String name) {
    return 'أهلاً $name';
  }

  @override
  String get expertDashAvailable => 'متاح لمحادثات جديدة';

  @override
  String get expertDashAvailableSub =>
      'أوقفها عندما تكون مشغولاً، وسيظهر للمستخدمين أنك مشغول.';

  @override
  String get expertDashUnread => 'غير مقروءة';

  @override
  String get expertDashChats => 'المحادثات';

  @override
  String get expertDashRating => 'التقييم';

  @override
  String get expertDashInbox => 'صندوق الرسائل';

  @override
  String get expertDashProfile => 'ملفي العام';

  @override
  String get profileLogoutShort => 'تسجيل الخروج';

  @override
  String get expertPending => 'حسابك بانتظار موافقة الإدارة.';

  @override
  String get adminTitle => 'لوحة الإدارة';

  @override
  String get adminEyebrow => 'إدارة سمارت بلانت';

  @override
  String get adminDashboard => 'الرئيسية';

  @override
  String get adminProducts => 'المنتجات';

  @override
  String get adminOrders => 'الطلبات';

  @override
  String get adminCustomers => 'العملاء';

  @override
  String get adminExperts => 'المهندسون';

  @override
  String get adminMessages => 'الرسائل';

  @override
  String get adminSettings => 'الإعدادات';

  @override
  String get adminRevenue => 'الإيرادات';

  @override
  String get adminRevenueSub => 'من الطلبات الموصّلة';

  @override
  String get adminOpenOrders => 'طلبات مفتوحة';

  @override
  String get adminLowStock => 'مخزون قليل';

  @override
  String get adminPendingExperts => 'بانتظار الموافقة';

  @override
  String get adminRecentOrders => 'آخر الطلبات';

  @override
  String get adminViewAll => 'عرض الكل';

  @override
  String get adminNeedsAttention => 'بحاجة لمتابعة';

  @override
  String adminLowStockItem(String name, int count) {
    return '$name: متبقٍ $count فقط';
  }

  @override
  String get adminAddProduct => 'إضافة منتج';

  @override
  String get adminEditProduct => 'تعديل المنتج';

  @override
  String get adminDeleteProduct => 'حذف المنتج';

  @override
  String adminDeleteConfirm(String name) {
    return 'هل تريد حذف $name؟ لا يمكن التراجع عن ذلك.';
  }

  @override
  String get adminProductName => 'اسم المنتج';

  @override
  String get adminProductNursery => 'المشتل / الماركة';

  @override
  String get adminProductPrice => 'السعر (₪)';

  @override
  String get adminProductStock => 'المخزون';

  @override
  String get adminProductDescEn => 'الوصف (إنجليزي)';

  @override
  String get adminProductDescAr => 'الوصف (عربي)';

  @override
  String get adminSave => 'حفظ';

  @override
  String get adminSaved => 'تم الحفظ';

  @override
  String get adminDeleted => 'تم الحذف';

  @override
  String get adminInvalidProduct => 'أدخل الاسم والسعر والكمية المتوفرة';

  @override
  String adminStockLabel(int count) {
    return 'المخزون: $count';
  }

  @override
  String get adminSearchProducts => 'ابحث في المنتجات';

  @override
  String get adminOrderCustomer => 'العميل';

  @override
  String get adminSetStatus => 'تغيير الحالة';

  @override
  String adminStatusChanged(String id, String status) {
    return 'الطلب $id: $status';
  }

  @override
  String get adminFilterAll => 'الكل';

  @override
  String adminCustomerOrders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count طلباً',
      few: '$count طلبات',
      two: 'طلبان',
      one: 'طلب واحد',
      zero: 'لا توجد طلبات',
    );
    return '$_temp0';
  }

  @override
  String get adminActive => 'فعّال';

  @override
  String get adminBlocked => 'محظور';

  @override
  String get adminBlock => 'حظر';

  @override
  String get adminUnblock => 'إلغاء الحظر';

  @override
  String get adminApprove => 'موافقة';

  @override
  String get adminHide => 'إخفاء';

  @override
  String get adminApproved => 'موافق عليه';

  @override
  String get adminPending => 'بانتظار الموافقة';

  @override
  String get adminMessageExpert => 'مراسلة';

  @override
  String adminLoginAs(String password) {
    return 'كلمة مرور المهندس: $password';
  }

  @override
  String get adminAccount => 'حساب الإدارة';

  @override
  String get adminStoreSettings => 'إعدادات المتجر';

  @override
  String adminFreeDelivery(String amount) {
    return 'توصيل مجاني من $amount';
  }

  @override
  String adminDeliveryFee(String amount) {
    return 'رسوم التوصيل $amount';
  }

  @override
  String get adminOpenStore => 'فتح تطبيق العميل';

  @override
  String get aiAskTitle => 'أسئلة عن نباتاتك';

  @override
  String get aiAskEyebrow => 'المساعد الذكي';

  @override
  String get aiAskIntro =>
      'اسأل عن نباتاتك. تأخذ الإجابة بعين الاعتبار حديقتك وسلتك والصفحة التي تتصفحها.';

  @override
  String get aiAskHint => 'اسأل عن نباتاتك...';

  @override
  String get aiAskButton => 'اسأل';

  @override
  String get aiThinking => 'جارٍ كتابة الإجابة...';

  @override
  String get aiQuickToday => 'ماذا عليّ أن أفعل اليوم؟';

  @override
  String get aiQuickWhich => 'أي نبتة تناسب منزلي؟';

  @override
  String get aiQuickYellow => 'لماذا تصفرّ أوراق نبتتي؟';

  @override
  String get aiQuickGift => 'اقترح عليّ نبتة كهدية';

  @override
  String get aiErrorOffline =>
      'المساعد غير متاح حالياً. يرجى المحاولة لاحقاً أو التواصل مع المهندس.';

  @override
  String aiTalkToExpert(String name) {
    return 'تحدّث مع $name';
  }

  @override
  String get aiClear => 'محادثة جديدة';

  @override
  String get expertNewChat => 'رسالة جديدة';

  @override
  String get expertChooseRecipient => 'إلى من تريد إرسال الرسالة؟';

  @override
  String get expertCustomers => 'العملاء';

  @override
  String get chatStartExpert => 'اكتب أول رسالة.';

  @override
  String get mapWarehouse => 'مستودع سمارت بلانت';

  @override
  String get mapCustomer => 'العميل';

  @override
  String get mapCourier => 'مندوب التوصيل';

  @override
  String get mapAttribution => '© OpenStreetMap';

  @override
  String etaMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'يصل خلال $count دقيقة',
      few: 'يصل خلال $count دقائق',
      two: 'يصل خلال دقيقتين',
      one: 'يصل خلال دقيقة',
      zero: 'يصل الآن',
    );
    return '$_temp0';
  }

  @override
  String distanceKm(String value) {
    return '$value كم';
  }

  @override
  String get statusAssigned => 'جاهز للاستلام';

  @override
  String get trackTitle => 'تتبّع طلبك';

  @override
  String get trackCourier => 'مندوب التوصيل';

  @override
  String get trackWaiting => 'جارٍ تجهيز طلبك، وسيتم تعيين مندوب توصيل قريباً.';

  @override
  String trackAssigned(String name) {
    return 'سيستلم $name طلبك من المستودع.';
  }

  @override
  String trackOnTheWay(String name) {
    return '$name في الطريق إليك.';
  }

  @override
  String trackArrived(String name) {
    return 'وصل $name.';
  }

  @override
  String trackDelivered(String date) {
    return 'تم التوصيل بتاريخ $date';
  }

  @override
  String get callCourier => 'اتصال';

  @override
  String get orderTrack => 'تتبّع';

  @override
  String get courierTitle => 'التوصيل';

  @override
  String courierHello(String name) {
    return 'أهلاً $name';
  }

  @override
  String get courierOnShift => 'على الدوام';

  @override
  String get courierOnShiftSub =>
      'أوقفها عند انتهاء دوامك، ولن تُسند إليك الإدارة طلبات جديدة.';

  @override
  String get courierToPickUp => 'للاستلام';

  @override
  String get courierOnRoad => 'قيد التوصيل';

  @override
  String get courierDeliveredToday => 'تم توصيلها';

  @override
  String get courierMyDeliveries => 'توصيلاتي';

  @override
  String get courierNoDeliveries =>
      'لا توجد توصيلات حالياً. ستظهر هنا الطلبات الجديدة من الإدارة.';

  @override
  String get courierPickUp => 'تم الاستلام من المستودع';

  @override
  String get courierDeliver => 'تم التسليم للعميل';

  @override
  String courierPickedUp(String id) {
    return 'الطلب $id قيد التوصيل';
  }

  @override
  String courierDone(String id) {
    return 'تم توصيل الطلب $id';
  }

  @override
  String courierCollect(String amount) {
    return 'تحصيل $amount نقداً';
  }

  @override
  String courierCardPaid(String amount) {
    return 'بطاقة عند الاستلام: $amount';
  }

  @override
  String courierZone(String zone) {
    return 'المنطقة: $zone';
  }

  @override
  String get courierHistory => 'المسلَّمة';

  @override
  String get courierRoute => 'المسار';

  @override
  String get adminDelivery => 'التوصيل';

  @override
  String get adminCompanies => 'الشركات';

  @override
  String get adminCouriers => 'فريق التوصيل';

  @override
  String get adminLiveMap => 'الخريطة المباشرة';

  @override
  String get adminAssign => 'تحديد مندوب';

  @override
  String adminAssignTo(String name) {
    return 'إسناد إلى $name';
  }

  @override
  String adminSuggested(String city) {
    return 'مقترح لمنطقة $city';
  }

  @override
  String get adminUnassign => 'إزالة المندوب';

  @override
  String adminAssigned(String id, String name) {
    return 'تم إسناد الطلب $id إلى $name';
  }

  @override
  String get adminNeedsCourier => 'بحاجة لمندوب';

  @override
  String get adminOffShift => 'خارج الدوام';

  @override
  String adminActiveDeliveries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count توصيلة حالياً',
      few: '$count توصيلات حالياً',
      two: 'توصيلتان حالياً',
      one: 'توصيلة واحدة حالياً',
      zero: 'لا توجد توصيلات حالياً',
    );
    return '$_temp0';
  }

  @override
  String adminCourierPassword(String password) {
    return 'كلمة مرور مندوبي التوصيل: $password';
  }

  @override
  String get adminPendingProducts => 'منتجات بانتظار الموافقة';

  @override
  String get adminNoPendingProducts => 'لا توجد منتجات بانتظار الموافقة.';

  @override
  String get adminReject => 'رفض';

  @override
  String adminCompanyPassword(String password) {
    return 'كلمة مرور الشركات: $password';
  }

  @override
  String adminCompanyProducts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count منتجاً',
      few: '$count منتجات',
      two: 'منتجان',
      one: 'منتج واحد',
      zero: 'لا توجد منتجات',
    );
    return '$_temp0';
  }

  @override
  String adminByCompany(String name) {
    return 'من $name';
  }

  @override
  String adminSignedInAs(String name) {
    return 'مسجّل الدخول باسم $name';
  }

  @override
  String get vendorTitle => 'بوابة الشركات';

  @override
  String vendorHello(String name) {
    return '$name';
  }

  @override
  String get vendorPending =>
      'شركتك بانتظار موافقة سمارت بلانت. يمكنك إضافة المنتجات بعد موافقة الإدارة.';

  @override
  String get vendorProducts => 'منتجاتنا';

  @override
  String get vendorLive => 'معروض';

  @override
  String get vendorWaiting => 'بانتظار الموافقة';

  @override
  String get vendorSold => 'قطع مباعة';

  @override
  String get vendorRevenue => 'المبيعات';

  @override
  String get vendorLowStock => 'مخزون قليل';

  @override
  String get vendorOrders => 'طلبات فيها منتجاتنا';

  @override
  String get vendorNoOrders => 'لا توجد طلبات بعد.';

  @override
  String get vendorNoProducts => 'أضف منتجك الأول، وسيُعرض بعد الموافقة.';

  @override
  String get vendorAdded => 'تم الإرسال إلى سمارت بلانت للموافقة';

  @override
  String get vendorSellTitle => 'البيع على سمارت بلانت';

  @override
  String get vendorSellBody =>
      'المشاتل ومصانع الفخار والموردون: اعرضوا منتجاتكم في متجر سمارت بلانت.';

  @override
  String get vendorRegister => 'سجّل شركتك';

  @override
  String get vendorCompanyName => 'اسم الشركة';

  @override
  String get vendorContact => 'الشخص المسؤول';

  @override
  String get vendorEmail => 'البريد الإلكتروني للشركة';

  @override
  String get vendorCity => 'المدينة';

  @override
  String get vendorPhone => 'الهاتف';

  @override
  String get vendorSubmit => 'إرسال الطلب';

  @override
  String vendorRequestSent(String email) {
    return 'تم إرسال الطلب. سجّل الدخول بـ $email وكلمة المرور التي اخترتها للمتابعة.';
  }

  @override
  String get vendorEmailTaken => 'هذا البريد الإلكتروني مسجّل مسبقاً';

  @override
  String get vendorFillAll => 'يرجى تعبئة جميع الحقول ببريد إلكتروني صحيح';

  @override
  String get vendorJoinLink => 'هل أنت شركة؟ بِع على سمارت بلانت';

  @override
  String get addressPickOnMap => 'اضغط على الخريطة لتحديد الموقع بدقة';

  @override
  String get addressPinSet => 'تم تحديد الموقع';

  @override
  String get reviewsTitle => 'التقييمات';

  @override
  String get reviewComment => 'رأيك';

  @override
  String get reviewCommentHint => 'ما الذي أعجبك وما الذي لم يعجبك...';

  @override
  String get reviewSubmit => 'نشر التقييم';

  @override
  String get reviewNeedText => 'اكتب بضع كلمات أولاً';

  @override
  String get reviewThanks => 'شكراً لك، تمت إضافة تقييمك';

  @override
  String get reviewWrite => 'اكتب تقييم';

  @override
  String reviewWriteFor(String name) {
    return 'تقييمك لـ $name';
  }

  @override
  String get reviewsNone => 'لا توجد تقييمات بعد.';

  @override
  String get reviewOnlyBuyers => 'يمكن تقييم المنتج بعد استلامه فقط.';

  @override
  String get rateExpert => 'قيّم';

  @override
  String rateExpertTitle(String name) {
    return 'كيف كانت محادثتك مع $name؟';
  }

  @override
  String get briefButton => 'ملخص العميل';

  @override
  String briefTitle(String name) {
    return 'عن $name';
  }

  @override
  String get briefLoading => 'جارٍ قراءة المحادثة وسجل النباتات...';

  @override
  String get aiServerDown =>
      'تعذّر الاتصال بخادم سمارت بلانت. يرجى المحاولة مرة أخرى.';

  @override
  String get chatSendPhoto => 'إرسال صورة';

  @override
  String get chatPhoto => 'صورة';

  @override
  String get visitBook => 'احجز زيارة';

  @override
  String get visitTitle => 'حجز زيارة';

  @override
  String visitSubtitle(String name) {
    return 'سيزور $name موقعك لمعاينة نباتاتك.';
  }

  @override
  String get visitDay => 'اليوم';

  @override
  String get visitTime => 'الوقت';

  @override
  String get visitWhere => 'العنوان';

  @override
  String get visitNote => 'ما الذي تريد أن يعاينه؟';

  @override
  String get visitNoteHint => 'مثال: أوراق الليمون تلتف';

  @override
  String get visitSubmit => 'إرسال طلب الحجز';

  @override
  String get visitPickAll => 'اختر الوقت والعنوان';

  @override
  String get visitSent => 'تم إرسال الطلب. ستجد الرد في «زياراتي».';

  @override
  String get visitsTitle => 'زياراتي';

  @override
  String get visitsSub => 'زيارات المهندس التي حجزتها';

  @override
  String get visitsEmpty => 'لا توجد زيارات بعد.';

  @override
  String get visitRequests => 'طلبات الزيارة';

  @override
  String get visitPending => 'بانتظار الرد';

  @override
  String get visitAccepted => 'مؤكدة';

  @override
  String get visitDeclined => 'مرفوضة';

  @override
  String get visitDone => 'تمت';

  @override
  String get visitAccept => 'قبول';

  @override
  String get visitDecline => 'رفض';

  @override
  String get visitMarkDone => 'تمت الزيارة';

  @override
  String get vendorAddPhoto => 'أضف صورة المنتج';

  @override
  String get vendorDescription => 'الوصف';

  @override
  String get vendorDraft => 'اكتب الوصف تلقائياً';

  @override
  String get vendorNameFirst => 'اكتب اسم المنتج أولاً';

  @override
  String get statementTitle => 'كشف الحساب';

  @override
  String get statementMonth => 'الشهر';

  @override
  String get statementSales => 'المبيعات';

  @override
  String statementCommission(String value) {
    return 'العمولة $value%';
  }

  @override
  String get statementNet => 'صافي الشركة';

  @override
  String get statementEmpty => 'لا توجد مبيعات مسلّمة بعد.';

  @override
  String statementPending(String amount) {
    return '$amount في طلبات لم تُسلَّم بعد';
  }

  @override
  String adminCommission(String amount) {
    return 'عمولة $amount';
  }

  @override
  String get couponHint => 'رمز الخصم';

  @override
  String get couponApply => 'تطبيق';

  @override
  String get couponRemove => 'إزالة الرمز';

  @override
  String get couponInvalid => 'الرمز غير صحيح';

  @override
  String couponMin(String amount) {
    return 'يتطلب هذا الرمز طلباً بقيمة تزيد على $amount';
  }

  @override
  String couponDiscount(String code) {
    return 'خصم ($code)';
  }

  @override
  String couponApplied(String code) {
    return 'تمت إضافة الرمز $code إلى سلتك';
  }

  @override
  String get offersSee => 'العروض';

  @override
  String get offersTitle => 'العروض';

  @override
  String get offersSubtitle => 'رموز الخصم الحالية. أضفها إلى سلتك قبل الدفع.';

  @override
  String offerUntil(String date) {
    return 'حتى $date';
  }

  @override
  String get offerUse => 'استخدمه';

  @override
  String notifOfferTitle(String code) {
    return 'عرض: $code';
  }

  @override
  String get planTitle => 'خطة هذا الأسبوع';

  @override
  String get planEmpty =>
      'احصل على خطة يومية لهذه النبتة بحسب موعد ريّها وضوئها وملاحظاتك.';

  @override
  String get planMake => 'إعداد خطة الأسبوع';

  @override
  String get planRefresh => 'إعادة الإعداد';

  @override
  String get planLoading => 'جارٍ إعداد الخطة...';
}
