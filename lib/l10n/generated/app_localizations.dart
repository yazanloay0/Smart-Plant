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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
    Locale('en')
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'SmartPlant'**
  String get appName;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to SmartPlant'**
  String get welcomeTitle;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your smart companion for plant care'**
  String get welcomeSubtitle;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get getStarted;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get signUp;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @store.
  ///
  /// In en, this message translates to:
  /// **'Store'**
  String get store;

  /// No description provided for @aiDoctor.
  ///
  /// In en, this message translates to:
  /// **'AI Doctor'**
  String get aiDoctor;

  /// No description provided for @garden.
  ///
  /// In en, this message translates to:
  /// **'My Garden'**
  String get garden;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @arabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get arabic;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @changeLanguage.
  ///
  /// In en, this message translates to:
  /// **'Change Language'**
  String get changeLanguage;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @cart.
  ///
  /// In en, this message translates to:
  /// **'Shopping Cart'**
  String get cart;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get logout;

  /// No description provided for @moisture.
  ///
  /// In en, this message translates to:
  /// **'Moisture'**
  String get moisture;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @optimal.
  ///
  /// In en, this message translates to:
  /// **'Optimal'**
  String get optimal;

  /// No description provided for @refillSoon.
  ///
  /// In en, this message translates to:
  /// **'Refill soon'**
  String get refillSoon;

  /// No description provided for @luxUnit.
  ///
  /// In en, this message translates to:
  /// **'Lux'**
  String get luxUnit;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAccount;

  /// No description provided for @slide1Lead.
  ///
  /// In en, this message translates to:
  /// **'Enjoy your life with '**
  String get slide1Lead;

  /// No description provided for @slide1Accent.
  ///
  /// In en, this message translates to:
  /// **'Plants'**
  String get slide1Accent;

  /// No description provided for @slide1Moisture.
  ///
  /// In en, this message translates to:
  /// **'68% Optimal'**
  String get slide1Moisture;

  /// No description provided for @slide1Light.
  ///
  /// In en, this message translates to:
  /// **'1,850 Lux'**
  String get slide1Light;

  /// No description provided for @slide2Lead.
  ///
  /// In en, this message translates to:
  /// **'Never miss a '**
  String get slide2Lead;

  /// No description provided for @slide2Accent.
  ///
  /// In en, this message translates to:
  /// **'Watering'**
  String get slide2Accent;

  /// No description provided for @slide2Moisture.
  ///
  /// In en, this message translates to:
  /// **'31% Refill soon'**
  String get slide2Moisture;

  /// No description provided for @slide2Light.
  ///
  /// In en, this message translates to:
  /// **'920 Lux'**
  String get slide2Light;

  /// No description provided for @slide3Lead.
  ///
  /// In en, this message translates to:
  /// **'Fresh greens, '**
  String get slide3Lead;

  /// No description provided for @slide3Accent.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get slide3Accent;

  /// No description provided for @slide3Moisture.
  ///
  /// In en, this message translates to:
  /// **'74% Optimal'**
  String get slide3Moisture;

  /// No description provided for @slide3Light.
  ///
  /// In en, this message translates to:
  /// **'2,100 Lux'**
  String get slide3Light;

  /// No description provided for @letsGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Let\'s Get Started!'**
  String get letsGetStarted;

  /// No description provided for @emailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get emailAddress;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'name@example.com'**
  String get emailHint;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get passwordHint;

  /// No description provided for @rememberMe.
  ///
  /// In en, this message translates to:
  /// **'Remember me'**
  String get rememberMe;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword;

  /// No description provided for @connectingGreenhouse.
  ///
  /// In en, this message translates to:
  /// **'Connecting to Greenhouse...'**
  String get connectingGreenhouse;

  /// No description provided for @welcomeElena.
  ///
  /// In en, this message translates to:
  /// **'Welcome, Elena!'**
  String get welcomeElena;

  /// No description provided for @continueWithApple.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get continueWithApple;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @or.
  ///
  /// In en, this message translates to:
  /// **'OR'**
  String get or;

  /// No description provided for @dontHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get dontHaveAccount;

  /// No description provided for @forgotPasswordModule.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password'**
  String get forgotPasswordModule;

  /// No description provided for @appleSignInModule.
  ///
  /// In en, this message translates to:
  /// **'Apple Sign-In'**
  String get appleSignInModule;

  /// No description provided for @googleSignInModule.
  ///
  /// In en, this message translates to:
  /// **'Google Sign-In'**
  String get googleSignInModule;

  /// No description provided for @joinGreenSide.
  ///
  /// In en, this message translates to:
  /// **'Join the green side'**
  String get joinGreenSide;

  /// No description provided for @signUpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create your Smart Planet account and start growing today.'**
  String get signUpSubtitle;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @yourName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get yourName;

  /// No description provided for @createPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Create a password (8+ characters)'**
  String get createPasswordHint;

  /// No description provided for @weakPassword.
  ///
  /// In en, this message translates to:
  /// **'Weak'**
  String get weakPassword;

  /// No description provided for @goodPassword.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get goodPassword;

  /// No description provided for @strongPassword.
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get strongPassword;

  /// No description provided for @agreeToThe.
  ///
  /// In en, this message translates to:
  /// **'I agree to the '**
  String get agreeToThe;

  /// No description provided for @termsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsOfService;

  /// No description provided for @and.
  ///
  /// In en, this message translates to:
  /// **' and '**
  String get and;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @growingAccount.
  ///
  /// In en, this message translates to:
  /// **'Growing your account...'**
  String get growingAccount;

  /// No description provided for @termsModule.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsModule;

  /// No description provided for @privacyModule.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyModule;

  /// No description provided for @googleSignUpModule.
  ///
  /// In en, this message translates to:
  /// **'Google Sign-Up'**
  String get googleSignUpModule;

  /// No description provided for @appleSignUpModule.
  ///
  /// In en, this message translates to:
  /// **'Apple Sign-Up'**
  String get appleSignUpModule;

  /// No description provided for @yourPlantsHealthier.
  ///
  /// In en, this message translates to:
  /// **'Your plants, healthier.'**
  String get yourPlantsHealthier;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @shoppingCart.
  ///
  /// In en, this message translates to:
  /// **'Shopping cart'**
  String get shoppingCart;

  /// No description provided for @goodMorningElena.
  ///
  /// In en, this message translates to:
  /// **'Good morning,\nElena'**
  String get goodMorningElena;

  /// No description provided for @plantsHappyToday.
  ///
  /// In en, this message translates to:
  /// **'Let\'s keep your {count} plants happy and thriving today.'**
  String plantsHappyToday(int count);

  /// No description provided for @exposure.
  ///
  /// In en, this message translates to:
  /// **'Exposure'**
  String get exposure;

  /// No description provided for @roomTemp.
  ///
  /// In en, this message translates to:
  /// **'Room Temp'**
  String get roomTemp;

  /// No description provided for @todaysPlantCare.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Plant Care'**
  String get todaysPlantCare;

  /// No description provided for @needsWater.
  ///
  /// In en, this message translates to:
  /// **'Needs Water'**
  String get needsWater;

  /// No description provided for @fertilize.
  ///
  /// In en, this message translates to:
  /// **'Fertilize'**
  String get fertilize;

  /// No description provided for @taskCompleted.
  ///
  /// In en, this message translates to:
  /// **'Task completed'**
  String get taskCompleted;

  /// No description provided for @markTaskDone.
  ///
  /// In en, this message translates to:
  /// **'Mark task done'**
  String get markTaskDone;

  /// No description provided for @smartTelemetry.
  ///
  /// In en, this message translates to:
  /// **'Smart Telemetry'**
  String get smartTelemetry;

  /// No description provided for @accuracyLabel.
  ///
  /// In en, this message translates to:
  /// **'98% Accuracy'**
  String get accuracyLabel;

  /// No description provided for @plantFeelingSick.
  ///
  /// In en, this message translates to:
  /// **'Is your plant feeling sick or drooping?'**
  String get plantFeelingSick;

  /// No description provided for @aiDoctorDescription.
  ///
  /// In en, this message translates to:
  /// **'Scan leaves with AI camera to detect nutrient deficiency, pests, or watering issues in seconds.'**
  String get aiDoctorDescription;

  /// No description provided for @scanMyPlant.
  ///
  /// In en, this message translates to:
  /// **'Scan My Plant'**
  String get scanMyPlant;

  /// No description provided for @recommendedForHome.
  ///
  /// In en, this message translates to:
  /// **'Recommended For Your Home'**
  String get recommendedForHome;

  /// No description provided for @handpickedPlants.
  ///
  /// In en, this message translates to:
  /// **'Handpicked for your indoor microclimate'**
  String get handpickedPlants;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See All'**
  String get seeAll;

  /// No description provided for @brightLight.
  ///
  /// In en, this message translates to:
  /// **'Bright Light'**
  String get brightLight;

  /// No description provided for @petFriendly.
  ///
  /// In en, this message translates to:
  /// **'Pet Friendly'**
  String get petFriendly;

  /// No description provided for @patioReady.
  ///
  /// In en, this message translates to:
  /// **'Patio Ready'**
  String get patioReady;

  /// No description provided for @certifiedPros.
  ///
  /// In en, this message translates to:
  /// **'Certified Pros'**
  String get certifiedPros;

  /// No description provided for @professionalGardenCare.
  ///
  /// In en, this message translates to:
  /// **'Need professional garden care?'**
  String get professionalGardenCare;

  /// No description provided for @gardenServicesDescription.
  ///
  /// In en, this message translates to:
  /// **'Book local landscape designers, repotting specialists, and automatic irrigation technicians.'**
  String get gardenServicesDescription;

  /// No description provided for @exploreServices.
  ///
  /// In en, this message translates to:
  /// **'Explore Services'**
  String get exploreServices;

  /// No description provided for @seasonalTip.
  ///
  /// In en, this message translates to:
  /// **'SEASONAL TIP'**
  String get seasonalTip;

  /// No description provided for @springAwakening.
  ///
  /// In en, this message translates to:
  /// **'Spring Awakening'**
  String get springAwakening;

  /// No description provided for @seasonalTipDescription.
  ///
  /// In en, this message translates to:
  /// **'Time to inspect soil aeration and gradually increase watering schedules. New shoots absorb 25% more moisture this month!'**
  String get seasonalTipDescription;

  /// No description provided for @aiDiagnosisGuide.
  ///
  /// In en, this message translates to:
  /// **'AI diagnosis guide'**
  String get aiDiagnosisGuide;

  /// No description provided for @gardenServices.
  ///
  /// In en, this message translates to:
  /// **'Garden Services'**
  String get gardenServices;

  /// No description provided for @moduleComingSoon.
  ///
  /// In en, this message translates to:
  /// **'{module} will be available soon.'**
  String moduleComingSoon(String module);

  /// No description provided for @plantAddedToCart.
  ///
  /// In en, this message translates to:
  /// **'{plantName} added to your cart.'**
  String plantAddedToCart(String plantName);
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
      'that was used.');
}
