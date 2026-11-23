import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/localized_text.dart';
import '../../../core/models/plant_care.dart';

enum StoreCategory {
  allPlants,
  indoor,
  lowLight,
  petFriendly,
  airPurifying,
  succulents,
  outdoor,
  ceramics,
}

class StoreProduct {
  const StoreProduct({
    required this.id,
    required this.name,
    required this.nursery,
    required this.imageAsset,
    required this.description,
    this.modelAsset,
    required this.price,
    required this.rating,
    required this.reviewCount,
    required this.badgeLabel,
    this.oldPrice,
    this.discountLabel,
    this.categoryTags = const <StoreCategory>{},
    this.light,
    this.waterEveryDays,
    this.difficulty,
    this.petSafe,
    this.stock = 20,
    this.approved = true,
  });

  final String id;
  final String name;
  final String nursery;
  final String imageAsset;
  final LocalizedText description;
  final String? modelAsset;
  final double price;
  final double? oldPrice;
  final String? discountLabel;
  final double rating;
  final int reviewCount;
  final String badgeLabel;
  final Set<StoreCategory> categoryTags;

  /// Care facts; null for non-plant products such as pots and sprays.
  final PlantLight? light;
  final int? waterEveryDays;
  final PlantDifficulty? difficulty;
  final bool? petSafe;

  /// Units in the warehouse; the admin edits this.
  final int stock;

  /// Company products wait for an admin before they show in the store.
  final bool approved;

  bool get isPlant => light != null;

  String get priceLabel => formatPrice(price);

  StoreProduct copyWith({
    String? name,
    String? nursery,
    double? price,
    int? stock,
    bool? approved,
    LocalizedText? description,
  }) =>
      StoreProduct(
        id: id,
        name: name ?? this.name,
        nursery: nursery ?? this.nursery,
        imageAsset: imageAsset,
        description: description ?? this.description,
        modelAsset: modelAsset,
        price: price ?? this.price,
        rating: rating,
        reviewCount: reviewCount,
        badgeLabel: badgeLabel,
        oldPrice: oldPrice,
        discountLabel: discountLabel,
        categoryTags: categoryTags,
        light: light,
        waterEveryDays: waterEveryDays,
        difficulty: difficulty,
        petSafe: petSafe,
        stock: stock ?? this.stock,
        approved: approved ?? this.approved,
      );

  String? get oldPriceLabel => oldPrice == null ? null : formatPrice(oldPrice!);

  bool matchesQuery(String query) {
    final String q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return name.toLowerCase().contains(q) ||
        nursery.toLowerCase().contains(q) ||
        description.ar.contains(q);
  }
}

String formatPrice(double value) => '\$${value.toStringAsFixed(2)}';

/// Orders over this total ship for free.
const double kFreeDeliveryFrom = 50;
const double kDeliveryFee = 5;

double deliveryFeeFor(double subtotal) =>
    subtotal == 0 || subtotal >= kFreeDeliveryFrom ? 0 : kDeliveryFee;

class CartLine {
  const CartLine({required this.product, required this.quantity});

  final StoreProduct product;
  final int quantity;

  double get total => product.price * quantity;
}

class StoreState {
  const StoreState({
    required this.products,
    required this.selectedCategory,
    required this.searchQuery,
    required this.wishlistedIds,
    required this.cartQuantities,
  });

  // TODO(data layer): load the catalogue from the backend.
  static const StoreState seeded = StoreState(
    products: kStoreProducts,
    selectedCategory: StoreCategory.allPlants,
    searchQuery: '',
    wishlistedIds: <String>{'olive-tree'},
    cartQuantities: <String, int>{
      'monstera': 1,
      'zz-plant': 1,
    },
  );

  final List<StoreProduct> products;
  final StoreCategory selectedCategory;
  final String searchQuery;
  final Set<String> wishlistedIds;
  final Map<String, int> cartQuantities;

