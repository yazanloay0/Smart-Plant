// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'SmartPlanet';

  @override
  String get welcomeTitle => 'Welcome to SmartPlanet';

  @override
  String get welcomeSubtitle => 'Your smart companion for plant care';

  @override
  String get getStarted => 'Get Started';

  @override
  String get signIn => 'Sign In';

  @override
  String get signUp => 'Create Account';

  @override
  String get home => 'Home';

  @override
  String get store => 'Store';

  @override
  String get aiDoctor => 'AI Doctor';

  @override
  String get garden => 'My Garden';

  @override
  String get profile => 'Profile';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get arabic => 'Arabic';

  @override
  String get english => 'English';

  @override
  String get changeLanguage => 'Change Language';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get search => 'Search';

  @override
  String get cart => 'Shopping Cart';

  @override
  String get logout => 'Log Out';

  @override
  String get moisture => 'Moisture';

  @override
  String get light => 'Light';

  @override
  String get optimal => 'Optimal';

  @override
  String get refillSoon => 'Refill soon';

  @override
  String get luxUnit => 'Lux';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get slide1Lead => 'Enjoy your life with ';

  @override
  String get slide1Accent => 'Plants';

  @override
  String get slide1Moisture => '68% Optimal';

  @override
  String get slide1Light => '1,850 Lux';

  @override
  String get slide2Lead => 'Never miss a ';

  @override
  String get slide2Accent => 'Watering';

  @override
  String get slide2Moisture => '31% Refill soon';

  @override
  String get slide2Light => '920 Lux';

  @override
  String get slide3Lead => 'Fresh greens, ';

  @override
  String get slide3Accent => 'Delivered';

  @override
  String get slide3Moisture => '74% Optimal';

  @override
  String get slide3Light => '2,100 Lux';

  @override
  String get letsGetStarted => 'Let\'s Get Started!';

  @override
  String get emailAddress => 'Email Address';

  @override
  String get emailHint => 'name@example.com';

  @override
  String get password => 'Password';

  @override
  String get passwordHint => 'Enter your password';

  @override
  String get rememberMe => 'Remember me';

  @override
  String get forgotPassword => 'Forgot Password?';

  @override
  String get connectingGreenhouse => 'Connecting to Greenhouse...';

  @override
  String get welcomeElena => 'Welcome!';

  @override
  String get continueWithApple => 'Continue with Apple';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get or => 'OR';

  @override
  String get dontHaveAccount => 'Don\'t have an account?';

  @override
  String get forgotPasswordModule => 'Forgot Password';

  @override
  String get appleSignInModule => 'Apple Sign-In';

  @override
  String get googleSignInModule => 'Google Sign-In';

  @override
  String get joinGreenSide => 'Join the green side';

  @override
  String get signUpSubtitle =>
      'Create your SmartPlanet account and start growing today.';

  @override
  String get fullName => 'Full Name';

  @override
  String get yourName => 'Your name';

  @override
  String get createPasswordHint => 'Create a password (8+ characters)';

  @override
  String get weakPassword => 'Weak';

  @override
  String get goodPassword => 'Good';

  @override
  String get strongPassword => 'Strong';

  @override
  String get agreeToThe => 'I agree to the ';

  @override
  String get termsOfService => 'Terms of Service';

  @override
  String get and => ' and ';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get growingAccount => 'Growing your account...';

  @override
  String get termsModule => 'Terms of Service';

  @override
  String get privacyModule => 'Privacy Policy';

  @override
  String get googleSignUpModule => 'Google Sign-Up';

  @override
  String get appleSignUpModule => 'Apple Sign-Up';

  @override
  String get yourPlantsHealthier => 'Your plants, healthier.';

  @override
  String get notifications => 'Notifications';

  @override
  String get shoppingCart => 'Shopping cart';

  @override
  String get goodMorningElena => 'Good morning,\nElena';

  @override
  String plantsHappyToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Let\'s keep your $count plants happy and thriving today.',
      one: 'Let\'s keep your plant happy and thriving today.',
      zero: 'Add your first plant and we will help you look after it.',
    );
    return '$_temp0';
  }

  @override
  String get exposure => 'Exposure';

  @override
  String get roomTemp => 'Room Temp';

  @override
  String get todaysPlantCare => 'Today\'s Plant Care';

  @override
  String get needsWater => 'Needs Water';

  @override
  String get fertilize => 'Fertilize';

  @override
  String get taskCompleted => 'Task completed';

  @override
  String get markTaskDone => 'Mark task done';

  @override
  String get smartTelemetry => 'Smart Telemetry';

  @override
  String get accuracyLabel => '98% Accuracy';

  @override
  String get plantFeelingSick => 'Is your plant feeling sick or drooping?';

  @override
  String get aiDoctorDescription =>
      'Scan leaves with AI camera to detect nutrient deficiency, pests, or watering issues in seconds.';

  @override
  String get scanMyPlant => 'Scan My Plant';

  @override
  String get recommendedForHome => 'Recommended For Your Home';

  @override
  String get handpickedPlants => 'Handpicked for your indoor microclimate';

  @override
  String get seeAll => 'See All';

  @override
  String get brightLight => 'Bright Light';

  @override
  String get petFriendly => 'Pet Friendly';

  @override
  String get patioReady => 'Patio Ready';

  @override
  String get certifiedPros => 'Certified Pros';

  @override
  String get professionalGardenCare => 'Need professional garden care?';

  @override
  String get gardenServicesDescription =>
      'Book local landscape designers, repotting specialists, and automatic irrigation technicians.';

  @override
  String get exploreServices => 'Explore Services';

  @override
  String get seasonalTip => 'SEASONAL TIP';

  @override
  String get springAwakening => 'Spring Awakening';

  @override
  String get seasonalTipDescription =>
      'Time to inspect soil aeration and gradually increase watering schedules. New shoots absorb 25% more moisture this month!';

  @override
  String get aiDiagnosisGuide => 'AI diagnosis guide';

  @override
  String get gardenServices => 'Garden Services';

  @override
  String moduleComingSoon(String module) {
    return '$module will be available soon.';
  }

  @override
  String plantAddedToCart(String plantName) {
    return '$plantName added to your cart.';
  }

  @override
  String get storeCuratedMarketplace => 'FROM LOCAL NURSERIES';

  @override
  String get storeFindYourPlant => 'The store';

  @override
  String get storeScanPlant => 'Scan a plant';

  @override
  String get storeScan => 'Scan';

  @override
  String get storePhotoTo3d => 'Photo to 3D';

  @override
  String get storeSearchHint => 'Search plants, pots and care tools';

  @override
  String get storeAdvancedFilters => 'Advanced filters';

  @override
  String get storeRefinedFiltering => 'Refined filtering';

  @override
  String get storeCuratedCollections => 'Curated collections';

  @override
  String get storeGridListView => 'Grid / list view';

  @override
  String get storeCartCheckout => 'Cart & checkout';

  @override
  String get storeSort => 'Sort';

  @override
  String get storePopularity => 'Popularity';

  @override
  String get storePrice => 'Price';

  @override
  String get storeAll => 'All';

  @override
  String get storeLight => 'Light';

  @override
  String get storeAny => 'Any';

  @override
  String get storeDifficulty => 'Difficulty';

  @override
  String get storeEasy => 'Easy';

  @override
  String get storeLimitedOffer => 'Olive season';

  @override
  String get storeEndsSunday => 'Until 31 December';

  @override
  String get storeSpringSale => '10% off every order';

  @override
  String get storeSpringSaleBody =>
      'Use code OLIVE10 at checkout. Works on plants, pots and care products.';

  @override
  String get storeOffPlanters => 'CODE OLIVE10';

  @override
  String get storeShopCurated => 'See all offers';

  @override
  String get storeFeatured => 'All products';

  @override
  String get storeGridView => 'Grid view';

  @override
  String get storeView => 'View';

  @override
  String get storeEmptyTitle => 'Nothing in this category yet';

  @override
  String get storeEmptyBody => 'Try another filter or clear the search.';

  @override
  String get storeViewInSpace => 'View in your space';

  @override
  String get storeViewCart => 'View Cart';

  @override
  String get catAllPlants => 'All Plants';

  @override
  String get catIndoor => 'Indoor';

  @override
  String get catLowLight => 'Low Light';

  @override
  String get catPetFriendly => 'Pet Friendly';

  @override
  String get catAirPurifying => 'Air Purifying';

  @override
  String get catSucculents => 'Succulents';

  @override
  String get catOutdoor => 'Outdoor';

  @override
  String get catCeramics => 'Ceramics';

  @override
  String get badgeBestSeller => 'Best Seller';

  @override
  String get badgeStatement => 'Statement';

  @override
  String get badgeEasyCare => 'Easy Care';

  @override
  String get badgeLowWater => 'Low Water';

  @override
  String get badgeCompact => 'Compact';

  @override
  String get badgeOrganic => 'Organic';

  @override
  String get badgeArtisan => 'Artisan';

  @override
  String storeCartCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items in cart',
      one: '1 item in cart',
    );
    return '$_temp0';
  }

  @override
  String storeCartTotal(String total) {
    return '$total total';
  }

  @override
  String storeModuleStub(String module) {
    return '$module ships with its own feature module.';
  }

  @override
  String get profileTitle => 'My Profile';

  @override
  String get profileEyebrow => 'YOUR ACCOUNT';

  @override
  String get profileName => 'Your Name';

  @override
  String get profileEmail => 'your.email@example.com';

  @override
  String get profileEdit => 'Edit Profile';

  @override
  String get profilePlants => 'Plants';

  @override
  String get profileOrders => 'Orders';

  @override
  String get profileFavorites => 'Favorites';

  @override
  String get profileMyAccount => 'My Account';

  @override
  String get profileGeneral => 'General';

  @override
  String get profileMyOrders => 'My Orders';

  @override
  String get profileMyOrdersSub => 'Track your orders';

  @override
  String get profileMyFavorites => 'My Favorites';

  @override
  String get profileMyFavoritesSub => 'Your favorite plants';

  @override
  String get profileMyAddresses => 'My Addresses';

  @override
  String get profileMyAddressesSub => 'Manage delivery addresses';

  @override
  String get profilePlantCare => 'Plant Care';

  @override
  String get profilePlantCareSub => 'Manage your plants';

  @override
  String get profileSettings => 'Settings';

  @override
  String get profileSettingsSub => 'App preferences';

  @override
  String get profileHelp => 'Help & Support';

  @override
  String get profileHelpSub => 'Get assistance';

  @override
  String get profileLogout => 'Log Out';

  @override
  String get profileLogoutSub => 'Sign out of your account';

  @override
  String get helpHeroTitle => 'How can we help you?';

  @override
  String get helpHeroBody =>
      'Find answers and learn how to get the best experience with SmartPlanet.';

  @override
  String get helpFaq => 'Frequently Asked Questions';

  @override
  String get helpQ1 => 'How do I diagnose a plant disease?';

  @override
  String get helpA1 =>
      'Open AI Plant Doctor, choose a clear photo of your plant, and tap Analyze Plant. The app will show possible conditions and care recommendations.';

  @override
  String get helpQ2 => 'How accurate is the AI diagnosis?';

  @override
  String get helpA2 =>
      'AI results are estimates based on the submitted image. Results may not always be correct, so check the plant carefully and consult a plant specialist if the problem persists.';

  @override
  String get helpQ3 => 'How can I find a product?';

  @override
  String get helpA3 =>
      'Open the store and browse product categories, or use search to find plants and gardening supplies.';

  @override
  String get helpQ4 => 'How do I place an order?';

  @override
  String get helpA4 =>
      'Add your chosen products to the cart and follow the checkout steps when ordering is available.';

  @override
  String get helpQ5 => 'How can I take a better plant photo?';

  @override
  String get helpA5 =>
      'Use good lighting, keep the affected leaves in focus, and avoid blurry or very dark photos.';

  @override
  String get helpMore => 'Need More Help?';

  @override
  String get helpOrders => 'Orders & Delivery';

  @override
  String get helpOrdersSub => 'Help with purchases and delivery';

  @override
  String get helpOrdersBody =>
      'For order or delivery questions, please contact the SmartPlanet support team when support contact details are available.';

  @override
  String get helpDoctor => 'AI Plant Doctor';

  @override
  String get helpDoctorSub => 'Help with plant analysis';

  @override
  String get helpDoctorBody =>
      'Choose a clear image of the plant and wait for the analysis to finish. AI results are suggestions, not guaranteed diagnoses.';

  @override
  String get helpReport => 'Report a Problem';

  @override
  String get helpReportSub => 'Troubleshoot app issues';

  @override
  String get helpReportBody =>
      'If a feature is not working, try again with a stable internet connection. For AI analysis, the backend service must also be running.';

  @override
  String get helpTagline => 'Helping you care for your plants.';

  @override
  String get gotIt => 'Got it';

  @override
  String get gardenEyebrow => 'MY GARDEN';

  @override
  String get gardenTitle => 'My garden';

  @override
  String get gardenSubtitle => 'Watering times and each plant\'s history.';

  @override
  String get gardenHeroTitle => 'Growing something beautiful?';

  @override
  String gardenHeroCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You have $count plants in your garden.',
      one: 'You have 1 plant in your garden.',
      zero: 'Your garden is empty for now.',
    );
    return '$_temp0';
  }

  @override
  String get gardenHeroTip => 'A little care goes a long way.';

  @override
  String get gardenAddPlant => 'Add plant';

  @override
  String get gardenMyPlants => 'My plants';

  @override
  String gardenPlantsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plants',
      one: '1 plant',
    );
    return '$_temp0';
  }

  @override
  String get gardenEmptyTitle => 'Your garden is waiting!';

  @override
  String get gardenEmptyBody => 'Add your first plant and start growing.';

  @override
  String get gardenAddFirst => 'Add your first plant';

  @override
  String get gardenAddDialogTitle => 'Add a new plant';

  @override
  String get gardenPlantName => 'Plant name';

  @override
  String get gardenPlantNameHint => 'e.g. My Rose';

  @override
  String get gardenPlantType => 'Plant type';

  @override
  String get gardenPlantTypeHint => 'e.g. Rose';

  @override
  String get gardenAdded => 'Plant added successfully';

  @override
  String get gardenRemoveTitle => 'Remove plant?';

  @override
  String gardenRemoveBody(String name) {
    return 'Do you want to remove $name from your garden?';
  }

  @override
  String get gardenRemove => 'Remove';

  @override
  String get gardenRemovePlant => 'Remove plant';

  @override
  String gardenRemoved(String name) {
    return '$name removed from your garden';
  }

  @override
  String get gardenPlantOptions => 'Plant options';

  @override
  String get gardenMyPlant => 'My plant';

  @override
  String gardenWaterIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Water in $days days',
      one: 'Water tomorrow',
      zero: 'Water today',
    );
    return '$_temp0';
  }

  @override
  String get gardenWaterUnset => 'Set watering schedule';

  @override
  String get gardenLightIndirect => 'Indirect light';

  @override
  String get gardenLightLowBright => 'Low to bright light';

  @override
  String get gardenLightMedium => 'Medium light';

  @override
  String get gardenLightUnknown => 'Add light requirements';

  @override
  String get doctorPlantDoctor => 'Plant Doctor';

  @override
  String get doctorAiAssistant => 'AI Assistant';

  @override
  String get doctorAttachPhoto => 'Attach a plant photo';

  @override
  String get doctorAddPhoto => 'Add a plant photo';

  @override
  String get doctorTakePhoto => 'Take a photo';

  @override
  String get doctorTakePhotoSub => 'Capture a plant or leaf';

  @override
  String get doctorGallery => 'Choose from gallery';

  @override
  String get doctorGallerySub => 'Select a photo from your device';

  @override
  String get doctorEyebrow => 'PLANT DOCTOR';

  @override
  String get doctorHeroTitle =>
      'Photograph a leaf and we\'ll tell you what\'s wrong.';

  @override
  String get doctorHeroBody => 'Or ask about watering, light and soil.';

  @override
  String get doctorAnalyzePhoto => 'Analyze a plant photo';

  @override
  String get doctorHowHelp => 'How can I help?';

  @override
  String get doctorChooseTopic => 'Choose a topic to get started';

  @override
  String get doctorCheckProblem => 'Check a plant problem';

  @override
  String get doctorCheckProblemSub => 'Help identify possible leaf diseases';

  @override
  String get doctorWatering => 'Watering advice';

  @override
  String get doctorWateringSub => 'Ask how often to water your plants';

  @override
  String get doctorWateringQ => 'How often should I water my plants?';

  @override
  String get doctorLight => 'Light and placement';

  @override
  String get doctorLightSub => 'Find the right light for your plant';

  @override
  String get doctorLightQ => 'How can I choose the right light for my plant?';

  @override
  String get doctorDisclaimer =>
      'AI suggestions are estimates. Check important plant health decisions against reliable gardening advice.';

  @override
  String get doctorChecking => 'Checking your plant...';

  @override
  String get doctorSending => 'Sending your message...';

  @override
  String get doctorPhotoAttached => 'Photo attached';

  @override
  String get doctorRemovePhoto => 'Remove photo';

  @override
  String get doctorAskHint => 'Ask about your plant...';

  @override
  String get doctorFooter => 'SmartPlanet | AI-powered plant care';

  @override
  String get doctorSend => 'Send';

  @override
  String storeItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get lightLow => 'Low light';

  @override
  String get lightBright => 'Bright light';

  @override
  String get difficultyEasy => 'Easy';

  @override
  String get difficultyModerate => 'Moderate';

  @override
  String get difficultyExpert => 'Needs experience';

  @override
  String get badgeBrightLight => 'Bright Light';

  @override
  String get badgePetFriendly => 'Pet Friendly';

  @override
  String get badgePatioReady => 'Patio Ready';

  @override
  String get cartTitle => 'Your Cart';

  @override
  String get cartEyebrow => 'SHOPPING BAG';

  @override
  String get cartEmptyTitle => 'Your cart is empty';

  @override
  String get cartEmptyBody => 'Browse the store and add the plants you love.';

  @override
  String get cartBrowse => 'Browse the store';

  @override
  String get cartSubtotal => 'Subtotal';

  @override
  String get cartDelivery => 'Delivery';

  @override
  String get cartFree => 'Free';

  @override
  String get cartTotal => 'Total';

  @override
  String cartFreeDeliveryHint(String amount) {
    return 'Add $amount more for free delivery';
  }

  @override
  String get cartFreeDeliveryReached => 'You get free delivery!';

  @override
  String get cartCheckout => 'Checkout';

  @override
  String get cartRemove => 'Remove';

  @override
  String cartRemoved(String name) {
    return '$name removed from your cart';
  }

  @override
  String get cartSummary => 'Order summary';

  @override
  String get checkoutTitle => 'Checkout';

  @override
  String get checkoutEyebrow => 'ALMOST THERE';

  @override
  String get checkoutAddress => 'Delivery address';

  @override
  String get checkoutAddAddress => 'Add an address';

  @override
  String get checkoutChange => 'Manage';

  @override
  String get checkoutPayment => 'Payment method';

  @override
  String get payCash => 'Cash on delivery';

  @override
  String get payCashSub => 'Pay the courier when your plants arrive';

  @override
  String get payCard => 'Card on delivery';

  @override
  String get payCardSub => 'The courier brings a card machine';

  @override
  String get checkoutItems => 'Items';

  @override
  String get checkoutPlace => 'Place order';

  @override
  String get checkoutNeedAddress => 'Add a delivery address first';

  @override
  String get orderPlacedTitle => 'Order placed!';

  @override
  String orderPlacedBody(String id) {
    return 'Order $id is being prepared. We will let you know when it ships.';
  }

  @override
  String get orderPlacedView => 'View my orders';

  @override
  String get orderPlacedContinue => 'Keep shopping';

  @override
  String get productCare => 'Care guide';

  @override
  String get productLight => 'Light';

  @override
  String get productWater => 'Watering';

  @override
  String productWaterEvery(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Every $days days',
      one: 'Every day',
    );
    return '$_temp0';
  }

  @override
  String get productDifficulty => 'Care level';

  @override
  String get productPets => 'Pets';

  @override
  String get productPetSafe => 'Safe';

  @override
  String get productPetToxic => 'Keep away';

  @override
  String get productAbout => 'About';

  @override
  String get productAddToCart => 'Add to cart';

  @override
  String productAdded(String name) {
    return '$name added to your cart';
  }

  @override
  String get productViewInSpace => 'View in your space';

  @override
  String productReviews(int count) {
    return '$count reviews';
  }

  @override
  String get productNotFound => 'This product is no longer available.';

  @override
  String get productYouMayLike => 'You may also like';

  @override
  String productInCart(int count) {
    return '$count in cart';
  }

  @override
  String get ordersTitle => 'My Orders';

  @override
  String get ordersEyebrow => 'ORDER HISTORY';

  @override
  String get ordersEmptyTitle => 'No orders yet';

  @override
  String get ordersEmptyBody => 'Your orders will show up here.';

  @override
  String orderNumber(String id) {
    return 'Order $id';
  }

  @override
  String orderItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get statusProcessing => 'Preparing';

  @override
  String get statusShipped => 'On the way';

  @override
  String get statusDelivered => 'Delivered';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get orderCancel => 'Cancel order';

  @override
  String orderCancelled(String id) {
    return 'Order $id was cancelled';
  }

  @override
  String get orderReorder => 'Order again';

  @override
  String get orderReordered => 'Items added to your cart';

  @override
  String orderPlacedOn(String date) {
    return 'Placed on $date';
  }

  @override
  String get orderTrackPlaced => 'Placed';

  @override
  String get favoritesTitle => 'My Favorites';

  @override
  String get favoritesEyebrow => 'SAVED FOR LATER';

  @override
  String get favoritesEmptyTitle => 'No favorites yet';

  @override
  String get favoritesEmptyBody =>
      'Tap the heart on any plant to save it here.';

  @override
  String get favoritesRemove => 'Remove from favorites';

  @override
  String get addressesTitle => 'My Addresses';

  @override
  String get addressesEyebrow => 'DELIVERY';

  @override
  String get addressesEmptyTitle => 'No addresses yet';

  @override
  String get addressesEmptyBody => 'Add where we should deliver your plants.';

  @override
  String get addressAdd => 'Add address';

  @override
  String get addressDefault => 'Default';

  @override
  String get addressMakeDefault => 'Make default';

  @override
  String get addressDelete => 'Delete';

  @override
  String get addressLabel => 'Label';

  @override
  String get addressLabelHint => 'Home, Work...';

  @override
  String get addressCity => 'City';

  @override
  String get addressCityHint => 'e.g. Nablus';

  @override
  String get addressStreet => 'Street and building';

  @override
  String get addressStreetHint => 'e.g. Rafidia St. 14';

  @override
  String get addressPhone => 'Phone';

  @override
  String get addressSave => 'Save address';

  @override
  String get addressSaved => 'Address saved';

  @override
  String get addressFillAll => 'Please fill in every field';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsEyebrow => 'PREFERENCES';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsWatering => 'Watering reminders';

  @override
  String get settingsWateringSub => 'Remind me when a plant needs water';

  @override
  String get settingsOrders => 'Order updates';

  @override
  String get settingsOrdersSub => 'When an order ships or arrives';

  @override
  String get settingsOffers => 'Offers and news';

  @override
  String get settingsOffersSub => 'Seasonal sales and new plants';

  @override
  String get settingsUnits => 'Units';

  @override
  String get settingsTemperature => 'Temperature';

  @override
  String get settingsAbout => 'About';

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }

  @override
  String get editProfileTitle => 'Edit Profile';

  @override
  String get editProfileName => 'Full name';

  @override
  String get editProfileEmail => 'Email';

  @override
  String get editProfilePhone => 'Phone';

  @override
  String get editProfileCity => 'City';

  @override
  String get editProfileSave => 'Save changes';

  @override
  String get editProfileSaved => 'Profile updated';

  @override
  String get editProfileNameRequired => 'Name can\'t be empty';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsEyebrow => 'WHAT\'S NEW';

  @override
  String get notificationsEmptyTitle => 'You\'re all caught up';

  @override
  String get notificationsEmptyBody =>
      'Watering reminders and order updates will appear here.';

  @override
  String notifWaterTitle(String name) {
    return '$name is thirsty';
  }

  @override
  String notifWaterBody(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'It was due $days days ago.',
      one: 'It was due yesterday.',
      zero: 'Water it today.',
    );
    return '$_temp0';
  }

  @override
  String notifWaterSoonTitle(String name) {
    return 'Water $name tomorrow';
  }

  @override
  String get notifWaterSoonBody => 'Get the watering can ready.';

  @override
  String notifOrderTitle(String id) {
    return 'Order $id';
  }

  @override
  String get notifTipTitle => 'This month in the garden';

  @override
  String get notifMarkRead => 'Mark all as read';

  @override
  String get notifWaterNow => 'Watered';

  @override
  String get plantWaterNow => 'I watered it';

  @override
  String plantWatered(String name, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$name watered. Next time in $_temp0.';
  }

  @override
  String get plantSchedule => 'Watering schedule';

  @override
  String get plantLastWatered => 'Last watered';

  @override
  String get plantNever => 'Not yet';

  @override
  String get plantNext => 'Next watering';

  @override
  String plantOverdue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days late',
      one: '1 day late',
    );
    return '$_temp0';
  }

  @override
  String get plantToday => 'Today';

  @override
  String get plantTomorrow => 'Tomorrow';

  @override
  String plantInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'In $days days',
      one: 'Tomorrow',
    );
    return '$_temp0';
  }

  @override
  String get plantEvery => 'Water every';

  @override
  String get plantDays => 'days';

  @override
  String get plantHistory => 'History';

  @override
  String get plantHistoryEmpty => 'Nothing logged yet.';

  @override
  String get plantEventWatered => 'Watered';

  @override
  String get plantEventDiagnosis => 'AI check-up';

  @override
  String get plantEventNote => 'Note';

  @override
  String get plantAddNote => 'Add note';

  @override
  String get plantNoteHint => 'New leaf, repotted, moved to the window...';

  @override
  String get plantCheckWithDoctor => 'Check with AI doctor';

  @override
  String get plantNotFound => 'This plant is no longer in your garden.';

  @override
  String get plantDetails => 'Details';

  @override
  String gardenDueToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plants need water today',
      one: '1 plant needs water today',
    );
    return '$_temp0';
  }

  @override
  String get gardenAllWatered => 'Everything is watered';

  @override
  String get gardenWaterEvery => 'Water every (days)';

  @override
  String get localTitle => 'Plants of Our Land';

  @override
  String get localEyebrow => 'FROM PALESTINE';

  @override
  String get localSubtitle =>
      'Plants that grow in our hills, gardens and kitchens, and how to grow them at home.';

  @override
  String get localSeeAll => 'See all';

  @override
  String get localUses => 'Uses';

  @override
  String get localHowToGrow => 'How to grow';

  @override
  String get localPlantSeason => 'Best time to plant';

  @override
  String get localAddToGarden => 'Add to my garden';

  @override
  String localAdded(String name) {
    return '$name added to your garden';
  }

  @override
  String get localBuy => 'Buy in store';

  @override
  String get seasonTitle => 'Planting Calendar';

  @override
  String get seasonEyebrow => 'MONTH BY MONTH';

  @override
  String get seasonSubtitle =>
      'What to plant and how to care for your garden through the year, for our local climate.';

  @override
  String get seasonThisMonth => 'This month';

  @override
  String get seasonPlant => 'Plant now';

  @override
  String get seasonCare => 'Care tip';

  @override
  String get seasonOpen => 'Open calendar';

  @override
  String get homeNotifications => 'Notifications';

  @override
  String get doctorAnalyzeRequest =>
      'Please analyze this plant and check its health.';

  @override
  String get doctorReportTitle => 'Plant health check';

  @override
  String get doctorNotPlant =>
      'I couldn\'t confidently recognise a plant in this photo. Please upload a clear photo of the plant or its leaves.';

  @override
  String get doctorHealthy => 'The plant looks healthy.';

  @override
  String get doctorUnhealthy => 'The plant may have a health problem.';

  @override
  String doctorConfidence(String value) {
    return 'Confidence: $value%';
  }

  @override
  String get doctorPossible => 'Possible problems';

  @override
  String get doctorNoDisease => 'No specific disease was identified.';

  @override
  String get doctorNoDetails =>
      'The photo was analysed but there weren\'t enough details for a specific assessment.';

  @override
  String get doctorBiological => 'Natural treatment';

  @override
  String get doctorChemical => 'Chemical treatment';

  @override
  String get doctorPrevention => 'Prevention';

  @override
  String get doctorNote =>
      'This is an AI estimate, not a definitive diagnosis. Check the plant and its conditions before treating it.';

  @override
  String get doctorSaveToPlant => 'Save to my plant';

  @override
  String get doctorChoosePlant => 'Which plant is this?';

  @override
  String doctorSaved(String name) {
    return 'Saved to $name\'s history';
  }

  @override
  String get doctorSuggestedProduct => 'Suggested treatment';

  @override
  String get doctorView => 'View';

  @override
  String get doctorErrPick => 'Couldn\'t open the photo. Please try again.';

  @override
  String get doctorErrNoImage => 'Please choose a photo first.';

  @override
  String get doctorErrFormat =>
      'Unsupported photo type. Please use JPG, PNG or WEBP.';

  @override
  String get doctorErrConnect =>
      'Couldn\'t reach the plant doctor service. Make sure the server is running.';

  @override
  String get doctorErrTimeout => 'The request took too long. Please try again.';

  @override
  String get doctorErrUnexpected => 'The service sent an unexpected reply.';

  @override
  String get doctorErrEmpty => 'The assistant didn\'t reply. Please try again.';

  @override
  String get doctorErrServer => 'The service returned an error.';

  @override
  String get doctorErrUnknown => 'Sorry, something went wrong.';

  @override
  String get specAgronomist => 'Agricultural engineer';

  @override
  String get specPathologist => 'Plant doctor';

  @override
  String get specLandscaper => 'Landscape engineer';

  @override
  String get specIrrigation => 'Irrigation technician';

  @override
  String get specGardener => 'Gardener / tree technician';

  @override
  String get expertsTitle => 'Engineers';

  @override
  String get expertsEyebrow => 'ASK THE ENGINEER';

  @override
  String get expertsSubtitle =>
      'Chat with an agricultural engineer or book a visit.';

  @override
  String get expertsAll => 'All';

  @override
  String get expertsEmpty => 'No engineers yet.';

  @override
  String expertYears(int count) {
    return '$count years experience';
  }

  @override
  String get expertAvailable => 'Available';

  @override
  String get expertBusy => 'Busy';

  @override
  String get expertServices => 'Services';

  @override
  String get expertAbout => 'About';

  @override
  String get expertChat => 'Start a chat';

  @override
  String get expertContinueChat => 'Continue chat';

  @override
  String expertReviews(int count) {
    return '$count reviews';
  }

  @override
  String get expertsHomeTitle => 'Need an engineer?';

  @override
  String get expertsHomeBody =>
      'Chat with our agricultural engineer about any plant problem.';

  @override
  String get expertsSeeAll => 'Contact the engineer';

  @override
  String get expertSuggested => 'The engineer can help with this';

  @override
  String get chatsTitle => 'Messages';

  @override
  String get chatsEyebrow => 'CONVERSATIONS';

  @override
  String get chatsEmptyTitle => 'No conversations yet';

  @override
  String get chatsEmptyBody => 'Start a chat from the engineer\'s page.';

  @override
  String get chatHint => 'Write a message...';

  @override
  String get chatSend => 'Send';

  @override
  String get chatAdmin => 'Admin';

  @override
  String get chatYou => 'You';

  @override
  String get chatStart => 'Say hello and describe your plant\'s problem.';

  @override
  String get chatAskAi => 'Ask AI to draft';

  @override
  String get chatDrafting => 'Writing a draft...';

  @override
  String get chatNoThread => 'This conversation no longer exists.';

  @override
  String get expertDashTitle => 'Engineer dashboard';

  @override
  String expertDashHello(String name) {
    return 'Welcome, $name';
  }

  @override
  String get expertDashAvailable => 'Available for new chats';

  @override
  String get expertDashAvailableSub =>
      'Turn off when you\'re busy; users will see you as busy.';

  @override
  String get expertDashUnread => 'Unread';

  @override
  String get expertDashChats => 'Conversations';

  @override
  String get expertDashRating => 'Rating';

  @override
  String get expertDashInbox => 'Inbox';

  @override
  String get expertDashProfile => 'My public profile';

  @override
  String get profileLogoutShort => 'Log out';

  @override
  String get expertPending => 'Your account is waiting for admin approval.';

  @override
  String get adminTitle => 'Admin panel';

  @override
  String get adminEyebrow => 'SMARTPLANET ADMIN';

  @override
  String get adminDashboard => 'Dashboard';

  @override
  String get adminProducts => 'Products';

  @override
  String get adminOrders => 'Orders';

  @override
  String get adminCustomers => 'Customers';

  @override
  String get adminExperts => 'Engineers';

  @override
  String get adminMessages => 'Messages';

  @override
  String get adminSettings => 'Settings';

  @override
  String get adminRevenue => 'Revenue';

  @override
  String get adminRevenueSub => 'From delivered orders';

  @override
  String get adminOpenOrders => 'Open orders';

  @override
  String get adminLowStock => 'Low stock';

  @override
  String get adminPendingExperts => 'Waiting approval';

  @override
  String get adminRecentOrders => 'Recent orders';

  @override
  String get adminViewAll => 'View all';

  @override
  String get adminNeedsAttention => 'Needs attention';

  @override
  String adminLowStockItem(String name, int count) {
    return '$name: only $count left';
  }

  @override
  String get adminAddProduct => 'Add product';

  @override
  String get adminEditProduct => 'Edit product';

  @override
  String get adminDeleteProduct => 'Delete product';

  @override
  String adminDeleteConfirm(String name) {
    return 'Delete $name? This can\'t be undone.';
  }

  @override
  String get adminProductName => 'Product name';

  @override
  String get adminProductNursery => 'Nursery / brand';

  @override
  String get adminProductPrice => 'Price (₪)';

  @override
  String get adminProductStock => 'Stock';

  @override
  String get adminProductDescEn => 'Description (English)';

  @override
  String get adminProductDescAr => 'Description (Arabic)';

  @override
  String get adminSave => 'Save';

  @override
  String get adminSaved => 'Saved';

  @override
  String get adminDeleted => 'Deleted';

  @override
  String get adminInvalidProduct => 'Enter a name, a price and a stock number';

  @override
  String adminStockLabel(int count) {
    return 'Stock: $count';
  }

  @override
  String get adminSearchProducts => 'Search products';

  @override
  String get adminOrderCustomer => 'Customer';

  @override
  String get adminSetStatus => 'Change status';

  @override
  String adminStatusChanged(String id, String status) {
    return 'Order $id: $status';
  }

  @override
  String get adminFilterAll => 'All';

  @override
  String adminCustomerOrders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count orders',
      one: '1 order',
      zero: 'No orders',
    );
    return '$_temp0';
  }

  @override
  String get adminActive => 'Active';

  @override
  String get adminBlocked => 'Blocked';

  @override
  String get adminBlock => 'Block';

  @override
  String get adminUnblock => 'Unblock';

  @override
  String get adminApprove => 'Approve';

  @override
  String get adminHide => 'Hide';

  @override
  String get adminApproved => 'Approved';

  @override
  String get adminPending => 'Pending';

  @override
  String get adminMessageExpert => 'Message';

  @override
  String adminLoginAs(String password) {
    return 'The engineer signs in with password $password';
  }

  @override
  String get adminAccount => 'Admin account';

  @override
  String get adminStoreSettings => 'Store settings';

  @override
  String adminFreeDelivery(String amount) {
    return 'Free delivery from $amount';
  }

  @override
  String adminDeliveryFee(String amount) {
    return 'Delivery fee $amount';
  }

  @override
  String get adminOpenStore => 'Open the customer app';

  @override
  String get aiAskTitle => 'Plant questions';

  @override
  String get aiAskEyebrow => 'SMART ASSISTANT';

  @override
  String get aiAskIntro =>
      'Ask about your plants. Answers take your garden, cart and this page into account.';

  @override
  String get aiAskHint => 'Ask about your plants...';

  @override
  String get aiAskButton => 'Ask';

  @override
  String get aiThinking => 'Writing an answer...';

  @override
  String get aiQuickToday => 'What should I do today?';

  @override
  String get aiQuickWhich => 'Which plant suits my home?';

  @override
  String get aiQuickYellow => 'Why are my leaves turning yellow?';

  @override
  String get aiQuickGift => 'Suggest a plant as a gift';

  @override
  String get aiErrorOffline =>
      'The assistant is offline right now. Make sure the SmartPlanet server is running, or talk to the engineer.';

  @override
  String aiTalkToExpert(String name) {
    return 'Talk to $name';
  }

  @override
  String get aiClear => 'New conversation';

  @override
  String get expertNewChat => 'New message';

  @override
  String get expertChooseRecipient => 'Who do you want to message?';

  @override
  String get expertCustomers => 'Customers';

  @override
  String get chatStartExpert => 'Write the first message.';

  @override
  String get mapWarehouse => 'SmartPlanet warehouse';

  @override
  String get mapCustomer => 'Customer';

  @override
  String get mapCourier => 'Courier';

  @override
  String get mapAttribution => '© OpenStreetMap';

  @override
  String etaMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count min away',
      one: '1 min away',
      zero: 'Arriving now',
    );
    return '$_temp0';
  }

  @override
  String distanceKm(String value) {
    return '$value km';
  }

  @override
  String get statusAssigned => 'Ready for pickup';

  @override
  String get trackTitle => 'Track your order';

  @override
  String get trackCourier => 'Your courier';

  @override
  String get trackWaiting =>
      'We\'re preparing your order. A courier will be assigned soon.';

  @override
  String trackAssigned(String name) {
    return '$name will pick up your order from the warehouse.';
  }

  @override
  String trackOnTheWay(String name) {
    return '$name is on the way.';
  }

  @override
  String trackArrived(String name) {
    return '$name has arrived.';
  }

  @override
  String trackDelivered(String date) {
    return 'Delivered on $date';
  }

  @override
  String get callCourier => 'Call';

  @override
  String get orderTrack => 'Track';

  @override
  String get courierTitle => 'Delivery';

  @override
  String courierHello(String name) {
    return 'Hello, $name';
  }

  @override
  String get courierOnShift => 'On shift';

  @override
  String get courierOnShiftSub =>
      'Turn off when you finish; the admin won\'t assign you new orders.';

  @override
  String get courierToPickUp => 'To pick up';

  @override
  String get courierOnRoad => 'On the road';

  @override
  String get courierDeliveredToday => 'Delivered';

  @override
  String get courierMyDeliveries => 'My deliveries';

  @override
  String get courierNoDeliveries =>
      'No deliveries right now. New orders from the admin will appear here.';

  @override
  String get courierPickUp => 'Picked up from warehouse';

  @override
  String get courierDeliver => 'Delivered to customer';

  @override
  String courierPickedUp(String id) {
    return 'Order $id is on the way';
  }

  @override
  String courierDone(String id) {
    return 'Order $id delivered';
  }

  @override
  String courierCollect(String amount) {
    return 'Collect $amount cash';
  }

  @override
  String courierCardPaid(String amount) {
    return 'Card on delivery: $amount';
  }

  @override
  String courierZone(String zone) {
    return 'Zone: $zone';
  }

  @override
  String get courierHistory => 'Delivered';

  @override
  String get courierRoute => 'Route';

  @override
  String get adminDelivery => 'Delivery';

  @override
  String get adminCompanies => 'Companies';

  @override
  String get adminCouriers => 'Delivery team';

  @override
  String get adminLiveMap => 'Live map';

  @override
  String get adminAssign => 'Assign courier';

  @override
  String adminAssignTo(String name) {
    return 'Assign to $name';
  }

  @override
  String adminSuggested(String city) {
    return 'Suggested for $city';
  }

  @override
  String get adminUnassign => 'Remove courier';

  @override
  String adminAssigned(String id, String name) {
    return '$id assigned to $name';
  }

  @override
  String get adminNeedsCourier => 'Need a courier';

  @override
  String get adminOffShift => 'Off shift';

  @override
  String adminActiveDeliveries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active deliveries',
      one: '1 active delivery',
      zero: 'No active deliveries',
    );
    return '$_temp0';
  }

  @override
  String adminCourierPassword(String password) {
    return 'Couriers sign in with password $password';
  }

  @override
  String get adminPendingProducts => 'Products waiting for approval';

  @override
  String get adminNoPendingProducts => 'No products waiting.';

  @override
  String get adminReject => 'Reject';

  @override
  String adminCompanyPassword(String password) {
    return 'Companies sign in with password $password';
  }

  @override
  String adminCompanyProducts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products',
      one: '1 product',
      zero: 'No products',
    );
    return '$_temp0';
  }

  @override
  String adminByCompany(String name) {
    return 'By $name';
  }

  @override
  String adminSignedInAs(String name) {
    return 'Signed in as $name';
  }

  @override
  String get vendorTitle => 'Company portal';

  @override
  String vendorHello(String name) {
    return '$name';
  }

  @override
  String get vendorPending =>
      'Your company is waiting for SmartPlanet\'s approval. You can add products once an admin approves you.';

  @override
  String get vendorProducts => 'Our products';

  @override
  String get vendorLive => 'Live';

  @override
  String get vendorWaiting => 'Waiting for approval';

  @override
  String get vendorSold => 'Units sold';

  @override
  String get vendorRevenue => 'Sales';

  @override
  String get vendorLowStock => 'Low stock';

  @override
  String get vendorOrders => 'Orders with our products';

  @override
  String get vendorNoOrders => 'No orders yet.';

  @override
  String get vendorNoProducts =>
      'Add your first product; it goes live after approval.';

  @override
  String get vendorAdded => 'Sent to SmartPlanet for approval';

  @override
  String get vendorSellTitle => 'Sell on SmartPlanet';

  @override
  String get vendorSellBody =>
      'Nurseries, potteries and suppliers: list your products in the SmartPlanet store.';

  @override
  String get vendorRegister => 'Register your company';

  @override
  String get vendorCompanyName => 'Company name';

  @override
  String get vendorContact => 'Contact person';

  @override
  String get vendorEmail => 'Company email';

  @override
  String get vendorCity => 'City';

  @override
  String get vendorPhone => 'Phone';

  @override
  String get vendorSubmit => 'Send request';

  @override
  String vendorRequestSent(String email) {
    return 'Request sent. Sign in with $email and your password to follow it.';
  }

  @override
  String get vendorEmailTaken => 'This email is already registered';

  @override
  String get vendorFillAll => 'Please fill in every field with a valid email';

  @override
  String get vendorJoinLink => 'Are you a company? Sell on SmartPlanet';

  @override
  String get addressPickOnMap => 'Tap the map to set the exact location';

  @override
  String get addressPinSet => 'Location set';

  @override
  String get reviewsTitle => 'Reviews';

  @override
  String get reviewComment => 'Your review';

  @override
  String get reviewCommentHint => 'What went well, what didn\'t...';

  @override
  String get reviewSubmit => 'Post review';

  @override
  String get reviewNeedText => 'Write a few words first';

  @override
  String get reviewThanks => 'Thanks, your review is up';

  @override
  String get reviewWrite => 'Write a review';

  @override
  String reviewWriteFor(String name) {
    return 'Your review of $name';
  }

  @override
  String get reviewsNone => 'No reviews yet.';

  @override
  String get reviewOnlyBuyers =>
      'Only customers who received this product can review it.';

  @override
  String get rateExpert => 'Rate';

  @override
  String rateExpertTitle(String name) {
    return 'How was your chat with $name?';
  }

  @override
  String get briefButton => 'Customer brief';

  @override
  String briefTitle(String name) {
    return 'About $name';
  }

  @override
  String get briefLoading => 'Reading the conversation and plant history...';

  @override
  String get aiServerDown =>
      'Couldn\'t reach the SmartPlanet server. Make sure it\'s running and try again.';

  @override
  String get chatSendPhoto => 'Send a photo';

  @override
  String get chatPhoto => 'Photo';

  @override
  String get visitBook => 'Book a visit';

  @override
  String get visitTitle => 'Book a visit';

  @override
  String visitSubtitle(String name) {
    return '$name will come to check your plants on site.';
  }

  @override
  String get visitDay => 'Day';

  @override
  String get visitTime => 'Time';

  @override
  String get visitWhere => 'Where';

  @override
  String get visitNote => 'What should he look at?';

  @override
  String get visitNoteHint => 'e.g. the lemon tree\'s leaves are curling';

  @override
  String get visitSubmit => 'Send booking request';

  @override
  String get visitPickAll => 'Pick a time and an address';

  @override
  String get visitSent =>
      'Request sent. You\'ll see the reply under My visits.';

  @override
  String get visitsTitle => 'My visits';

  @override
  String get visitsSub => 'Engineer visits you booked';

  @override
  String get visitsEmpty => 'No visits yet.';

  @override
  String get visitRequests => 'Visit requests';

  @override
  String get visitPending => 'Waiting';

  @override
  String get visitAccepted => 'Confirmed';

  @override
  String get visitDeclined => 'Declined';

  @override
  String get visitDone => 'Done';

  @override
  String get visitAccept => 'Accept';

  @override
  String get visitDecline => 'Decline';

  @override
  String get visitMarkDone => 'Mark as done';

  @override
  String get vendorAddPhoto => 'Add product photo';

  @override
  String get vendorDescription => 'Description';

  @override
  String get vendorDraft => 'Write it for me';

  @override
  String get vendorNameFirst => 'Type the product name first';

  @override
  String get statementTitle => 'Account statement';

  @override
  String get statementMonth => 'Month';

  @override
  String get statementSales => 'Sales';

  @override
  String statementCommission(String value) {
    return 'Fee $value%';
  }

  @override
  String get statementNet => 'You get';

  @override
  String get statementEmpty => 'No delivered sales yet.';

  @override
  String statementPending(String amount) {
    return '$amount in orders not delivered yet';
  }

  @override
  String adminCommission(String amount) {
    return 'fee earned $amount';
  }

  @override
  String get couponHint => 'Discount code';

  @override
  String get couponApply => 'Apply';

  @override
  String get couponRemove => 'Remove code';

  @override
  String get couponInvalid => 'This code isn\'t valid';

  @override
  String couponMin(String amount) {
    return 'This code needs an order over $amount';
  }

  @override
  String couponDiscount(String code) {
    return 'Discount ($code)';
  }

  @override
  String couponApplied(String code) {
    return 'Code $code added to your cart';
  }

  @override
  String get offersSee => 'Offers';

  @override
  String get offersTitle => 'Offers';

  @override
  String get offersSubtitle =>
      'Current discount codes. Add one to your cart before checkout.';

  @override
  String offerUntil(String date) {
    return 'Until $date';
  }

  @override
  String get offerUse => 'Use it';

  @override
  String notifOfferTitle(String code) {
    return 'Offer: $code';
  }

  @override
  String get planTitle => 'This week';

  @override
  String get planEmpty =>
      'Get a day-by-day plan for this plant based on its watering schedule, light and notes.';

  @override
  String get planMake => 'Make this week\'s plan';

  @override
  String get planRefresh => 'Make it again';

  @override
  String get planLoading => 'Writing the plan...';
}
