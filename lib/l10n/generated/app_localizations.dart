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
  /// **'SmartPlanet'**
  String get appName;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to SmartPlanet'**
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
  /// **'Welcome!'**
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
  /// **'Create your SmartPlanet account and start growing today.'**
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
  /// **'{count, plural, =0{Add your first plant and we will help you look after it.} =1{Let\'s keep your plant happy and thriving today.} other{Let\'s keep your {count} plants happy and thriving today.}}'**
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

  /// No description provided for @storeCuratedMarketplace.
  ///
  /// In en, this message translates to:
  /// **'FROM LOCAL NURSERIES'**
  String get storeCuratedMarketplace;

  /// No description provided for @storeFindYourPlant.
  ///
  /// In en, this message translates to:
  /// **'The store'**
  String get storeFindYourPlant;

  /// No description provided for @storeScanPlant.
  ///
  /// In en, this message translates to:
  /// **'Scan a plant'**
  String get storeScanPlant;

  /// No description provided for @storeScan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get storeScan;

  /// No description provided for @storePhotoTo3d.
  ///
  /// In en, this message translates to:
  /// **'Photo to 3D'**
  String get storePhotoTo3d;

  /// No description provided for @storeSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search plants, pots and care tools'**
  String get storeSearchHint;

  /// No description provided for @storeAdvancedFilters.
  ///
  /// In en, this message translates to:
  /// **'Advanced filters'**
  String get storeAdvancedFilters;

  /// No description provided for @storeRefinedFiltering.
  ///
  /// In en, this message translates to:
  /// **'Refined filtering'**
  String get storeRefinedFiltering;

  /// No description provided for @storeCuratedCollections.
  ///
  /// In en, this message translates to:
  /// **'Curated collections'**
  String get storeCuratedCollections;

  /// No description provided for @storeGridListView.
  ///
  /// In en, this message translates to:
  /// **'Grid / list view'**
  String get storeGridListView;

  /// No description provided for @storeCartCheckout.
  ///
  /// In en, this message translates to:
  /// **'Cart & checkout'**
  String get storeCartCheckout;

  /// No description provided for @storeSort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get storeSort;

  /// No description provided for @storePopularity.
  ///
  /// In en, this message translates to:
  /// **'Popularity'**
  String get storePopularity;

  /// No description provided for @storePrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get storePrice;

  /// No description provided for @storeAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get storeAll;

  /// No description provided for @storeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get storeLight;

  /// No description provided for @storeAny.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get storeAny;

  /// No description provided for @storeDifficulty.
  ///
  /// In en, this message translates to:
  /// **'Difficulty'**
  String get storeDifficulty;

  /// No description provided for @storeEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get storeEasy;

  /// No description provided for @storeLimitedOffer.
  ///
  /// In en, this message translates to:
  /// **'Olive season'**
  String get storeLimitedOffer;

  /// No description provided for @storeEndsSunday.
  ///
  /// In en, this message translates to:
  /// **'Until 31 December'**
  String get storeEndsSunday;

  /// No description provided for @storeSpringSale.
  ///
  /// In en, this message translates to:
  /// **'10% off every order'**
  String get storeSpringSale;

  /// No description provided for @storeSpringSaleBody.
  ///
  /// In en, this message translates to:
  /// **'Use code OLIVE10 at checkout. Works on plants, pots and care products.'**
  String get storeSpringSaleBody;

  /// No description provided for @storeOffPlanters.
  ///
  /// In en, this message translates to:
  /// **'CODE OLIVE10'**
  String get storeOffPlanters;

  /// No description provided for @storeShopCurated.
  ///
  /// In en, this message translates to:
  /// **'See all offers'**
  String get storeShopCurated;

  /// No description provided for @storeFeatured.
  ///
  /// In en, this message translates to:
  /// **'All products'**
  String get storeFeatured;

  /// No description provided for @storeGridView.
  ///
  /// In en, this message translates to:
  /// **'Grid view'**
  String get storeGridView;

  /// No description provided for @storeView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get storeView;

  /// No description provided for @storeEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing in this category yet'**
  String get storeEmptyTitle;

  /// No description provided for @storeEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Try another filter or clear the search.'**
  String get storeEmptyBody;

  /// No description provided for @storeViewInSpace.
  ///
  /// In en, this message translates to:
  /// **'View in your space'**
  String get storeViewInSpace;

  /// No description provided for @storeViewCart.
  ///
  /// In en, this message translates to:
  /// **'View Cart'**
  String get storeViewCart;

  /// No description provided for @catAllPlants.
  ///
  /// In en, this message translates to:
  /// **'All Plants'**
  String get catAllPlants;

  /// No description provided for @catIndoor.
  ///
  /// In en, this message translates to:
  /// **'Indoor'**
  String get catIndoor;

  /// No description provided for @catLowLight.
  ///
  /// In en, this message translates to:
  /// **'Low Light'**
  String get catLowLight;

  /// No description provided for @catPetFriendly.
  ///
  /// In en, this message translates to:
  /// **'Pet Friendly'**
  String get catPetFriendly;

  /// No description provided for @catAirPurifying.
  ///
  /// In en, this message translates to:
  /// **'Air Purifying'**
  String get catAirPurifying;

  /// No description provided for @catSucculents.
  ///
  /// In en, this message translates to:
  /// **'Succulents'**
  String get catSucculents;

  /// No description provided for @catOutdoor.
  ///
  /// In en, this message translates to:
  /// **'Outdoor'**
  String get catOutdoor;

  /// No description provided for @catCeramics.
  ///
  /// In en, this message translates to:
  /// **'Ceramics'**
  String get catCeramics;

  /// No description provided for @badgeBestSeller.
  ///
  /// In en, this message translates to:
  /// **'Best Seller'**
  String get badgeBestSeller;

  /// No description provided for @badgeStatement.
  ///
  /// In en, this message translates to:
  /// **'Statement'**
  String get badgeStatement;

  /// No description provided for @badgeEasyCare.
  ///
  /// In en, this message translates to:
  /// **'Easy Care'**
  String get badgeEasyCare;

  /// No description provided for @badgeLowWater.
  ///
  /// In en, this message translates to:
  /// **'Low Water'**
  String get badgeLowWater;

  /// No description provided for @badgeCompact.
  ///
  /// In en, this message translates to:
  /// **'Compact'**
  String get badgeCompact;

  /// No description provided for @badgeOrganic.
  ///
  /// In en, this message translates to:
  /// **'Organic'**
  String get badgeOrganic;

  /// No description provided for @badgeArtisan.
  ///
  /// In en, this message translates to:
  /// **'Artisan'**
  String get badgeArtisan;

  /// No description provided for @storeCartCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item in cart} other{{count} items in cart}}'**
  String storeCartCount(int count);

  /// No description provided for @storeCartTotal.
  ///
  /// In en, this message translates to:
  /// **'{total} total'**
  String storeCartTotal(String total);

  /// No description provided for @storeModuleStub.
  ///
  /// In en, this message translates to:
  /// **'{module} ships with its own feature module.'**
  String storeModuleStub(String module);

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'My Profile'**
  String get profileTitle;

  /// No description provided for @profileEyebrow.
  ///
  /// In en, this message translates to:
  /// **'YOUR ACCOUNT'**
  String get profileEyebrow;

  /// No description provided for @profileName.
  ///
  /// In en, this message translates to:
  /// **'Your Name'**
  String get profileName;

  /// No description provided for @profileEmail.
  ///
  /// In en, this message translates to:
  /// **'your.email@example.com'**
  String get profileEmail;

  /// No description provided for @profileEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get profileEdit;

  /// No description provided for @profilePlants.
  ///
  /// In en, this message translates to:
  /// **'Plants'**
  String get profilePlants;

  /// No description provided for @profileOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get profileOrders;

  /// No description provided for @profileFavorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get profileFavorites;

  /// No description provided for @profileMyAccount.
  ///
  /// In en, this message translates to:
  /// **'My Account'**
  String get profileMyAccount;

  /// No description provided for @profileGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get profileGeneral;

  /// No description provided for @profileMyOrders.
  ///
  /// In en, this message translates to:
  /// **'My Orders'**
  String get profileMyOrders;

  /// No description provided for @profileMyOrdersSub.
  ///
  /// In en, this message translates to:
  /// **'Track your orders'**
  String get profileMyOrdersSub;

  /// No description provided for @profileMyFavorites.
  ///
  /// In en, this message translates to:
  /// **'My Favorites'**
  String get profileMyFavorites;

  /// No description provided for @profileMyFavoritesSub.
  ///
  /// In en, this message translates to:
  /// **'Your favorite plants'**
  String get profileMyFavoritesSub;

  /// No description provided for @profileMyAddresses.
  ///
  /// In en, this message translates to:
  /// **'My Addresses'**
  String get profileMyAddresses;

  /// No description provided for @profileMyAddressesSub.
  ///
  /// In en, this message translates to:
  /// **'Manage delivery addresses'**
  String get profileMyAddressesSub;

  /// No description provided for @profilePlantCare.
  ///
  /// In en, this message translates to:
  /// **'Plant Care'**
  String get profilePlantCare;

  /// No description provided for @profilePlantCareSub.
  ///
  /// In en, this message translates to:
  /// **'Manage your plants'**
  String get profilePlantCareSub;

  /// No description provided for @profileSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get profileSettings;

  /// No description provided for @profileSettingsSub.
  ///
  /// In en, this message translates to:
  /// **'App preferences'**
  String get profileSettingsSub;

  /// No description provided for @profileHelp.
  ///
  /// In en, this message translates to:
  /// **'Help & Support'**
  String get profileHelp;

  /// No description provided for @profileHelpSub.
  ///
  /// In en, this message translates to:
  /// **'Get assistance'**
  String get profileHelpSub;

  /// No description provided for @profileLogout.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get profileLogout;

  /// No description provided for @profileLogoutSub.
  ///
  /// In en, this message translates to:
  /// **'Sign out of your account'**
  String get profileLogoutSub;

  /// No description provided for @helpHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'How can we help you?'**
  String get helpHeroTitle;

  /// No description provided for @helpHeroBody.
  ///
  /// In en, this message translates to:
  /// **'Find answers and learn how to get the best experience with SmartPlanet.'**
  String get helpHeroBody;

  /// No description provided for @helpFaq.
  ///
  /// In en, this message translates to:
  /// **'Frequently Asked Questions'**
  String get helpFaq;

  /// No description provided for @helpQ1.
  ///
  /// In en, this message translates to:
  /// **'How do I diagnose a plant disease?'**
  String get helpQ1;

  /// No description provided for @helpA1.
  ///
  /// In en, this message translates to:
  /// **'Open AI Plant Doctor, choose a clear photo of your plant, and tap Analyze Plant. The app will show possible conditions and care recommendations.'**
  String get helpA1;

  /// No description provided for @helpQ2.
  ///
  /// In en, this message translates to:
  /// **'How accurate is the AI diagnosis?'**
  String get helpQ2;

  /// No description provided for @helpA2.
  ///
  /// In en, this message translates to:
  /// **'AI results are estimates based on the submitted image. Results may not always be correct, so check the plant carefully and consult a plant specialist if the problem persists.'**
  String get helpA2;

  /// No description provided for @helpQ3.
  ///
  /// In en, this message translates to:
  /// **'How can I find a product?'**
  String get helpQ3;

  /// No description provided for @helpA3.
  ///
  /// In en, this message translates to:
  /// **'Open the store and browse product categories, or use search to find plants and gardening supplies.'**
  String get helpA3;

  /// No description provided for @helpQ4.
  ///
  /// In en, this message translates to:
  /// **'How do I place an order?'**
  String get helpQ4;

  /// No description provided for @helpA4.
  ///
  /// In en, this message translates to:
  /// **'Add your chosen products to the cart and follow the checkout steps when ordering is available.'**
  String get helpA4;

  /// No description provided for @helpQ5.
  ///
  /// In en, this message translates to:
  /// **'How can I take a better plant photo?'**
  String get helpQ5;

  /// No description provided for @helpA5.
  ///
  /// In en, this message translates to:
  /// **'Use good lighting, keep the affected leaves in focus, and avoid blurry or very dark photos.'**
  String get helpA5;

  /// No description provided for @helpMore.
  ///
  /// In en, this message translates to:
  /// **'Need More Help?'**
  String get helpMore;

  /// No description provided for @helpOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders & Delivery'**
  String get helpOrders;

  /// No description provided for @helpOrdersSub.
  ///
  /// In en, this message translates to:
  /// **'Help with purchases and delivery'**
  String get helpOrdersSub;

  /// No description provided for @helpOrdersBody.
  ///
  /// In en, this message translates to:
  /// **'For order or delivery questions, please contact the SmartPlanet support team when support contact details are available.'**
  String get helpOrdersBody;

  /// No description provided for @helpDoctor.
  ///
  /// In en, this message translates to:
  /// **'AI Plant Doctor'**
  String get helpDoctor;

  /// No description provided for @helpDoctorSub.
  ///
  /// In en, this message translates to:
  /// **'Help with plant analysis'**
  String get helpDoctorSub;

  /// No description provided for @helpDoctorBody.
  ///
  /// In en, this message translates to:
  /// **'Choose a clear image of the plant and wait for the analysis to finish. AI results are suggestions, not guaranteed diagnoses.'**
  String get helpDoctorBody;

  /// No description provided for @helpReport.
  ///
  /// In en, this message translates to:
  /// **'Report a Problem'**
  String get helpReport;

  /// No description provided for @helpReportSub.
  ///
  /// In en, this message translates to:
  /// **'Troubleshoot app issues'**
  String get helpReportSub;

  /// No description provided for @helpReportBody.
  ///
  /// In en, this message translates to:
  /// **'If a feature is not working, try again with a stable internet connection. For AI analysis, the backend service must also be running.'**
  String get helpReportBody;

  /// No description provided for @helpTagline.
  ///
  /// In en, this message translates to:
  /// **'Helping you care for your plants.'**
  String get helpTagline;

  /// No description provided for @gotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get gotIt;

  /// No description provided for @gardenEyebrow.
  ///
  /// In en, this message translates to:
  /// **'MY GARDEN'**
  String get gardenEyebrow;

  /// No description provided for @gardenTitle.
  ///
  /// In en, this message translates to:
  /// **'My garden'**
  String get gardenTitle;

  /// No description provided for @gardenSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Watering times and each plant\'s history.'**
  String get gardenSubtitle;

  /// No description provided for @gardenHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Growing something beautiful?'**
  String get gardenHeroTitle;

  /// No description provided for @gardenHeroCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Your garden is empty for now.} =1{You have 1 plant in your garden.} other{You have {count} plants in your garden.}}'**
  String gardenHeroCount(int count);

  /// No description provided for @gardenHeroTip.
  ///
  /// In en, this message translates to:
  /// **'A little care goes a long way.'**
  String get gardenHeroTip;

  /// No description provided for @gardenAddPlant.
  ///
  /// In en, this message translates to:
  /// **'Add plant'**
  String get gardenAddPlant;

  /// No description provided for @gardenMyPlants.
  ///
  /// In en, this message translates to:
  /// **'My plants'**
  String get gardenMyPlants;

  /// No description provided for @gardenPlantsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 plant} other{{count} plants}}'**
  String gardenPlantsCount(int count);

  /// No description provided for @gardenEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your garden is waiting!'**
  String get gardenEmptyTitle;

  /// No description provided for @gardenEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add your first plant and start growing.'**
  String get gardenEmptyBody;

  /// No description provided for @gardenAddFirst.
  ///
  /// In en, this message translates to:
  /// **'Add your first plant'**
  String get gardenAddFirst;

  /// No description provided for @gardenAddDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a new plant'**
  String get gardenAddDialogTitle;

  /// No description provided for @gardenPlantName.
  ///
  /// In en, this message translates to:
  /// **'Plant name'**
  String get gardenPlantName;

  /// No description provided for @gardenPlantNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. My Rose'**
  String get gardenPlantNameHint;

  /// No description provided for @gardenPlantType.
  ///
  /// In en, this message translates to:
  /// **'Plant type'**
  String get gardenPlantType;

  /// No description provided for @gardenPlantTypeHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Rose'**
  String get gardenPlantTypeHint;

  /// No description provided for @gardenAdded.
  ///
  /// In en, this message translates to:
  /// **'Plant added successfully'**
  String get gardenAdded;

  /// No description provided for @gardenRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove plant?'**
  String get gardenRemoveTitle;

  /// No description provided for @gardenRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'Do you want to remove {name} from your garden?'**
  String gardenRemoveBody(String name);

  /// No description provided for @gardenRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get gardenRemove;

  /// No description provided for @gardenRemovePlant.
  ///
  /// In en, this message translates to:
  /// **'Remove plant'**
  String get gardenRemovePlant;

  /// No description provided for @gardenRemoved.
  ///
  /// In en, this message translates to:
  /// **'{name} removed from your garden'**
  String gardenRemoved(String name);

  /// No description provided for @gardenPlantOptions.
  ///
  /// In en, this message translates to:
  /// **'Plant options'**
  String get gardenPlantOptions;

  /// No description provided for @gardenMyPlant.
  ///
  /// In en, this message translates to:
  /// **'My plant'**
  String get gardenMyPlant;

  /// No description provided for @gardenWaterIn.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Water today} =1{Water tomorrow} other{Water in {days} days}}'**
  String gardenWaterIn(int days);

  /// No description provided for @gardenWaterUnset.
  ///
  /// In en, this message translates to:
  /// **'Set watering schedule'**
  String get gardenWaterUnset;

  /// No description provided for @gardenLightIndirect.
  ///
  /// In en, this message translates to:
  /// **'Indirect light'**
  String get gardenLightIndirect;

  /// No description provided for @gardenLightLowBright.
  ///
  /// In en, this message translates to:
  /// **'Low to bright light'**
  String get gardenLightLowBright;

  /// No description provided for @gardenLightMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium light'**
  String get gardenLightMedium;

  /// No description provided for @gardenLightUnknown.
  ///
  /// In en, this message translates to:
  /// **'Add light requirements'**
  String get gardenLightUnknown;

  /// No description provided for @doctorPlantDoctor.
  ///
  /// In en, this message translates to:
  /// **'Plant Doctor'**
  String get doctorPlantDoctor;

  /// No description provided for @doctorAiAssistant.
  ///
  /// In en, this message translates to:
  /// **'AI Assistant'**
  String get doctorAiAssistant;

  /// No description provided for @doctorAttachPhoto.
  ///
  /// In en, this message translates to:
  /// **'Attach a plant photo'**
  String get doctorAttachPhoto;

  /// No description provided for @doctorAddPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add a plant photo'**
  String get doctorAddPhoto;

  /// No description provided for @doctorTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get doctorTakePhoto;

  /// No description provided for @doctorTakePhotoSub.
  ///
  /// In en, this message translates to:
  /// **'Capture a plant or leaf'**
  String get doctorTakePhotoSub;

  /// No description provided for @doctorGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get doctorGallery;

  /// No description provided for @doctorGallerySub.
  ///
  /// In en, this message translates to:
  /// **'Select a photo from your device'**
  String get doctorGallerySub;

  /// No description provided for @doctorEyebrow.
  ///
  /// In en, this message translates to:
  /// **'PLANT DOCTOR'**
  String get doctorEyebrow;

  /// No description provided for @doctorHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Photograph a leaf and we\'ll tell you what\'s wrong.'**
  String get doctorHeroTitle;

  /// No description provided for @doctorHeroBody.
  ///
  /// In en, this message translates to:
  /// **'Or ask about watering, light and soil.'**
  String get doctorHeroBody;

  /// No description provided for @doctorAnalyzePhoto.
  ///
  /// In en, this message translates to:
  /// **'Analyze a plant photo'**
  String get doctorAnalyzePhoto;

  /// No description provided for @doctorHowHelp.
  ///
  /// In en, this message translates to:
  /// **'How can I help?'**
  String get doctorHowHelp;

  /// No description provided for @doctorChooseTopic.
  ///
  /// In en, this message translates to:
  /// **'Choose a topic to get started'**
  String get doctorChooseTopic;

  /// No description provided for @doctorCheckProblem.
  ///
  /// In en, this message translates to:
  /// **'Check a plant problem'**
  String get doctorCheckProblem;

  /// No description provided for @doctorCheckProblemSub.
  ///
  /// In en, this message translates to:
  /// **'Help identify possible leaf diseases'**
  String get doctorCheckProblemSub;

  /// No description provided for @doctorWatering.
  ///
  /// In en, this message translates to:
  /// **'Watering advice'**
  String get doctorWatering;

  /// No description provided for @doctorWateringSub.
  ///
  /// In en, this message translates to:
  /// **'Ask how often to water your plants'**
  String get doctorWateringSub;

  /// No description provided for @doctorWateringQ.
  ///
  /// In en, this message translates to:
  /// **'How often should I water my plants?'**
  String get doctorWateringQ;

  /// No description provided for @doctorLight.
  ///
  /// In en, this message translates to:
  /// **'Light and placement'**
  String get doctorLight;

  /// No description provided for @doctorLightSub.
  ///
  /// In en, this message translates to:
  /// **'Find the right light for your plant'**
  String get doctorLightSub;

  /// No description provided for @doctorLightQ.
  ///
  /// In en, this message translates to:
  /// **'How can I choose the right light for my plant?'**
  String get doctorLightQ;

  /// No description provided for @doctorDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'AI suggestions are estimates. Check important plant health decisions against reliable gardening advice.'**
  String get doctorDisclaimer;

  /// No description provided for @doctorChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking your plant...'**
  String get doctorChecking;

  /// No description provided for @doctorSending.
  ///
  /// In en, this message translates to:
  /// **'Sending your message...'**
  String get doctorSending;

  /// No description provided for @doctorPhotoAttached.
  ///
  /// In en, this message translates to:
  /// **'Photo attached'**
  String get doctorPhotoAttached;

  /// No description provided for @doctorRemovePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get doctorRemovePhoto;

  /// No description provided for @doctorAskHint.
  ///
  /// In en, this message translates to:
  /// **'Ask about your plant...'**
  String get doctorAskHint;

  /// No description provided for @doctorFooter.
  ///
  /// In en, this message translates to:
  /// **'SmartPlanet | AI-powered plant care'**
  String get doctorFooter;

  /// No description provided for @doctorSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get doctorSend;

  /// No description provided for @storeItemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String storeItemsCount(int count);

  /// No description provided for @lightLow.
  ///
  /// In en, this message translates to:
  /// **'Low light'**
  String get lightLow;

  /// No description provided for @lightBright.
  ///
  /// In en, this message translates to:
  /// **'Bright light'**
  String get lightBright;

  /// No description provided for @difficultyEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get difficultyEasy;

  /// No description provided for @difficultyModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderate'**
  String get difficultyModerate;

  /// No description provided for @difficultyExpert.
  ///
  /// In en, this message translates to:
  /// **'Needs experience'**
  String get difficultyExpert;

  /// No description provided for @badgeBrightLight.
  ///
  /// In en, this message translates to:
  /// **'Bright Light'**
  String get badgeBrightLight;

  /// No description provided for @badgePetFriendly.
  ///
  /// In en, this message translates to:
  /// **'Pet Friendly'**
  String get badgePetFriendly;

  /// No description provided for @badgePatioReady.
  ///
  /// In en, this message translates to:
  /// **'Patio Ready'**
  String get badgePatioReady;

  /// No description provided for @cartTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Cart'**
  String get cartTitle;

  /// No description provided for @cartEyebrow.
  ///
  /// In en, this message translates to:
  /// **'SHOPPING BAG'**
  String get cartEyebrow;

  /// No description provided for @cartEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your cart is empty'**
  String get cartEmptyTitle;

  /// No description provided for @cartEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Browse the store and add the plants you love.'**
  String get cartEmptyBody;

  /// No description provided for @cartBrowse.
  ///
  /// In en, this message translates to:
  /// **'Browse the store'**
  String get cartBrowse;

  /// No description provided for @cartSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get cartSubtotal;

  /// No description provided for @cartDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get cartDelivery;

  /// No description provided for @cartFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get cartFree;

  /// No description provided for @cartTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get cartTotal;

  /// No description provided for @cartFreeDeliveryHint.
  ///
  /// In en, this message translates to:
  /// **'Add {amount} more for free delivery'**
  String cartFreeDeliveryHint(String amount);

  /// No description provided for @cartFreeDeliveryReached.
  ///
  /// In en, this message translates to:
  /// **'You get free delivery!'**
  String get cartFreeDeliveryReached;

  /// No description provided for @cartCheckout.
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get cartCheckout;

  /// No description provided for @cartRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get cartRemove;

  /// No description provided for @cartRemoved.
  ///
  /// In en, this message translates to:
  /// **'{name} removed from your cart'**
  String cartRemoved(String name);

  /// No description provided for @cartSummary.
  ///
  /// In en, this message translates to:
  /// **'Order summary'**
  String get cartSummary;

  /// No description provided for @checkoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get checkoutTitle;

  /// No description provided for @checkoutEyebrow.
  ///
  /// In en, this message translates to:
  /// **'ALMOST THERE'**
  String get checkoutEyebrow;

  /// No description provided for @checkoutAddress.
  ///
  /// In en, this message translates to:
  /// **'Delivery address'**
  String get checkoutAddress;

  /// No description provided for @checkoutAddAddress.
  ///
  /// In en, this message translates to:
  /// **'Add an address'**
  String get checkoutAddAddress;

  /// No description provided for @checkoutChange.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get checkoutChange;

  /// No description provided for @checkoutPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get checkoutPayment;

  /// No description provided for @payCash.
  ///
  /// In en, this message translates to:
  /// **'Cash on delivery'**
  String get payCash;

  /// No description provided for @payCashSub.
  ///
  /// In en, this message translates to:
  /// **'Pay the courier when your plants arrive'**
  String get payCashSub;

  /// No description provided for @payCard.
  ///
  /// In en, this message translates to:
  /// **'Card on delivery'**
  String get payCard;

  /// No description provided for @payCardSub.
  ///
  /// In en, this message translates to:
  /// **'The courier brings a card machine'**
  String get payCardSub;

  /// No description provided for @checkoutItems.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get checkoutItems;

  /// No description provided for @checkoutPlace.
  ///
  /// In en, this message translates to:
  /// **'Place order'**
  String get checkoutPlace;

  /// No description provided for @checkoutNeedAddress.
  ///
  /// In en, this message translates to:
  /// **'Add a delivery address first'**
  String get checkoutNeedAddress;

  /// No description provided for @orderPlacedTitle.
  ///
  /// In en, this message translates to:
  /// **'Order placed!'**
  String get orderPlacedTitle;

  /// No description provided for @orderPlacedBody.
  ///
  /// In en, this message translates to:
  /// **'Order {id} is being prepared. We will let you know when it ships.'**
  String orderPlacedBody(String id);

  /// No description provided for @orderPlacedView.
  ///
  /// In en, this message translates to:
  /// **'View my orders'**
  String get orderPlacedView;

  /// No description provided for @orderPlacedContinue.
  ///
  /// In en, this message translates to:
  /// **'Keep shopping'**
  String get orderPlacedContinue;

  /// No description provided for @productCare.
  ///
  /// In en, this message translates to:
  /// **'Care guide'**
  String get productCare;

  /// No description provided for @productLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get productLight;

  /// No description provided for @productWater.
  ///
  /// In en, this message translates to:
  /// **'Watering'**
  String get productWater;

  /// No description provided for @productWaterEvery.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Every day} other{Every {days} days}}'**
  String productWaterEvery(int days);

  /// No description provided for @productDifficulty.
  ///
  /// In en, this message translates to:
  /// **'Care level'**
  String get productDifficulty;

  /// No description provided for @productPets.
  ///
  /// In en, this message translates to:
  /// **'Pets'**
  String get productPets;

  /// No description provided for @productPetSafe.
  ///
  /// In en, this message translates to:
  /// **'Safe'**
  String get productPetSafe;

  /// No description provided for @productPetToxic.
  ///
  /// In en, this message translates to:
  /// **'Keep away'**
  String get productPetToxic;

  /// No description provided for @productAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get productAbout;

  /// No description provided for @productAddToCart.
  ///
  /// In en, this message translates to:
  /// **'Add to cart'**
  String get productAddToCart;

  /// No description provided for @productAdded.
  ///
  /// In en, this message translates to:
  /// **'{name} added to your cart'**
  String productAdded(String name);

  /// No description provided for @productViewInSpace.
  ///
  /// In en, this message translates to:
  /// **'View in your space'**
  String get productViewInSpace;

  /// No description provided for @productReviews.
  ///
  /// In en, this message translates to:
  /// **'{count} reviews'**
  String productReviews(int count);

  /// No description provided for @productNotFound.
  ///
  /// In en, this message translates to:
  /// **'This product is no longer available.'**
  String get productNotFound;

  /// No description provided for @productYouMayLike.
  ///
  /// In en, this message translates to:
  /// **'You may also like'**
  String get productYouMayLike;

  /// No description provided for @productInCart.
  ///
  /// In en, this message translates to:
  /// **'{count} in cart'**
  String productInCart(int count);

  /// No description provided for @ordersTitle.
  ///
  /// In en, this message translates to:
  /// **'My Orders'**
  String get ordersTitle;

  /// No description provided for @ordersEyebrow.
  ///
  /// In en, this message translates to:
  /// **'ORDER HISTORY'**
  String get ordersEyebrow;

  /// No description provided for @ordersEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No orders yet'**
  String get ordersEmptyTitle;

  /// No description provided for @ordersEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Your orders will show up here.'**
  String get ordersEmptyBody;

  /// No description provided for @orderNumber.
  ///
  /// In en, this message translates to:
  /// **'Order {id}'**
  String orderNumber(String id);

  /// No description provided for @orderItemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String orderItemsCount(int count);

  /// No description provided for @statusProcessing.
  ///
  /// In en, this message translates to:
  /// **'Preparing'**
  String get statusProcessing;

  /// No description provided for @statusShipped.
  ///
  /// In en, this message translates to:
  /// **'On the way'**
  String get statusShipped;

  /// No description provided for @statusDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get statusDelivered;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @orderCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel order'**
  String get orderCancel;

  /// No description provided for @orderCancelled.
  ///
  /// In en, this message translates to:
  /// **'Order {id} was cancelled'**
  String orderCancelled(String id);

  /// No description provided for @orderReorder.
  ///
  /// In en, this message translates to:
  /// **'Order again'**
  String get orderReorder;

  /// No description provided for @orderReordered.
  ///
  /// In en, this message translates to:
  /// **'Items added to your cart'**
  String get orderReordered;

  /// No description provided for @orderPlacedOn.
  ///
  /// In en, this message translates to:
  /// **'Placed on {date}'**
  String orderPlacedOn(String date);

  /// No description provided for @orderTrackPlaced.
  ///
  /// In en, this message translates to:
  /// **'Placed'**
  String get orderTrackPlaced;

  /// No description provided for @favoritesTitle.
  ///
  /// In en, this message translates to:
  /// **'My Favorites'**
  String get favoritesTitle;

  /// No description provided for @favoritesEyebrow.
  ///
  /// In en, this message translates to:
  /// **'SAVED FOR LATER'**
  String get favoritesEyebrow;

  /// No description provided for @favoritesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No favorites yet'**
  String get favoritesEmptyTitle;

  /// No description provided for @favoritesEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Tap the heart on any plant to save it here.'**
  String get favoritesEmptyBody;

  /// No description provided for @favoritesRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get favoritesRemove;

  /// No description provided for @addressesTitle.
  ///
  /// In en, this message translates to:
  /// **'My Addresses'**
  String get addressesTitle;

  /// No description provided for @addressesEyebrow.
  ///
  /// In en, this message translates to:
  /// **'DELIVERY'**
  String get addressesEyebrow;

  /// No description provided for @addressesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No addresses yet'**
  String get addressesEmptyTitle;

  /// No description provided for @addressesEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add where we should deliver your plants.'**
  String get addressesEmptyBody;

  /// No description provided for @addressAdd.
  ///
  /// In en, this message translates to:
  /// **'Add address'**
  String get addressAdd;

  /// No description provided for @addressDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get addressDefault;

  /// No description provided for @addressMakeDefault.
  ///
  /// In en, this message translates to:
  /// **'Make default'**
  String get addressMakeDefault;

  /// No description provided for @addressDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get addressDelete;

  /// No description provided for @addressLabel.
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get addressLabel;

  /// No description provided for @addressLabelHint.
  ///
  /// In en, this message translates to:
  /// **'Home, Work...'**
  String get addressLabelHint;

  /// No description provided for @addressCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get addressCity;

  /// No description provided for @addressCityHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Nablus'**
  String get addressCityHint;

  /// No description provided for @addressStreet.
  ///
  /// In en, this message translates to:
  /// **'Street and building'**
  String get addressStreet;

  /// No description provided for @addressStreetHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Rafidia St. 14'**
  String get addressStreetHint;

  /// No description provided for @addressPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get addressPhone;

  /// No description provided for @addressSave.
  ///
  /// In en, this message translates to:
  /// **'Save address'**
  String get addressSave;

  /// No description provided for @addressSaved.
  ///
  /// In en, this message translates to:
  /// **'Address saved'**
  String get addressSaved;

  /// No description provided for @addressFillAll.
  ///
  /// In en, this message translates to:
  /// **'Please fill in every field'**
  String get addressFillAll;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsEyebrow.
  ///
  /// In en, this message translates to:
  /// **'PREFERENCES'**
  String get settingsEyebrow;

  /// No description provided for @settingsNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// No description provided for @settingsWatering.
  ///
  /// In en, this message translates to:
  /// **'Watering reminders'**
  String get settingsWatering;

  /// No description provided for @settingsWateringSub.
  ///
  /// In en, this message translates to:
  /// **'Remind me when a plant needs water'**
  String get settingsWateringSub;

  /// No description provided for @settingsOrders.
  ///
  /// In en, this message translates to:
  /// **'Order updates'**
  String get settingsOrders;

  /// No description provided for @settingsOrdersSub.
  ///
  /// In en, this message translates to:
  /// **'When an order ships or arrives'**
  String get settingsOrdersSub;

  /// No description provided for @settingsOffers.
  ///
  /// In en, this message translates to:
  /// **'Offers and news'**
  String get settingsOffers;

  /// No description provided for @settingsOffersSub.
  ///
  /// In en, this message translates to:
  /// **'Seasonal sales and new plants'**
  String get settingsOffersSub;

  /// No description provided for @settingsUnits.
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get settingsUnits;

  /// No description provided for @settingsTemperature.
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get settingsTemperature;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String settingsVersion(String version);

  /// No description provided for @editProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfileTitle;

  /// No description provided for @editProfileName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get editProfileName;

  /// No description provided for @editProfileEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get editProfileEmail;

  /// No description provided for @editProfilePhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get editProfilePhone;

  /// No description provided for @editProfileCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get editProfileCity;

  /// No description provided for @editProfileSave.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get editProfileSave;

  /// No description provided for @editProfileSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile updated'**
  String get editProfileSaved;

  /// No description provided for @editProfileNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name can\'t be empty'**
  String get editProfileNameRequired;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsEyebrow.
  ///
  /// In en, this message translates to:
  /// **'WHAT\'S NEW'**
  String get notificationsEyebrow;

  /// No description provided for @notificationsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re all caught up'**
  String get notificationsEmptyTitle;

  /// No description provided for @notificationsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Watering reminders and order updates will appear here.'**
  String get notificationsEmptyBody;

  /// No description provided for @notifWaterTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} is thirsty'**
  String notifWaterTitle(String name);

  /// No description provided for @notifWaterBody.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Water it today.} =1{It was due yesterday.} other{It was due {days} days ago.}}'**
  String notifWaterBody(int days);

  /// No description provided for @notifWaterSoonTitle.
  ///
  /// In en, this message translates to:
  /// **'Water {name} tomorrow'**
  String notifWaterSoonTitle(String name);

  /// No description provided for @notifWaterSoonBody.
  ///
  /// In en, this message translates to:
  /// **'Get the watering can ready.'**
  String get notifWaterSoonBody;

  /// No description provided for @notifOrderTitle.
  ///
  /// In en, this message translates to:
  /// **'Order {id}'**
  String notifOrderTitle(String id);

  /// No description provided for @notifTipTitle.
  ///
  /// In en, this message translates to:
  /// **'This month in the garden'**
  String get notifTipTitle;

  /// No description provided for @notifMarkRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get notifMarkRead;

  /// No description provided for @notifWaterNow.
  ///
  /// In en, this message translates to:
  /// **'Watered'**
  String get notifWaterNow;

  /// No description provided for @plantWaterNow.
  ///
  /// In en, this message translates to:
  /// **'I watered it'**
  String get plantWaterNow;

  /// No description provided for @plantWatered.
  ///
  /// In en, this message translates to:
  /// **'{name} watered. Next time in {days, plural, =1{1 day} other{{days} days}}.'**
  String plantWatered(String name, int days);

  /// No description provided for @plantSchedule.
  ///
  /// In en, this message translates to:
  /// **'Watering schedule'**
  String get plantSchedule;

  /// No description provided for @plantLastWatered.
  ///
  /// In en, this message translates to:
  /// **'Last watered'**
  String get plantLastWatered;

  /// No description provided for @plantNever.
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get plantNever;

  /// No description provided for @plantNext.
  ///
  /// In en, this message translates to:
  /// **'Next watering'**
  String get plantNext;

  /// No description provided for @plantOverdue.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day late} other{{days} days late}}'**
  String plantOverdue(int days);

  /// No description provided for @plantToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get plantToday;

  /// No description provided for @plantTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get plantTomorrow;

  /// No description provided for @plantInDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Tomorrow} other{In {days} days}}'**
  String plantInDays(int days);

  /// No description provided for @plantEvery.
  ///
  /// In en, this message translates to:
  /// **'Water every'**
  String get plantEvery;

  /// No description provided for @plantDays.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get plantDays;

  /// No description provided for @plantHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get plantHistory;

  /// No description provided for @plantHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing logged yet.'**
  String get plantHistoryEmpty;

  /// No description provided for @plantEventWatered.
  ///
  /// In en, this message translates to:
  /// **'Watered'**
  String get plantEventWatered;

  /// No description provided for @plantEventDiagnosis.
  ///
  /// In en, this message translates to:
  /// **'AI check-up'**
  String get plantEventDiagnosis;

  /// No description provided for @plantEventNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get plantEventNote;

  /// No description provided for @plantAddNote.
  ///
  /// In en, this message translates to:
  /// **'Add note'**
  String get plantAddNote;

  /// No description provided for @plantNoteHint.
  ///
  /// In en, this message translates to:
  /// **'New leaf, repotted, moved to the window...'**
  String get plantNoteHint;

  /// No description provided for @plantCheckWithDoctor.
  ///
  /// In en, this message translates to:
  /// **'Check with AI doctor'**
  String get plantCheckWithDoctor;

  /// No description provided for @plantNotFound.
  ///
  /// In en, this message translates to:
  /// **'This plant is no longer in your garden.'**
  String get plantNotFound;

  /// No description provided for @plantDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get plantDetails;

  /// No description provided for @gardenDueToday.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 plant needs water today} other{{count} plants need water today}}'**
  String gardenDueToday(int count);

  /// No description provided for @gardenAllWatered.
  ///
  /// In en, this message translates to:
  /// **'Everything is watered'**
  String get gardenAllWatered;

  /// No description provided for @gardenWaterEvery.
  ///
  /// In en, this message translates to:
  /// **'Water every (days)'**
  String get gardenWaterEvery;

  /// No description provided for @localTitle.
  ///
  /// In en, this message translates to:
  /// **'Plants of Our Land'**
  String get localTitle;

  /// No description provided for @localEyebrow.
  ///
  /// In en, this message translates to:
  /// **'FROM PALESTINE'**
  String get localEyebrow;

  /// No description provided for @localSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Plants that grow in our hills, gardens and kitchens, and how to grow them at home.'**
  String get localSubtitle;

  /// No description provided for @localSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get localSeeAll;

  /// No description provided for @localUses.
  ///
  /// In en, this message translates to:
  /// **'Uses'**
  String get localUses;

  /// No description provided for @localHowToGrow.
  ///
  /// In en, this message translates to:
  /// **'How to grow'**
  String get localHowToGrow;

  /// No description provided for @localPlantSeason.
  ///
  /// In en, this message translates to:
  /// **'Best time to plant'**
  String get localPlantSeason;

  /// No description provided for @localAddToGarden.
  ///
  /// In en, this message translates to:
  /// **'Add to my garden'**
  String get localAddToGarden;

  /// No description provided for @localAdded.
  ///
  /// In en, this message translates to:
  /// **'{name} added to your garden'**
  String localAdded(String name);

  /// No description provided for @localBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy in store'**
  String get localBuy;

  /// No description provided for @seasonTitle.
  ///
  /// In en, this message translates to:
  /// **'Planting Calendar'**
  String get seasonTitle;

  /// No description provided for @seasonEyebrow.
  ///
  /// In en, this message translates to:
  /// **'MONTH BY MONTH'**
  String get seasonEyebrow;

  /// No description provided for @seasonSubtitle.
  ///
  /// In en, this message translates to:
  /// **'What to plant and how to care for your garden through the year, for our local climate.'**
  String get seasonSubtitle;

  /// No description provided for @seasonThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get seasonThisMonth;

  /// No description provided for @seasonPlant.
  ///
  /// In en, this message translates to:
  /// **'Plant now'**
  String get seasonPlant;

  /// No description provided for @seasonCare.
  ///
  /// In en, this message translates to:
  /// **'Care tip'**
  String get seasonCare;

  /// No description provided for @seasonOpen.
  ///
  /// In en, this message translates to:
  /// **'Open calendar'**
  String get seasonOpen;

  /// No description provided for @homeNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get homeNotifications;

  /// No description provided for @doctorAnalyzeRequest.
  ///
  /// In en, this message translates to:
  /// **'Please analyze this plant and check its health.'**
  String get doctorAnalyzeRequest;

  /// No description provided for @doctorReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Plant health check'**
  String get doctorReportTitle;

  /// No description provided for @doctorNotPlant.
  ///
  /// In en, this message translates to:
  /// **'I couldn\'t confidently recognise a plant in this photo. Please upload a clear photo of the plant or its leaves.'**
  String get doctorNotPlant;

  /// No description provided for @doctorHealthy.
  ///
  /// In en, this message translates to:
  /// **'The plant looks healthy.'**
  String get doctorHealthy;

  /// No description provided for @doctorUnhealthy.
  ///
  /// In en, this message translates to:
  /// **'The plant may have a health problem.'**
  String get doctorUnhealthy;

  /// No description provided for @doctorConfidence.
  ///
  /// In en, this message translates to:
  /// **'Confidence: {value}%'**
  String doctorConfidence(String value);

  /// No description provided for @doctorPossible.
  ///
  /// In en, this message translates to:
  /// **'Possible problems'**
  String get doctorPossible;

  /// No description provided for @doctorNoDisease.
  ///
  /// In en, this message translates to:
  /// **'No specific disease was identified.'**
  String get doctorNoDisease;

  /// No description provided for @doctorNoDetails.
  ///
  /// In en, this message translates to:
  /// **'The photo was analysed but there weren\'t enough details for a specific assessment.'**
  String get doctorNoDetails;

  /// No description provided for @doctorBiological.
  ///
  /// In en, this message translates to:
  /// **'Natural treatment'**
  String get doctorBiological;

  /// No description provided for @doctorChemical.
  ///
  /// In en, this message translates to:
  /// **'Chemical treatment'**
  String get doctorChemical;

  /// No description provided for @doctorPrevention.
  ///
  /// In en, this message translates to:
  /// **'Prevention'**
  String get doctorPrevention;

  /// No description provided for @doctorNote.
  ///
  /// In en, this message translates to:
  /// **'This is an AI estimate, not a definitive diagnosis. Check the plant and its conditions before treating it.'**
  String get doctorNote;

  /// No description provided for @doctorSaveToPlant.
  ///
  /// In en, this message translates to:
  /// **'Save to my plant'**
  String get doctorSaveToPlant;

  /// No description provided for @doctorChoosePlant.
  ///
  /// In en, this message translates to:
  /// **'Which plant is this?'**
  String get doctorChoosePlant;

  /// No description provided for @doctorSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved to {name}\'s history'**
  String doctorSaved(String name);

  /// No description provided for @doctorSuggestedProduct.
  ///
  /// In en, this message translates to:
  /// **'Suggested treatment'**
  String get doctorSuggestedProduct;

  /// No description provided for @doctorView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get doctorView;

  /// No description provided for @doctorErrPick.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the photo. Please try again.'**
  String get doctorErrPick;

  /// No description provided for @doctorErrNoImage.
  ///
  /// In en, this message translates to:
  /// **'Please choose a photo first.'**
  String get doctorErrNoImage;

  /// No description provided for @doctorErrFormat.
  ///
  /// In en, this message translates to:
  /// **'Unsupported photo type. Please use JPG, PNG or WEBP.'**
  String get doctorErrFormat;

  /// No description provided for @doctorErrConnect.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach the plant doctor service. Make sure the server is running.'**
  String get doctorErrConnect;

  /// No description provided for @doctorErrTimeout.
  ///
  /// In en, this message translates to:
  /// **'The request took too long. Please try again.'**
  String get doctorErrTimeout;

  /// No description provided for @doctorErrUnexpected.
  ///
  /// In en, this message translates to:
  /// **'The service sent an unexpected reply.'**
  String get doctorErrUnexpected;

  /// No description provided for @doctorErrEmpty.
  ///
  /// In en, this message translates to:
  /// **'The assistant didn\'t reply. Please try again.'**
  String get doctorErrEmpty;

  /// No description provided for @doctorErrServer.
  ///
  /// In en, this message translates to:
  /// **'The service returned an error.'**
  String get doctorErrServer;

  /// No description provided for @doctorErrUnknown.
  ///
  /// In en, this message translates to:
  /// **'Sorry, something went wrong.'**
  String get doctorErrUnknown;

  /// No description provided for @specAgronomist.
  ///
  /// In en, this message translates to:
  /// **'Agricultural engineer'**
  String get specAgronomist;

  /// No description provided for @specPathologist.
  ///
  /// In en, this message translates to:
  /// **'Plant doctor'**
  String get specPathologist;

  /// No description provided for @specLandscaper.
  ///
  /// In en, this message translates to:
  /// **'Landscape engineer'**
  String get specLandscaper;

  /// No description provided for @specIrrigation.
  ///
  /// In en, this message translates to:
  /// **'Irrigation technician'**
  String get specIrrigation;

  /// No description provided for @specGardener.
  ///
  /// In en, this message translates to:
  /// **'Gardener / tree technician'**
  String get specGardener;

  /// No description provided for @expertsTitle.
  ///
  /// In en, this message translates to:
  /// **'Engineers'**
  String get expertsTitle;

  /// No description provided for @expertsEyebrow.
  ///
  /// In en, this message translates to:
  /// **'ASK THE ENGINEER'**
  String get expertsEyebrow;

  /// No description provided for @expertsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Chat with an agricultural engineer or book a visit.'**
  String get expertsSubtitle;

  /// No description provided for @expertsAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get expertsAll;

  /// No description provided for @expertsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No engineers yet.'**
  String get expertsEmpty;

  /// No description provided for @expertYears.
  ///
  /// In en, this message translates to:
  /// **'{count} years experience'**
  String expertYears(int count);

  /// No description provided for @expertAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get expertAvailable;

  /// No description provided for @expertBusy.
  ///
  /// In en, this message translates to:
  /// **'Busy'**
  String get expertBusy;

  /// No description provided for @expertServices.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get expertServices;

  /// No description provided for @expertAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get expertAbout;

  /// No description provided for @expertChat.
  ///
  /// In en, this message translates to:
  /// **'Start a chat'**
  String get expertChat;

  /// No description provided for @expertContinueChat.
  ///
  /// In en, this message translates to:
  /// **'Continue chat'**
  String get expertContinueChat;

  /// No description provided for @expertReviews.
  ///
  /// In en, this message translates to:
  /// **'{count} reviews'**
  String expertReviews(int count);

  /// No description provided for @expertsHomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Need an engineer?'**
  String get expertsHomeTitle;

  /// No description provided for @expertsHomeBody.
  ///
  /// In en, this message translates to:
  /// **'Chat with our agricultural engineer about any plant problem.'**
  String get expertsHomeBody;

  /// No description provided for @expertsSeeAll.
  ///
  /// In en, this message translates to:
  /// **'Contact the engineer'**
  String get expertsSeeAll;

  /// No description provided for @expertSuggested.
  ///
  /// In en, this message translates to:
  /// **'The engineer can help with this'**
  String get expertSuggested;

  /// No description provided for @chatsTitle.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get chatsTitle;

  /// No description provided for @chatsEyebrow.
  ///
  /// In en, this message translates to:
  /// **'CONVERSATIONS'**
  String get chatsEyebrow;

  /// No description provided for @chatsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No conversations yet'**
  String get chatsEmptyTitle;

  /// No description provided for @chatsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Start a chat from the engineer\'s page.'**
  String get chatsEmptyBody;

  /// No description provided for @chatHint.
  ///
  /// In en, this message translates to:
  /// **'Write a message...'**
  String get chatHint;

  /// No description provided for @chatSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get chatSend;

  /// No description provided for @chatAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get chatAdmin;

  /// No description provided for @chatYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get chatYou;

  /// No description provided for @chatStart.
  ///
  /// In en, this message translates to:
  /// **'Say hello and describe your plant\'s problem.'**
  String get chatStart;

  /// No description provided for @chatAskAi.
  ///
  /// In en, this message translates to:
  /// **'Ask AI to draft'**
  String get chatAskAi;

  /// No description provided for @chatDrafting.
  ///
  /// In en, this message translates to:
  /// **'Writing a draft...'**
  String get chatDrafting;

  /// No description provided for @chatNoThread.
  ///
  /// In en, this message translates to:
  /// **'This conversation no longer exists.'**
  String get chatNoThread;

  /// No description provided for @expertDashTitle.
  ///
  /// In en, this message translates to:
  /// **'Engineer dashboard'**
  String get expertDashTitle;

  /// No description provided for @expertDashHello.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}'**
  String expertDashHello(String name);

  /// No description provided for @expertDashAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available for new chats'**
  String get expertDashAvailable;

  /// No description provided for @expertDashAvailableSub.
  ///
  /// In en, this message translates to:
  /// **'Turn off when you\'re busy; users will see you as busy.'**
  String get expertDashAvailableSub;

  /// No description provided for @expertDashUnread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get expertDashUnread;

  /// No description provided for @expertDashChats.
  ///
  /// In en, this message translates to:
  /// **'Conversations'**
  String get expertDashChats;

  /// No description provided for @expertDashRating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get expertDashRating;

  /// No description provided for @expertDashInbox.
  ///
  /// In en, this message translates to:
  /// **'Inbox'**
  String get expertDashInbox;

  /// No description provided for @expertDashProfile.
  ///
  /// In en, this message translates to:
  /// **'My public profile'**
  String get expertDashProfile;

  /// No description provided for @profileLogoutShort.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get profileLogoutShort;

  /// No description provided for @expertPending.
  ///
  /// In en, this message translates to:
  /// **'Your account is waiting for admin approval.'**
  String get expertPending;

  /// No description provided for @adminTitle.
  ///
  /// In en, this message translates to:
  /// **'Admin panel'**
  String get adminTitle;

  /// No description provided for @adminEyebrow.
  ///
  /// In en, this message translates to:
  /// **'SMARTPLANET ADMIN'**
  String get adminEyebrow;

  /// No description provided for @adminDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get adminDashboard;

  /// No description provided for @adminProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get adminProducts;

  /// No description provided for @adminOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get adminOrders;

  /// No description provided for @adminCustomers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get adminCustomers;

  /// No description provided for @adminExperts.
  ///
  /// In en, this message translates to:
  /// **'Engineers'**
  String get adminExperts;

  /// No description provided for @adminMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get adminMessages;

  /// No description provided for @adminSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get adminSettings;

  /// No description provided for @adminRevenue.
  ///
  /// In en, this message translates to:
  /// **'Revenue'**
  String get adminRevenue;

  /// No description provided for @adminRevenueSub.
  ///
  /// In en, this message translates to:
  /// **'From delivered orders'**
  String get adminRevenueSub;

  /// No description provided for @adminOpenOrders.
  ///
  /// In en, this message translates to:
  /// **'Open orders'**
  String get adminOpenOrders;

  /// No description provided for @adminLowStock.
  ///
  /// In en, this message translates to:
  /// **'Low stock'**
  String get adminLowStock;

  /// No description provided for @adminPendingExperts.
  ///
  /// In en, this message translates to:
  /// **'Waiting approval'**
  String get adminPendingExperts;

  /// No description provided for @adminRecentOrders.
  ///
  /// In en, this message translates to:
  /// **'Recent orders'**
  String get adminRecentOrders;

  /// No description provided for @adminViewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get adminViewAll;

  /// No description provided for @adminNeedsAttention.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get adminNeedsAttention;

  /// No description provided for @adminLowStockItem.
  ///
  /// In en, this message translates to:
  /// **'{name}: only {count} left'**
  String adminLowStockItem(String name, int count);

  /// No description provided for @adminAddProduct.
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get adminAddProduct;

  /// No description provided for @adminEditProduct.
  ///
  /// In en, this message translates to:
  /// **'Edit product'**
  String get adminEditProduct;

  /// No description provided for @adminDeleteProduct.
  ///
  /// In en, this message translates to:
  /// **'Delete product'**
  String get adminDeleteProduct;

  /// No description provided for @adminDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}? This can\'t be undone.'**
  String adminDeleteConfirm(String name);

  /// No description provided for @adminProductName.
  ///
  /// In en, this message translates to:
  /// **'Product name'**
  String get adminProductName;

  /// No description provided for @adminProductNursery.
  ///
  /// In en, this message translates to:
  /// **'Nursery / brand'**
  String get adminProductNursery;

  /// No description provided for @adminProductPrice.
  ///
  /// In en, this message translates to:
  /// **'Price (₪)'**
  String get adminProductPrice;

  /// No description provided for @adminProductStock.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get adminProductStock;

  /// No description provided for @adminProductDescEn.
  ///
  /// In en, this message translates to:
  /// **'Description (English)'**
  String get adminProductDescEn;

  /// No description provided for @adminProductDescAr.
  ///
  /// In en, this message translates to:
  /// **'Description (Arabic)'**
  String get adminProductDescAr;

  /// No description provided for @adminSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get adminSave;

  /// No description provided for @adminSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get adminSaved;

  /// No description provided for @adminDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get adminDeleted;

  /// No description provided for @adminInvalidProduct.
  ///
  /// In en, this message translates to:
  /// **'Enter a name, a price and a stock number'**
  String get adminInvalidProduct;

  /// No description provided for @adminStockLabel.
  ///
  /// In en, this message translates to:
  /// **'Stock: {count}'**
  String adminStockLabel(int count);

  /// No description provided for @adminSearchProducts.
  ///
  /// In en, this message translates to:
  /// **'Search products'**
  String get adminSearchProducts;

  /// No description provided for @adminOrderCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get adminOrderCustomer;

  /// No description provided for @adminSetStatus.
  ///
  /// In en, this message translates to:
  /// **'Change status'**
  String get adminSetStatus;

  /// No description provided for @adminStatusChanged.
  ///
  /// In en, this message translates to:
  /// **'Order {id}: {status}'**
  String adminStatusChanged(String id, String status);

  /// No description provided for @adminFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get adminFilterAll;

  /// No description provided for @adminCustomerOrders.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No orders} =1{1 order} other{{count} orders}}'**
  String adminCustomerOrders(int count);

  /// No description provided for @adminActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get adminActive;

  /// No description provided for @adminBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get adminBlocked;

  /// No description provided for @adminBlock.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get adminBlock;

  /// No description provided for @adminUnblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get adminUnblock;

  /// No description provided for @adminApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get adminApprove;

  /// No description provided for @adminHide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get adminHide;

  /// No description provided for @adminApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get adminApproved;

  /// No description provided for @adminPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get adminPending;

  /// No description provided for @adminMessageExpert.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get adminMessageExpert;

  /// No description provided for @adminLoginAs.
  ///
  /// In en, this message translates to:
  /// **'The engineer signs in with password {password}'**
  String adminLoginAs(String password);

  /// No description provided for @adminAccount.
  ///
  /// In en, this message translates to:
  /// **'Admin account'**
  String get adminAccount;

  /// No description provided for @adminStoreSettings.
  ///
  /// In en, this message translates to:
  /// **'Store settings'**
  String get adminStoreSettings;

  /// No description provided for @adminFreeDelivery.
  ///
  /// In en, this message translates to:
  /// **'Free delivery from {amount}'**
  String adminFreeDelivery(String amount);

  /// No description provided for @adminDeliveryFee.
  ///
  /// In en, this message translates to:
  /// **'Delivery fee {amount}'**
  String adminDeliveryFee(String amount);

  /// No description provided for @adminOpenStore.
  ///
  /// In en, this message translates to:
  /// **'Open the customer app'**
  String get adminOpenStore;

  /// No description provided for @aiAskTitle.
  ///
  /// In en, this message translates to:
  /// **'Plant questions'**
  String get aiAskTitle;

  /// No description provided for @aiAskEyebrow.
  ///
  /// In en, this message translates to:
  /// **'SMART ASSISTANT'**
  String get aiAskEyebrow;

  /// No description provided for @aiAskIntro.
  ///
  /// In en, this message translates to:
  /// **'Ask about your plants. Answers take your garden, cart and this page into account.'**
  String get aiAskIntro;

  /// No description provided for @aiAskHint.
  ///
  /// In en, this message translates to:
  /// **'Ask about your plants...'**
  String get aiAskHint;

  /// No description provided for @aiAskButton.
  ///
  /// In en, this message translates to:
  /// **'Ask'**
  String get aiAskButton;

  /// No description provided for @aiThinking.
  ///
  /// In en, this message translates to:
  /// **'Writing an answer...'**
  String get aiThinking;

  /// No description provided for @aiQuickToday.
  ///
  /// In en, this message translates to:
  /// **'What should I do today?'**
  String get aiQuickToday;

  /// No description provided for @aiQuickWhich.
  ///
  /// In en, this message translates to:
  /// **'Which plant suits my home?'**
  String get aiQuickWhich;

  /// No description provided for @aiQuickYellow.
  ///
  /// In en, this message translates to:
  /// **'Why are my leaves turning yellow?'**
  String get aiQuickYellow;

  /// No description provided for @aiQuickGift.
  ///
  /// In en, this message translates to:
  /// **'Suggest a plant as a gift'**
  String get aiQuickGift;

  /// No description provided for @aiErrorOffline.
  ///
  /// In en, this message translates to:
  /// **'The assistant is offline right now. Make sure the SmartPlanet server is running, or talk to the engineer.'**
  String get aiErrorOffline;

  /// No description provided for @aiTalkToExpert.
  ///
  /// In en, this message translates to:
  /// **'Talk to {name}'**
  String aiTalkToExpert(String name);

  /// No description provided for @aiClear.
  ///
  /// In en, this message translates to:
  /// **'New conversation'**
  String get aiClear;

  /// No description provided for @expertNewChat.
  ///
  /// In en, this message translates to:
  /// **'New message'**
  String get expertNewChat;

  /// No description provided for @expertChooseRecipient.
  ///
  /// In en, this message translates to:
  /// **'Who do you want to message?'**
  String get expertChooseRecipient;

  /// No description provided for @expertCustomers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get expertCustomers;

  /// No description provided for @chatStartExpert.
  ///
  /// In en, this message translates to:
  /// **'Write the first message.'**
  String get chatStartExpert;

  /// No description provided for @mapWarehouse.
  ///
  /// In en, this message translates to:
  /// **'SmartPlanet warehouse'**
  String get mapWarehouse;

  /// No description provided for @mapCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get mapCustomer;

  /// No description provided for @mapCourier.
  ///
  /// In en, this message translates to:
  /// **'Courier'**
  String get mapCourier;

  /// No description provided for @mapAttribution.
  ///
  /// In en, this message translates to:
  /// **'© OpenStreetMap'**
  String get mapAttribution;

  /// No description provided for @etaMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Arriving now} =1{1 min away} other{{count} min away}}'**
  String etaMinutes(int count);

  /// No description provided for @distanceKm.
  ///
  /// In en, this message translates to:
  /// **'{value} km'**
  String distanceKm(String value);

  /// No description provided for @statusAssigned.
  ///
  /// In en, this message translates to:
  /// **'Ready for pickup'**
  String get statusAssigned;

  /// No description provided for @trackTitle.
  ///
  /// In en, this message translates to:
  /// **'Track your order'**
  String get trackTitle;

  /// No description provided for @trackCourier.
  ///
  /// In en, this message translates to:
  /// **'Your courier'**
  String get trackCourier;

  /// No description provided for @trackWaiting.
  ///
  /// In en, this message translates to:
  /// **'We\'re preparing your order. A courier will be assigned soon.'**
  String get trackWaiting;

  /// No description provided for @trackAssigned.
  ///
  /// In en, this message translates to:
  /// **'{name} will pick up your order from the warehouse.'**
  String trackAssigned(String name);

  /// No description provided for @trackOnTheWay.
  ///
  /// In en, this message translates to:
  /// **'{name} is on the way.'**
  String trackOnTheWay(String name);

  /// No description provided for @trackArrived.
  ///
  /// In en, this message translates to:
  /// **'{name} has arrived.'**
  String trackArrived(String name);

  /// No description provided for @trackDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered on {date}'**
  String trackDelivered(String date);

  /// No description provided for @callCourier.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get callCourier;

  /// No description provided for @orderTrack.
  ///
  /// In en, this message translates to:
  /// **'Track'**
  String get orderTrack;

  /// No description provided for @courierTitle.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get courierTitle;

  /// No description provided for @courierHello.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String courierHello(String name);

  /// No description provided for @courierOnShift.
  ///
  /// In en, this message translates to:
  /// **'On shift'**
  String get courierOnShift;

  /// No description provided for @courierOnShiftSub.
  ///
  /// In en, this message translates to:
  /// **'Turn off when you finish; the admin won\'t assign you new orders.'**
  String get courierOnShiftSub;

  /// No description provided for @courierToPickUp.
  ///
  /// In en, this message translates to:
  /// **'To pick up'**
  String get courierToPickUp;

  /// No description provided for @courierOnRoad.
  ///
  /// In en, this message translates to:
  /// **'On the road'**
  String get courierOnRoad;

  /// No description provided for @courierDeliveredToday.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get courierDeliveredToday;

  /// No description provided for @courierMyDeliveries.
  ///
  /// In en, this message translates to:
  /// **'My deliveries'**
  String get courierMyDeliveries;

  /// No description provided for @courierNoDeliveries.
  ///
  /// In en, this message translates to:
  /// **'No deliveries right now. New orders from the admin will appear here.'**
  String get courierNoDeliveries;

  /// No description provided for @courierPickUp.
  ///
  /// In en, this message translates to:
  /// **'Picked up from warehouse'**
  String get courierPickUp;

  /// No description provided for @courierDeliver.
  ///
  /// In en, this message translates to:
  /// **'Delivered to customer'**
  String get courierDeliver;

  /// No description provided for @courierPickedUp.
  ///
  /// In en, this message translates to:
  /// **'Order {id} is on the way'**
  String courierPickedUp(String id);

  /// No description provided for @courierDone.
  ///
  /// In en, this message translates to:
  /// **'Order {id} delivered'**
  String courierDone(String id);

  /// No description provided for @courierCollect.
  ///
  /// In en, this message translates to:
  /// **'Collect {amount} cash'**
  String courierCollect(String amount);

  /// No description provided for @courierCardPaid.
  ///
  /// In en, this message translates to:
  /// **'Card on delivery: {amount}'**
  String courierCardPaid(String amount);

  /// No description provided for @courierZone.
  ///
  /// In en, this message translates to:
  /// **'Zone: {zone}'**
  String courierZone(String zone);

  /// No description provided for @courierHistory.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get courierHistory;

  /// No description provided for @courierRoute.
  ///
  /// In en, this message translates to:
  /// **'Route'**
  String get courierRoute;

  /// No description provided for @adminDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get adminDelivery;

  /// No description provided for @adminCompanies.
  ///
  /// In en, this message translates to:
  /// **'Companies'**
  String get adminCompanies;

  /// No description provided for @adminCouriers.
  ///
  /// In en, this message translates to:
  /// **'Delivery team'**
  String get adminCouriers;

  /// No description provided for @adminLiveMap.
  ///
  /// In en, this message translates to:
  /// **'Live map'**
  String get adminLiveMap;

  /// No description provided for @adminAssign.
  ///
  /// In en, this message translates to:
  /// **'Assign courier'**
  String get adminAssign;

  /// No description provided for @adminAssignTo.
  ///
  /// In en, this message translates to:
  /// **'Assign to {name}'**
  String adminAssignTo(String name);

  /// No description provided for @adminSuggested.
  ///
  /// In en, this message translates to:
  /// **'Suggested for {city}'**
  String adminSuggested(String city);

  /// No description provided for @adminUnassign.
  ///
  /// In en, this message translates to:
  /// **'Remove courier'**
  String get adminUnassign;

  /// No description provided for @adminAssigned.
  ///
  /// In en, this message translates to:
  /// **'{id} assigned to {name}'**
  String adminAssigned(String id, String name);

  /// No description provided for @adminNeedsCourier.
  ///
  /// In en, this message translates to:
  /// **'Need a courier'**
  String get adminNeedsCourier;

  /// No description provided for @adminOffShift.
  ///
  /// In en, this message translates to:
  /// **'Off shift'**
  String get adminOffShift;

  /// No description provided for @adminActiveDeliveries.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No active deliveries} =1{1 active delivery} other{{count} active deliveries}}'**
  String adminActiveDeliveries(int count);

  /// No description provided for @adminCourierPassword.
  ///
  /// In en, this message translates to:
  /// **'Couriers sign in with password {password}'**
  String adminCourierPassword(String password);

  /// No description provided for @adminPendingProducts.
  ///
  /// In en, this message translates to:
  /// **'Products waiting for approval'**
  String get adminPendingProducts;

  /// No description provided for @adminNoPendingProducts.
  ///
  /// In en, this message translates to:
  /// **'No products waiting.'**
  String get adminNoPendingProducts;

  /// No description provided for @adminReject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get adminReject;

  /// No description provided for @adminCompanyPassword.
  ///
  /// In en, this message translates to:
  /// **'Companies sign in with password {password}'**
  String adminCompanyPassword(String password);

  /// No description provided for @adminCompanyProducts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No products} =1{1 product} other{{count} products}}'**
  String adminCompanyProducts(int count);

  /// No description provided for @adminByCompany.
  ///
  /// In en, this message translates to:
  /// **'By {name}'**
  String adminByCompany(String name);

  /// No description provided for @adminSignedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {name}'**
  String adminSignedInAs(String name);

  /// No description provided for @vendorTitle.
  ///
  /// In en, this message translates to:
  /// **'Company portal'**
  String get vendorTitle;

  /// No description provided for @vendorHello.
  ///
  /// In en, this message translates to:
  /// **'{name}'**
  String vendorHello(String name);

  /// No description provided for @vendorPending.
  ///
  /// In en, this message translates to:
  /// **'Your company is waiting for SmartPlanet\'s approval. You can add products once an admin approves you.'**
  String get vendorPending;

  /// No description provided for @vendorProducts.
  ///
  /// In en, this message translates to:
  /// **'Our products'**
  String get vendorProducts;

  /// No description provided for @vendorLive.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get vendorLive;

  /// No description provided for @vendorWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for approval'**
  String get vendorWaiting;

  /// No description provided for @vendorSold.
  ///
  /// In en, this message translates to:
  /// **'Units sold'**
  String get vendorSold;

  /// No description provided for @vendorRevenue.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get vendorRevenue;

  /// No description provided for @vendorLowStock.
  ///
  /// In en, this message translates to:
  /// **'Low stock'**
  String get vendorLowStock;

  /// No description provided for @vendorOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders with our products'**
  String get vendorOrders;

  /// No description provided for @vendorNoOrders.
  ///
  /// In en, this message translates to:
  /// **'No orders yet.'**
  String get vendorNoOrders;

  /// No description provided for @vendorNoProducts.
  ///
  /// In en, this message translates to:
  /// **'Add your first product; it goes live after approval.'**
  String get vendorNoProducts;

  /// No description provided for @vendorAdded.
  ///
  /// In en, this message translates to:
  /// **'Sent to SmartPlanet for approval'**
  String get vendorAdded;

  /// No description provided for @vendorSellTitle.
  ///
  /// In en, this message translates to:
  /// **'Sell on SmartPlanet'**
  String get vendorSellTitle;

  /// No description provided for @vendorSellBody.
  ///
  /// In en, this message translates to:
  /// **'Nurseries, potteries and suppliers: list your products in the SmartPlanet store.'**
  String get vendorSellBody;

  /// No description provided for @vendorRegister.
  ///
  /// In en, this message translates to:
  /// **'Register your company'**
  String get vendorRegister;

  /// No description provided for @vendorCompanyName.
  ///
  /// In en, this message translates to:
  /// **'Company name'**
  String get vendorCompanyName;

  /// No description provided for @vendorContact.
  ///
  /// In en, this message translates to:
  /// **'Contact person'**
  String get vendorContact;

  /// No description provided for @vendorEmail.
  ///
  /// In en, this message translates to:
  /// **'Company email'**
  String get vendorEmail;

  /// No description provided for @vendorCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get vendorCity;

  /// No description provided for @vendorPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get vendorPhone;

  /// No description provided for @vendorSubmit.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get vendorSubmit;

  /// No description provided for @vendorRequestSent.
  ///
  /// In en, this message translates to:
  /// **'Request sent. Sign in with {email} and your password to follow it.'**
  String vendorRequestSent(String email);

  /// No description provided for @vendorEmailTaken.
  ///
  /// In en, this message translates to:
  /// **'This email is already registered'**
  String get vendorEmailTaken;

  /// No description provided for @vendorFillAll.
  ///
  /// In en, this message translates to:
  /// **'Please fill in every field with a valid email'**
  String get vendorFillAll;

  /// No description provided for @vendorJoinLink.
  ///
  /// In en, this message translates to:
  /// **'Are you a company? Sell on SmartPlanet'**
  String get vendorJoinLink;

  /// No description provided for @addressPickOnMap.
  ///
  /// In en, this message translates to:
  /// **'Tap the map to set the exact location'**
  String get addressPickOnMap;

  /// No description provided for @addressPinSet.
  ///
  /// In en, this message translates to:
  /// **'Location set'**
  String get addressPinSet;

  /// No description provided for @reviewsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get reviewsTitle;

  /// No description provided for @reviewComment.
  ///
  /// In en, this message translates to:
  /// **'Your review'**
  String get reviewComment;

  /// No description provided for @reviewCommentHint.
  ///
  /// In en, this message translates to:
  /// **'What went well, what didn\'t...'**
  String get reviewCommentHint;

  /// No description provided for @reviewSubmit.
  ///
  /// In en, this message translates to:
  /// **'Post review'**
  String get reviewSubmit;

  /// No description provided for @reviewNeedText.
  ///
  /// In en, this message translates to:
  /// **'Write a few words first'**
  String get reviewNeedText;

  /// No description provided for @reviewThanks.
  ///
  /// In en, this message translates to:
  /// **'Thanks, your review is up'**
  String get reviewThanks;

  /// No description provided for @reviewWrite.
  ///
  /// In en, this message translates to:
  /// **'Write a review'**
  String get reviewWrite;

  /// No description provided for @reviewWriteFor.
  ///
  /// In en, this message translates to:
  /// **'Your review of {name}'**
  String reviewWriteFor(String name);

  /// No description provided for @reviewsNone.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet.'**
  String get reviewsNone;

  /// No description provided for @reviewOnlyBuyers.
  ///
  /// In en, this message translates to:
  /// **'Only customers who received this product can review it.'**
  String get reviewOnlyBuyers;

  /// No description provided for @rateExpert.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get rateExpert;

  /// No description provided for @rateExpertTitle.
  ///
  /// In en, this message translates to:
  /// **'How was your chat with {name}?'**
  String rateExpertTitle(String name);

  /// No description provided for @briefButton.
  ///
  /// In en, this message translates to:
  /// **'Customer brief'**
  String get briefButton;

  /// No description provided for @briefTitle.
  ///
  /// In en, this message translates to:
  /// **'About {name}'**
  String briefTitle(String name);

  /// No description provided for @briefLoading.
  ///
  /// In en, this message translates to:
  /// **'Reading the conversation and plant history...'**
  String get briefLoading;

  /// No description provided for @aiServerDown.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach the SmartPlanet server. Make sure it\'s running and try again.'**
  String get aiServerDown;

  /// No description provided for @chatSendPhoto.
  ///
  /// In en, this message translates to:
  /// **'Send a photo'**
  String get chatSendPhoto;

  /// No description provided for @chatPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get chatPhoto;

  /// No description provided for @visitBook.
  ///
  /// In en, this message translates to:
  /// **'Book a visit'**
  String get visitBook;

  /// No description provided for @visitTitle.
  ///
  /// In en, this message translates to:
  /// **'Book a visit'**
  String get visitTitle;

  /// No description provided for @visitSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{name} will come to check your plants on site.'**
  String visitSubtitle(String name);

  /// No description provided for @visitDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get visitDay;

  /// No description provided for @visitTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get visitTime;

  /// No description provided for @visitWhere.
  ///
  /// In en, this message translates to:
  /// **'Where'**
  String get visitWhere;

  /// No description provided for @visitNote.
  ///
  /// In en, this message translates to:
  /// **'What should he look at?'**
  String get visitNote;

  /// No description provided for @visitNoteHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. the lemon tree\'s leaves are curling'**
  String get visitNoteHint;

  /// No description provided for @visitSubmit.
  ///
  /// In en, this message translates to:
  /// **'Send booking request'**
  String get visitSubmit;

  /// No description provided for @visitPickAll.
  ///
  /// In en, this message translates to:
  /// **'Pick a time and an address'**
  String get visitPickAll;

  /// No description provided for @visitSent.
  ///
  /// In en, this message translates to:
  /// **'Request sent. You\'ll see the reply under My visits.'**
  String get visitSent;

  /// No description provided for @visitsTitle.
  ///
  /// In en, this message translates to:
  /// **'My visits'**
  String get visitsTitle;

  /// No description provided for @visitsSub.
  ///
  /// In en, this message translates to:
  /// **'Engineer visits you booked'**
  String get visitsSub;

  /// No description provided for @visitsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No visits yet.'**
  String get visitsEmpty;

  /// No description provided for @visitRequests.
  ///
  /// In en, this message translates to:
  /// **'Visit requests'**
  String get visitRequests;

  /// No description provided for @visitPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get visitPending;

  /// No description provided for @visitAccepted.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get visitAccepted;

  /// No description provided for @visitDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get visitDeclined;

  /// No description provided for @visitDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get visitDone;

  /// No description provided for @visitAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get visitAccept;

  /// No description provided for @visitDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get visitDecline;

  /// No description provided for @visitMarkDone.
  ///
  /// In en, this message translates to:
  /// **'Mark as done'**
  String get visitMarkDone;

  /// No description provided for @vendorAddPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add product photo'**
  String get vendorAddPhoto;

  /// No description provided for @vendorDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get vendorDescription;

  /// No description provided for @vendorDraft.
  ///
  /// In en, this message translates to:
  /// **'Write it for me'**
  String get vendorDraft;

  /// No description provided for @vendorNameFirst.
  ///
  /// In en, this message translates to:
  /// **'Type the product name first'**
  String get vendorNameFirst;

  /// No description provided for @statementTitle.
  ///
  /// In en, this message translates to:
  /// **'Account statement'**
  String get statementTitle;

  /// No description provided for @statementMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get statementMonth;

  /// No description provided for @statementSales.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get statementSales;

  /// No description provided for @statementCommission.
  ///
  /// In en, this message translates to:
  /// **'Fee {value}%'**
  String statementCommission(String value);

  /// No description provided for @statementNet.
  ///
  /// In en, this message translates to:
  /// **'You get'**
  String get statementNet;

  /// No description provided for @statementEmpty.
  ///
  /// In en, this message translates to:
  /// **'No delivered sales yet.'**
  String get statementEmpty;

  /// No description provided for @statementPending.
  ///
  /// In en, this message translates to:
  /// **'{amount} in orders not delivered yet'**
  String statementPending(String amount);

  /// No description provided for @adminCommission.
  ///
  /// In en, this message translates to:
  /// **'fee earned {amount}'**
  String adminCommission(String amount);

  /// No description provided for @couponHint.
  ///
  /// In en, this message translates to:
  /// **'Discount code'**
  String get couponHint;

  /// No description provided for @couponApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get couponApply;

  /// No description provided for @couponRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove code'**
  String get couponRemove;

  /// No description provided for @couponInvalid.
  ///
  /// In en, this message translates to:
  /// **'This code isn\'t valid'**
  String get couponInvalid;

  /// No description provided for @couponMin.
  ///
  /// In en, this message translates to:
  /// **'This code needs an order over {amount}'**
  String couponMin(String amount);

  /// No description provided for @couponDiscount.
  ///
  /// In en, this message translates to:
  /// **'Discount ({code})'**
  String couponDiscount(String code);

  /// No description provided for @couponApplied.
  ///
  /// In en, this message translates to:
  /// **'Code {code} added to your cart'**
  String couponApplied(String code);

  /// No description provided for @offersSee.
  ///
  /// In en, this message translates to:
  /// **'Offers'**
  String get offersSee;

  /// No description provided for @offersTitle.
  ///
  /// In en, this message translates to:
  /// **'Offers'**
  String get offersTitle;

  /// No description provided for @offersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Current discount codes. Add one to your cart before checkout.'**
  String get offersSubtitle;

  /// No description provided for @offerUntil.
  ///
  /// In en, this message translates to:
  /// **'Until {date}'**
  String offerUntil(String date);

  /// No description provided for @offerUse.
  ///
  /// In en, this message translates to:
  /// **'Use it'**
  String get offerUse;

  /// No description provided for @notifOfferTitle.
  ///
  /// In en, this message translates to:
  /// **'Offer: {code}'**
  String notifOfferTitle(String code);

  /// No description provided for @planTitle.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get planTitle;

  /// No description provided for @planEmpty.
  ///
  /// In en, this message translates to:
  /// **'Get a day-by-day plan for this plant based on its watering schedule, light and notes.'**
  String get planEmpty;

  /// No description provided for @planMake.
  ///
  /// In en, this message translates to:
  /// **'Make this week\'s plan'**
  String get planMake;

  /// No description provided for @planRefresh.
  ///
  /// In en, this message translates to:
  /// **'Make it again'**
  String get planRefresh;

  /// No description provided for @planLoading.
  ///
  /// In en, this message translates to:
  /// **'Writing the plan...'**
  String get planLoading;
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