  bool isWishlisted(String productId) => wishlistedIds.contains(productId);

  StoreProduct? productById(String id) {
    for (final p in products) {
      if (p.id == id) return p;
    }
    return null;
  }

  List<StoreProduct> get visibleProducts => <StoreProduct>[
        for (final StoreProduct product in products)
          if (product.approved)
            if ((selectedCategory == StoreCategory.allPlants ||
                    product.categoryTags.contains(selectedCategory)) &&
                product.matchesQuery(searchQuery))
              product,
      ];

  List<StoreProduct> get wishlist => <StoreProduct>[
        for (final p in products)
          if (wishlistedIds.contains(p.id)) p,
      ];

  List<CartLine> get cartLines => <CartLine>[
        for (final entry in cartQuantities.entries)
          if (productById(entry.key) case final StoreProduct p)
            CartLine(product: p, quantity: entry.value),
      ];

  int get cartItemCount =>
      cartQuantities.values.fold(0, (int sum, int qty) => sum + qty);

  double get cartTotal =>
      cartLines.fold(0.0, (double sum, CartLine line) => sum + line.total);

  StoreState copyWith({
    List<StoreProduct>? products,
    StoreCategory? selectedCategory,
    String? searchQuery,
    Set<String>? wishlistedIds,
    Map<String, int>? cartQuantities,
  }) {
    return StoreState(
      products: products ?? this.products,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      searchQuery: searchQuery ?? this.searchQuery,
      wishlistedIds: wishlistedIds ?? this.wishlistedIds,
      cartQuantities: cartQuantities ?? this.cartQuantities,
    );
  }
}

class StoreController extends Notifier<StoreState> {
  @override
  StoreState build() => StoreState.seeded;

  void setCategory(StoreCategory category) =>
      state = state.copyWith(selectedCategory: category);

  void onSearchChanged(String query) =>
      state = state.copyWith(searchQuery: query);

  void toggleWishlist(String productId) {
    final Set<String> next = Set<String>.of(state.wishlistedIds);
    if (!next.add(productId)) next.remove(productId);
    state = state.copyWith(wishlistedIds: next);
  }

  void addToCart(String productId, [int quantity = 1]) {
    final p = state.productById(productId);
    if (p == null || !p.approved) return;
    final Map<String, int> next = Map<String, int>.of(state.cartQuantities);
    next[productId] = (next[productId] ?? 0) + quantity;
    state = state.copyWith(cartQuantities: next);
  }

  /// Sets a line's quantity; zero or less removes it.
  void setQuantity(String productId, int quantity) {
    final Map<String, int> next = Map<String, int>.of(state.cartQuantities);
    if (quantity <= 0) {
      next.remove(productId);
    } else {
      next[productId] = quantity;
    }
    state = state.copyWith(cartQuantities: next);
  }

  void removeFromCart(String productId) => setQuantity(productId, 0);

  void clearCart() => state = state.copyWith(cartQuantities: <String, int>{});

  // ── Admin ──

  int _nextId = 1;

  void addProduct({
    required String name,
    required String nursery,
    required double price,
    required int stock,
    required String descriptionEn,
    required String descriptionAr,
    Set<StoreCategory> categories = const {},
    bool approved = true,
    String? imageAsset,
  }) {
    final product = StoreProduct(
      id: 'new-${_nextId++}',
      name: name,
      nursery: nursery,
      imageAsset: imageAsset ?? 'assets/images/store_nordic_pot.jpg',
      description: LocalizedText(en: descriptionEn, ar: descriptionAr),
      price: price,
      rating: 5,
      reviewCount: 0,
      badgeLabel: 'New',
      stock: stock,
      categoryTags: categories,
      approved: approved,
    );
    state = state.copyWith(products: [product, ...state.products]);
  }

  void updateProduct(String id, StoreProduct Function(StoreProduct) change) {
    state = state.copyWith(
      products: [
        for (final p in state.products)
          if (p.id == id) change(p) else p,
      ],
    );
  }

  void setApproved(String id, bool value) =>
      updateProduct(id, (p) => p.copyWith(approved: value));

  void removeProduct(String id) {
    final cart = Map<String, int>.of(state.cartQuantities)..remove(id);
    final wish = Set<String>.of(state.wishlistedIds)..remove(id);
    state = state.copyWith(
      products: [
        for (final p in state.products)
          if (p.id != id) p,
      ],
      cartQuantities: cart,
      wishlistedIds: wish,
    );
  }
}

final storeControllerProvider =
    NotifierProvider<StoreController, StoreState>(StoreController.new);

const List<StoreProduct> kStoreProducts = <StoreProduct>[
  StoreProduct(
    id: 'monstera',
    name: 'Monstera Deliciosa',
    nursery: 'GreenRoots Nursery',
    imageAsset: 'assets/images/store_monstera.jpg',
    modelAsset: 'assets/models/monstera_plant.glb',
    price: 34.00,
    oldPrice: 42.00,
    discountLabel: '-19%',
    rating: 4.9,
    reviewCount: 240,
    badgeLabel: 'Best Seller',
    categoryTags: <StoreCategory>{StoreCategory.indoor},
    light: PlantLight.indirect,
    waterEveryDays: 7,
    difficulty: PlantDifficulty.easy,
    petSafe: false,
    description: LocalizedText(
      en: 'The classic split-leaf plant. Fast growing and forgiving, it '
          'brings a jungle feel to any bright corner.',
      ar: 'نبتة الأوراق المشقوقة الكلاسيكية. سريعة النمو وسهلة العناية، '
          'وبتعطي أي زاوية مضيئة إحساس الغابة.',
    ),
  ),
  StoreProduct(
    id: 'zz-plant',
    name: 'ZZ Plant',
    nursery: 'Urban Jungle Co.',
    imageAsset: 'assets/images/store_zz_plant.jpg',
    modelAsset: 'assets/models/zz_plant_pot.glb',
    price: 28.00,
    rating: 4.8,
    reviewCount: 115,
    badgeLabel: 'Low Light',
    stock: 4,
    categoryTags: <StoreCategory>{StoreCategory.indoor, StoreCategory.lowLight},
    light: PlantLight.low,
    waterEveryDays: 14,
    difficulty: PlantDifficulty.easy,
    petSafe: false,
    description: LocalizedText(
      en: 'Glossy leaves that shrug off low light and missed waterings. '
          'Perfect for offices and first-time plant parents.',
      ar: 'أوراق لامعة بتتحمل الضوء الخفيف ونسيان السقاية. مثالية للمكاتب '
          'ولأول نبتة إلك.',
    ),
  ),
  StoreProduct(
    id: 'bird-of-paradise',
    name: 'Bird of Paradise',
    nursery: 'Flora Botanics',
    imageAsset: 'assets/images/store_bird_of_paradise.jpg',
    modelAsset: 'assets/models/bird_of_paradise.glb',
    price: 58.00,
    rating: 4.9,
    reviewCount: 88,
    badgeLabel: 'Statement',
    categoryTags: <StoreCategory>{StoreCategory.indoor, StoreCategory.outdoor},
    light: PlantLight.bright,
    waterEveryDays: 7,
    difficulty: PlantDifficulty.moderate,
    petSafe: false,
    description: LocalizedText(
      en: 'Tall, paddle-shaped leaves that make a bold statement. Loves '
          'sun and a little humidity.',
      ar: 'أوراق طويلة على شكل مجداف بتلفت النظر. بتحب الشمس وشوية رطوبة.',
    ),
  ),
  StoreProduct(
    id: 'peace-lily',
    name: 'Peace Lily',
    nursery: 'GreenRoots Nursery',
    imageAsset: 'assets/images/store_peace_lily.jpg',
    modelAsset: 'assets/models/peace_lily.glb',
    price: 24.00,
    rating: 4.7,
    reviewCount: 96,
    badgeLabel: 'Air Purifying',
    categoryTags: <StoreCategory>{
      StoreCategory.indoor,
      StoreCategory.lowLight,
      StoreCategory.airPurifying,
    },
    light: PlantLight.medium,
    waterEveryDays: 5,
    difficulty: PlantDifficulty.easy,
    petSafe: false,
    description: LocalizedText(
      en: 'White blooms and deep green leaves. It droops when thirsty, so '
          'it tells you exactly when to water.',
      ar: 'زهور بيضاء وأوراق خضراء غامقة. بتميل لما تعطش، فبتحكيلك بالضبط '
          'إمتى تسقيها.',
    ),
  ),
  StoreProduct(
    id: 'snake-plant',
    name: 'Snake Plant',
    nursery: 'Urban Jungle Co.',
    imageAsset: 'assets/images/snake_plant_laurentii.jpg',
    modelAsset: 'assets/models/snake_plant.glb',
    price: 26.00,
    rating: 4.8,
    reviewCount: 142,
    badgeLabel: 'Easy Care',
    categoryTags: <StoreCategory>{
      StoreCategory.indoor,
      StoreCategory.lowLight,
      StoreCategory.airPurifying,
    },
    light: PlantLight.low,
    waterEveryDays: 14,
    difficulty: PlantDifficulty.easy,
    petSafe: false,
    description: LocalizedText(
      en: 'Upright, sword-like leaves that clean the air and survive '
          'almost anything.',
      ar: 'أوراق منتصبة زي السيوف بتنقي الهوا وبتتحمل تقريباً كل إشي.',
    ),
  ),
  StoreProduct(
    id: 'cactus',
    name: 'Barrel Cactus',
    nursery: 'Desert Bloom Co.',
    imageAsset: 'assets/images/store_cactus.jpg',
    modelAsset: 'assets/models/cactus_pot.glb',
    price: 18.00,
    rating: 4.7,
    reviewCount: 73,
    badgeLabel: 'Low Water',
    categoryTags: <StoreCategory>{
      StoreCategory.indoor,
      StoreCategory.succulents,
    },
    light: PlantLight.bright,
    waterEveryDays: 21,
    difficulty: PlantDifficulty.easy,
    petSafe: true,
    description: LocalizedText(
      en: 'A round, golden-spined cactus for the sunniest windowsill. '
          'Water rarely.',
      ar: 'صبار دائري بأشواك ذهبية لأكثر شباك مشمس. اسقيه نادراً.',
    ),
  ),
  StoreProduct(
    id: 'succulent',
    name: 'Echeveria Succulent',
    nursery: 'Studio Ceramics',
    imageAsset: 'assets/images/store_succulent.jpg',
    modelAsset: 'assets/models/succulent_pot.glb',
    price: 16.00,
    rating: 4.9,
    reviewCount: 91,
    badgeLabel: 'Compact',
    categoryTags: <StoreCategory>{
      StoreCategory.indoor,
      StoreCategory.succulents,
      StoreCategory.petFriendly,
    },
    light: PlantLight.bright,
    waterEveryDays: 12,
    difficulty: PlantDifficulty.easy,
    petSafe: true,
    description: LocalizedText(
      en: 'A rosette of soft blue-green leaves in a hand-made pot. Small, '
          'neat and safe around pets.',
      ar: 'وردة من أوراق خضراء مزرقة بأصيص مصنوع يدوياً. صغيرة ومرتبة '
          'وآمنة للحيوانات.',
    ),
  ),
  StoreProduct(
    id: 'fiddle-leaf-fig',
    name: 'Fiddle Leaf Fig',
    nursery: 'Flora Botanics',
    imageAsset: 'assets/images/fiddle_leaf_fig.jpg',
    price: 45.00,
    rating: 4.9,
    reviewCount: 128,
    badgeLabel: 'Bright Light',
    categoryTags: <StoreCategory>{StoreCategory.indoor},
    light: PlantLight.bright,
    waterEveryDays: 7,
    difficulty: PlantDifficulty.moderate,
    petSafe: false,
    description: LocalizedText(
      en: 'Large violin-shaped leaves on a slim trunk. Give it steady light '
          'and keep it away from drafts.',
      ar: 'أوراق كبيرة على شكل كمان فوق ساق رفيعة. أعطيها ضوء ثابت وبعّدها '
          'عن تيارات الهوا.',
    ),
  ),
  StoreProduct(
    id: 'calathea-orbifolia',
    name: 'Calathea Orbifolia',
    nursery: 'GreenRoots Nursery',
    imageAsset: 'assets/images/calathea_orbifolia.jpg',
    price: 32.00,
    rating: 4.8,
    reviewCount: 85,
    badgeLabel: 'Pet Friendly',
    categoryTags: <StoreCategory>{
      StoreCategory.indoor,
      StoreCategory.petFriendly,
    },
    light: PlantLight.indirect,
    waterEveryDays: 4,
    difficulty: PlantDifficulty.expert,
    petSafe: true,
    description: LocalizedText(
      en: 'Round, silver-striped leaves that fold up at night. Likes humid '
          'air and soft, filtered light.',
      ar: 'أوراق دائرية بخطوط فضية بتنطوي بالليل. بتحب الهوا الرطب والضوء '
          'الناعم.',
    ),
  ),
  StoreProduct(
    id: 'olive-tree',
    name: 'Olive Tree',
    nursery: 'Jenin Olive Nursery',
    imageAsset: 'assets/images/olive_2.jpg',
    price: 68.00,
    rating: 5.0,
    reviewCount: 42,
    badgeLabel: 'Patio Ready',
    stock: 3,
    categoryTags: <StoreCategory>{StoreCategory.outdoor},
    light: PlantLight.bright,
    waterEveryDays: 10,
    difficulty: PlantDifficulty.easy,
    petSafe: true,
    description: LocalizedText(
      en: 'A young Nabali olive tree, the pride of Palestinian hills. Hardy, '
          'drought tolerant and happy in a big pot on a sunny balcony.',
      ar: 'شجرة زيتون نبالي صغيرة، فخر جبال فلسطين. قوية وبتتحمل العطش، '
          'وبتعيش مبسوطة بأصيص كبير على بلكونة مشمسة.',
    ),
  ),
  StoreProduct(
    id: 'neem-spray',
    name: 'Organic Neem Spray',
    nursery: 'Plant Care Essentials',
    imageAsset: 'assets/images/store_neem_spray.jpg',
    price: 14.50,
    rating: 4.9,
    reviewCount: 310,
    badgeLabel: 'Organic',
    description: LocalizedText(
      en: 'Cold-pressed neem oil spray. Treats leaf spots, mildew and common '
          'pests without harsh chemicals.',
      ar: 'بخاخ زيت النيم المعصور على البارد. بيعالج بقع الأوراق والبياض '
          'والحشرات الشائعة بدون كيماويات قاسية.',
    ),
  ),
  StoreProduct(
    id: 'nordic-pot',
    name: 'Nordic Pot (8")',
    nursery: 'Studio Ceramics',
    imageAsset: 'assets/images/store_nordic_pot.jpg',
    price: 22.00,
    rating: 5.0,
    reviewCount: 64,
    badgeLabel: 'Artisan',
    categoryTags: <StoreCategory>{StoreCategory.ceramics},
    description: LocalizedText(
      en: 'Hand-thrown ceramic pot with a drainage hole and saucer. Fits '
          'plants up to 20 cm wide.',
      ar: 'أصيص فخار مصنوع يدوياً مع فتحة تصريف وصحن. بيناسب نباتات لحد '
          '20 سم عرض.',
    ),
  ),
];
