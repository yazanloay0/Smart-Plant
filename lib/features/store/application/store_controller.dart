import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/session/session_provider.dart';
import '../../../core/widgets/sp_image.dart';
import 'products_api.dart';

import '../../../core/models/localized_text.dart';
import '../../../core/models/plant_care.dart';

/// Kinds of products, in the order the store shows them.
enum StoreCategory {
  allPlants,
  rare,
  indoor,
  outdoor,
  trees,
  succulents,
  seeds,
  ceramics,
  tools,
  treatments,
  fertilizers,
  lowLight,
  petFriendly,
  airPurifying,
}

/// Plant problems a treatment product is for (products.treats on the
/// server). The plant doctor matches them to the diagnosis.
enum PlantProblem { fungus, pests, bacteria, rot, nutrients, water, sun }

/// One size (or weight) of a product, with its own price and stock.
class ProductVariant {
  const ProductVariant({
    required this.id,
    required this.label,
    required this.price,
    required this.stock,
    this.basePrice,
  });

  final String id;

  /// "صغير", "1 كغم", "20 متر"...
  final String label;

  /// What customers pay today (the product's offer already taken off).
  final double price;

  /// The price before any offer.
  final double? basePrice;
  final int stock;

  static ProductVariant fromJson(Map<String, dynamic> j) => ProductVariant(
        id: j['id'].toString(),
        label: j['label'] as String,
        price: (j['price'] as num).toDouble(),
        basePrice: (j['basePrice'] as num?)?.toDouble(),
        stock: (j['stock'] as num).toInt(),
      );
}

/// Cart key of a product, or of one of its sizes ("id::variantId").
String cartKey(String productId, [String? variantId]) =>
    variantId == null ? productId : '$productId::$variantId';

class StoreProduct {
  const StoreProduct({
    this.variants = const [],
    required this.id,
    required String name,
    this.nameAr,
    required this.nursery,
    this.companyLogo,
    this.companyId,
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
    this.treats = const <PlantProblem>{},
    this.basePrice,
    this.salePercent,
    this.saleEnds,
  }) : nameEn = name;

  /// The app's language, so [name] reads right ('ar' or 'en'). Set when
  /// the app builds.
  static String lang = 'ar';

  final String id;
  final String nameEn;

  /// Arabic name ("زيتون نبالي بلدي"); null when only the English is set.
  final String? nameAr;

  /// The name in the app's language.
  String get name =>
      lang == 'ar' && (nameAr?.isNotEmpty ?? false) ? nameAr! : nameEn;
  final String nursery;

  /// The selling company's logo ('/uploads/...'), when it has one.
  final String? companyLogo;

  /// The selling company (its page: /company/:id).
  final String? companyId;
  final String imageAsset;
  final LocalizedText description;
  final String? modelAsset;
  /// What the customer pays today (lower during a company offer).
  final double price;
  final double? oldPrice;

  /// The product's own price, without a running offer; null = [price].
  final double? basePrice;

  /// A company offer running today: its percent and last day.
  final int? salePercent;
  final DateTime? saleEnds;

  /// The price the company set (what forms edit).
  double get listPrice => basePrice ?? price;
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

  /// For treatments: the problems it helps with.
  final Set<PlantProblem> treats;

  /// Sizes or weights to choose from (empty: the product comes one way).
  final List<ProductVariant> variants;

  bool get hasVariants => variants.isNotEmpty;

  ProductVariant? variantById(String? id) {
    for (final v in variants) {
      if (v.id == id) return v;
    }
    return null;
  }

  /// The size picked when none was chosen: the first one in stock.
  ProductVariant? get defaultVariant {
    for (final v in variants) {
      if (v.stock > 0) return v;
    }
    return variants.isEmpty ? null : variants.first;
  }

  bool get isPlant => light != null;

  String get priceLabel => formatPrice(price);

  StoreProduct copyWith({
    String? name,
    String? nursery,
    double? price,
    int? stock,
    bool? approved,
    LocalizedText? description,
    Set<StoreCategory>? categoryTags,
    ProductCare? care,
    Set<PlantProblem>? treats,
    List<ProductVariant>? variants,
  }) =>
      StoreProduct(
        id: id,
        name: name ?? nameEn,
        nameAr: nameAr,
        nursery: nursery ?? this.nursery,
        companyLogo: companyLogo,
        companyId: companyId,
        imageAsset: imageAsset,
        description: description ?? this.description,
        modelAsset: modelAsset,
        price: price ?? this.price,
        rating: rating,
        reviewCount: reviewCount,
        badgeLabel: badgeLabel,
        oldPrice: oldPrice,
        discountLabel: discountLabel,
        categoryTags: categoryTags ?? this.categoryTags,
        light: care == null ? light : care.light,
        waterEveryDays: care == null ? waterEveryDays : care.waterEveryDays,
        difficulty: care == null ? difficulty : care.difficulty,
        petSafe: care == null ? petSafe : care.petSafe,
        stock: stock ?? this.stock,
        approved: approved ?? this.approved,
        treats: treats ?? this.treats,
        variants: variants ?? this.variants,
        basePrice: price == null ? basePrice : null,
        salePercent: salePercent,
        saleEnds: saleEnds,
      );

  String? get oldPriceLabel => oldPrice == null ? null : formatPrice(oldPrice!);

  ProductCare get care => ProductCare(
        light: light,
        waterEveryDays: waterEveryDays,
        difficulty: difficulty,
        petSafe: petSafe,
      );

  bool matchesQuery(String query) {
    final String q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return name.toLowerCase().contains(q) ||
        nursery.toLowerCase().contains(q) ||
        description.ar.contains(q);
  }
}

/// Care facts set in the product form. A null [light] means the product
/// isn't a plant (a pot, a spray), so it has no care guide.
class ProductCare {
  const ProductCare({
    this.light,
    this.waterEveryDays,
    this.difficulty,
    this.petSafe,
  });

  final PlantLight? light;
  final int? waterEveryDays;
  final PlantDifficulty? difficulty;
  final bool? petSafe;

  bool get isPlant => light != null;

  Map<String, dynamic> toJson() => {
        'light': light?.name,
        'waterEveryDays': isPlant ? waterEveryDays : null,
        'difficulty': isPlant ? difficulty?.name : null,
        'petSafe': isPlant ? petSafe : null,
      };
}

/// How the store list is ordered.
enum StoreSort { popular, priceLow, priceHigh, newest }

/// Price filter.
enum PriceBand { all, under25, from25to50, over50 }

/// Price band edges in shekels (the enum names are kept from before).
const double kPriceLow = 50;
const double kPriceHigh = 150;

/// Prices are in shekels: ₪35, ₪12.50 (no ".00" on whole shekels).
String formatPrice(double value) => value == value.roundToDouble()
    ? '₪${value.toStringAsFixed(0)}'
    : '₪${value.toStringAsFixed(2)}';

/// Orders over this total ship for free.
const double kFreeDeliveryFrom = 200;
const double kDeliveryFee = 15;

double deliveryFeeFor(double subtotal) =>
    subtotal == 0 || subtotal >= kFreeDeliveryFrom ? 0 : kDeliveryFee;

class CartLine {
  const CartLine({required this.product, required this.quantity, this.variant});

  final StoreProduct product;

  /// The size chosen, for a product that has sizes.
  final ProductVariant? variant;
  final int quantity;

  /// Key in the cart map (product id, or "id::variantId").
  String get key => cartKey(product.id, variant?.id);
  double get price => variant?.price ?? product.price;

  /// "كفوف زراعة · كبير"
  String get title =>
      variant == null ? product.name : '${product.name} · ${variant!.label}';
  int get stock => variant?.stock ?? product.stock;
  double get total => price * quantity;
}

class StoreState {
  const StoreState({
    required this.products,
    required this.selectedCategory,
    required this.searchQuery,
    required this.wishlistedIds,
    required this.cartQuantities,
    this.sort = StoreSort.popular,
    this.priceBand = PriceBand.all,
    this.light,
    this.difficulty,
  });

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

  // Filters from the pills above the list.
  final StoreSort sort;
  final PriceBand priceBand;

  /// Only plants for this light (null = any).
  final PlantLight? light;

  /// Only plants this easy (null = any).
  final PlantDifficulty? difficulty;

  bool get hasFilters =>
      priceBand != PriceBand.all || light != null || difficulty != null;

  bool _inPrice(double p) => switch (priceBand) {
        PriceBand.all => true,
        PriceBand.under25 => p < kPriceLow,
        PriceBand.from25to50 => p >= kPriceLow && p <= kPriceHigh,
        PriceBand.over50 => p > kPriceHigh,
      };

  bool isWishlisted(String productId) => wishlistedIds.contains(productId);

  StoreProduct? productById(String id) {
    for (final p in products) {
      if (p.id == id) return p;
    }
    return null;
  }

  List<StoreProduct> get visibleProducts {
    final list = <StoreProduct>[
      for (final product in products)
        if (product.approved &&
            (selectedCategory == StoreCategory.allPlants ||
                product.categoryTags.contains(selectedCategory)) &&
            product.matchesQuery(searchQuery) &&
            _inPrice(product.price) &&
            (light == null || product.light == light) &&
            (difficulty == null || product.difficulty == difficulty))
          product,
    ];
    // The server lists products oldest first, so newest = reversed order.
    final order = {for (final (i, p) in products.indexed) p.id: i};
    list.sort((a, b) => switch (sort) {
          StoreSort.popular =>
            (b.reviewCount * b.rating).compareTo(a.reviewCount * a.rating),
          StoreSort.priceLow => a.price.compareTo(b.price),
          StoreSort.priceHigh => b.price.compareTo(a.price),
          StoreSort.newest => order[b.id]!.compareTo(order[a.id]!),
        });
    return list;
  }

  List<StoreProduct> get wishlist => <StoreProduct>[
        for (final p in products)
          if (wishlistedIds.contains(p.id)) p,
      ];

  List<CartLine> get cartLines => <CartLine>[
        for (final entry in cartQuantities.entries)
          if (productById(entry.key.split('::').first)
              case final StoreProduct p)
            if (!entry.key.contains('::'))
              CartLine(product: p, quantity: entry.value)
            else if (p.variantById(entry.key.split('::').last)
                case final ProductVariant v)
              CartLine(product: p, variant: v, quantity: entry.value),
      ];

  /// How many of this product (all sizes) are in the cart.
  int inCart(String productId) => cartQuantities.entries
      .where((e) => e.key == productId || e.key.startsWith('$productId::'))
      .fold(0, (n, e) => n + e.value);

  int get cartItemCount =>
      cartQuantities.values.fold(0, (int sum, int qty) => sum + qty);

  double get cartTotal =>
      cartLines.fold(0.0, (double sum, CartLine line) => sum + line.total);

  static const Object _keep = Object();

  StoreState copyWith({
    List<StoreProduct>? products,
    StoreCategory? selectedCategory,
    String? searchQuery,
    Set<String>? wishlistedIds,
    Map<String, int>? cartQuantities,
    StoreSort? sort,
    PriceBand? priceBand,
    Object? light = _keep,
    Object? difficulty = _keep,
  }) {
    return StoreState(
      products: products ?? this.products,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      searchQuery: searchQuery ?? this.searchQuery,
      wishlistedIds: wishlistedIds ?? this.wishlistedIds,
      cartQuantities: cartQuantities ?? this.cartQuantities,
      sort: sort ?? this.sort,
      priceBand: priceBand ?? this.priceBand,
      light: identical(light, _keep) ? this.light : light as PlantLight?,
      difficulty: identical(difficulty, _keep)
          ? this.difficulty
          : difficulty as PlantDifficulty?,
    );
  }
}

class StoreController extends Notifier<StoreState> {
  /// True once the catalogue came from the server. Until then (or when the
  /// server is down) the store shows the built-in sample products.
  bool fromServer = false;

  @override
  StoreState build() {
    // Admins and companies also see products that wait for approval, so
    // reload when someone signs in or out.
    ref.listen<Session>(sessionProvider, (prev, next) {
      if (prev?.token != next.token) load();
    });
    Future.microtask(load);
    return StoreState.seeded;
  }

  String? get _token => ref.read(sessionProvider).token;

  /// Fetches the catalogue from the backend (GET /products).
  Future<void> load() async {
    final session = ref.read(sessionProvider);
    final staff =
        session.role == SessionRole.admin || session.role == SessionRole.vendor;
    try {
      final products = await ProductsApi.list(token: session.token, all: staff);
      fromServer = true;
      state = state.copyWith(products: products);
    } on ApiException catch (e) {
      debugPrint('Store: using sample products (${e.code}).');
    }
    // Favorites and cart belong to the customer's account.
    if (session.token == null || session.role != SessionRole.customer) return;
    try {
      final fav = await apiSend('GET', '/favorites', token: session.token);
      final cart = await apiSend('GET', '/cart', token: session.token);
      state = state.copyWith(
        wishlistedIds: {...(fav as List).cast<String>()},
        cartQuantities: {
          for (final e in (cart as Map<String, dynamic>).entries)
            e.key: (e.value as num).toInt(),
        },
      );
    } on ApiException catch (e) {
      debugPrint('Store: favorites/cart not loaded (${e.code}).');
    }
  }

  bool get _customerOnline =>
      fromServer &&
      _token != null &&
      ref.read(sessionProvider).role == SessionRole.customer;

  Timer? _cartTimer;

  /// Saves the cart a moment after the last change (PUT /cart).
  void _saveCart() {
    if (!_customerOnline) return;
    _cartTimer?.cancel();
    _cartTimer = Timer(const Duration(milliseconds: 600), () {
      apiSend('PUT', '/cart', token: _token, body: state.cartQuantities)
          .catchError((Object e) {
        debugPrint('Store: cart not saved ($e).');
        return null;
      });
    });
  }

  void setCategory(StoreCategory category) =>
      state = state.copyWith(selectedCategory: category);

  void onSearchChanged(String query) =>
      state = state.copyWith(searchQuery: query);

  void setSort(StoreSort v) => state = state.copyWith(sort: v);
  void setPriceBand(PriceBand v) => state = state.copyWith(priceBand: v);
  void setLight(PlantLight? v) => state = state.copyWith(light: v);
  void setDifficulty(PlantDifficulty? v) =>
      state = state.copyWith(difficulty: v);
  void clearFilters() => state = state.copyWith(
        priceBand: PriceBand.all,
        light: null,
        difficulty: null,
      );

  void toggleWishlist(String productId) {
    final Set<String> next = Set<String>.of(state.wishlistedIds);
    final added = next.add(productId);
    if (!added) next.remove(productId);
    state = state.copyWith(wishlistedIds: next);
    if (!_customerOnline) return;
    apiSend(added ? 'PUT' : 'DELETE', '/favorites/$productId', token: _token)
        .then((ids) => state =
            state.copyWith(wishlistedIds: {...(ids as List).cast<String>()}))
        .catchError((Object e) {
      debugPrint('Store: favorite not saved ($e).');
      return state;
    });
  }

  /// Adds to the cart, never more than what is in stock. Returns false
  /// when nothing more could be added (sold out, or all of it is already
  /// in the cart).
  ///
  /// A product with sizes goes in as [variantId], or its first size in
  /// stock when none is given.
  bool addToCart(String productId, [int quantity = 1, String? variantId]) {
    final p = state.productById(productId);
    if (p == null || !p.approved) return false;
    final v = p.hasVariants
        ? (p.variantById(variantId) ?? p.defaultVariant)
        : null;
    final stock = v?.stock ?? p.stock;
    if (stock <= 0) return false;
    final key = cartKey(productId, v?.id);
    final have = state.cartQuantities[key] ?? 0;
    if (have >= stock) return false;
    final Map<String, int> next = Map<String, int>.of(state.cartQuantities);
    next[key] = (have + quantity).clamp(1, stock);
    state = state.copyWith(cartQuantities: next);
    _saveCart();
    return true;
  }

  /// Sets a line's quantity (at most what is in stock); zero or less
  /// removes it.
  ///
  /// [key] is the cart key: the product id, or "id::variantId" for a size.
  void setQuantity(String key, int quantity) {
    final parts = key.split('::');
    final p = state.productById(parts.first);
    final stock = parts.length > 1
        ? p?.variantById(parts.last)?.stock
        : p?.stock;
    if (stock != null && quantity > stock) quantity = stock;
    final Map<String, int> next = Map<String, int>.of(state.cartQuantities);
    if (quantity <= 0) {
      next.remove(key);
    } else {
      next[key] = quantity;
    }
    state = state.copyWith(cartQuantities: next);
    _saveCart();
  }

  void removeFromCart(String key) => setQuantity(key, 0);

  void clearCart() {
    state = state.copyWith(cartQuantities: <String, int>{});
    _saveCart();
  }

  // ── Admin and companies ──
  // Changes show at once and are then saved on the server. If saving fails
  // the catalogue is reloaded, so the screen never shows something the
  // database doesn't have. Methods return an error code, or null when saved.

  int _nextId = 1;

  Future<String?> addProduct({
    required String name,
    required String nursery,
    required double price,
    required int stock,
    required String descriptionEn,
    required String descriptionAr,
    Set<StoreCategory> categories = const {},
    ProductCare care = const ProductCare(),
    Set<PlantProblem> treats = const {},
    bool approved = true,
    Uint8List? photo,
  }) async {
    final token = _token;
    if (fromServer && token != null) {
      try {
        final image =
            photo == null ? null : await ProductsApi.uploadPhoto(token, photo);
        final product = await ProductsApi.create(token, {
          'name': name,
          'company': nursery,
          'price': price,
          'stock': stock,
          'descriptionEn': descriptionEn,
          'descriptionAr': descriptionAr,
          'categories': [for (final c in categories) c.name],
          ...care.toJson(),
          'treats': [for (final t in treats) t.name],
          'approved': approved,
          if (image != null) 'imageAsset': image,
        });
        state = state.copyWith(products: [product, ...state.products]);
        return null;
      } on ApiException catch (e) {
        return e.code;
      }
    }

    // Offline demo: keep it on this device only.
    final product = StoreProduct(
      id: 'new-${_nextId++}',
      name: name,
      nursery: nursery,
      imageAsset: photo == null
          ? 'assets/images/store_nordic_pot.jpg'
          : registerUpload(photo),
      description: LocalizedText(en: descriptionEn, ar: descriptionAr),
      price: price,
      rating: 0,
      reviewCount: 0,
      badgeLabel: 'New',
      stock: stock,
      categoryTags: categories,
      approved: approved,
      light: care.light,
      waterEveryDays: care.waterEveryDays,
      difficulty: care.difficulty,
      petSafe: care.petSafe,
      treats: treats,
    );
    state = state.copyWith(products: [product, ...state.products]);
    return null;
  }

  /// [sync] false changes only this device (used for the stock that a
  /// customer's order takes, until orders are saved on the server too).
  Future<String?> updateProduct(
    String id,
    StoreProduct Function(StoreProduct) change, {
    bool sync = true,
  }) async {
    final before = state.productById(id);
    if (before == null) return 'not_found';
    final after = change(before);
    state = state.copyWith(
      products: [
        for (final p in state.products)
          if (p.id == id) after else p,
      ],
    );
    final token = _token;
    if (!sync || !fromServer || token == null) return null;
    try {
      final saved = await ProductsApi.update(token, id, {
        'name': after.name,
        if (after.nursery != before.nursery) 'company': after.nursery,
        // Unchanged price: send the product's own one, not today's offer.
        'price': after.price == before.price ? before.listPrice : after.price,
        'stock': after.stock,
        'descriptionEn': after.description.en,
        'descriptionAr': after.description.ar,
        'categories': [for (final c in after.categoryTags) c.name],
        ...after.care.toJson(),
        'treats': [for (final t in after.treats) t.name],
        if (after.approved != before.approved) 'approved': after.approved,
      });
      state = state.copyWith(
        products: [
          for (final p in state.products)
            if (p.id == id) saved else p,
        ],
      );
      return null;
    } on ApiException catch (e) {
      await load();
      return e.code;
    }
  }

  Future<String?> setApproved(String id, bool value) =>
      updateProduct(id, (p) => p.copyWith(approved: value));

  Future<String?> removeProduct(String id) async {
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
    final token = _token;
    if (!fromServer || token == null) return null;
    try {
      await ProductsApi.delete(token, id);
      return null;
    } on ApiException catch (e) {
      await load();
      return e.code;
    }
  }
}

final storeControllerProvider =
    NotifierProvider<StoreController, StoreState>(StoreController.new);

const List<StoreProduct> kStoreProducts = <StoreProduct>[
  StoreProduct(
    id: 'monstera',
    name: 'Monstera Deliciosa',
    nameAr: 'مونستيرا ديليسيوسا',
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
          'وتمنح أي زاوية مضيئة طابع الغابة.',
    ),
  ),
  StoreProduct(
    id: 'zz-plant',
    name: 'ZZ Plant',
    nameAr: 'زاميا (ZZ)',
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
      ar: 'أوراق لامعة تتحمل الإضاءة الخافتة وتأخر الري. مثالية للمكاتب '
          'ولمن يقتني نبتته الأولى.',
    ),
  ),
  StoreProduct(
    id: 'bird-of-paradise',
    name: 'Bird of Paradise',
    nameAr: 'عصفور الجنة (ستريليتزيا)',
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
      ar: 'أوراق طويلة لافتة على شكل مجداف. تحب الشمس وقليلاً من الرطوبة.',
    ),
  ),
  StoreProduct(
    id: 'peace-lily',
    name: 'Peace Lily',
    nameAr: 'سباثيفيلم (زنبق السلام)',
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
      ar: 'زهور بيضاء وأوراق خضراء داكنة. تنحني أوراقها عند العطش، فتُعلمك بدقة '
          'بموعد ريّها.',
    ),
  ),
  StoreProduct(
    id: 'snake-plant',
    name: 'Snake Plant',
    nameAr: 'سانسيفيريا (لسان الحماة)',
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
      ar: 'أوراق منتصبة كالسيوف تنقّي الهواء وتتحمل معظم الظروف.',
    ),
  ),
  StoreProduct(
    id: 'cactus',
    name: 'Barrel Cactus',
    nameAr: 'صبار برميلي',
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
      ar: 'صبار كروي بأشواك ذهبية يناسب النوافذ المشمسة. يُروى نادراً.',
    ),
  ),
  StoreProduct(
    id: 'succulent',
    name: 'Echeveria Succulent',
    nameAr: 'إشيفيريا (نبتة عصارية)',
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
      ar: 'وردة من أوراق خضراء مائلة إلى الزرقة في أصيص مصنوع يدوياً. صغيرة ومرتبة '
          'وآمنة للحيوانات.',
    ),
  ),
  StoreProduct(
    id: 'fiddle-leaf-fig',
    name: 'Fiddle Leaf Fig',
    nameAr: 'فيكس ليراتا (التين الكماني)',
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
      ar: 'أوراق كبيرة على شكل كمان فوق ساق رفيعة. وفّر لها ضوءاً ثابتاً وأبعدها '
          'عن تيارات الهواء.',
    ),
  ),
  StoreProduct(
    id: 'calathea-orbifolia',
    name: 'Calathea Orbifolia',
    nameAr: 'كالاثيا أوربيفوليا',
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
      ar: 'أوراق دائرية بخطوط فضية تنطوي ليلاً. تحب الهواء الرطب والضوء '
          'الناعم.',
    ),
  ),
  StoreProduct(
    id: 'olive-tree',
    name: 'Olive Tree',
    nameAr: 'شجرة زيتون',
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
      ar: 'شجرة زيتون نبالي صغيرة، فخر جبال فلسطين. قوية وتتحمل العطش، '
          'وتنمو جيداً في أصيص كبير على شرفة مشمسة.',
    ),
  ),
  StoreProduct(
    id: 'neem-spray',
    name: 'Organic Neem Spray',
    nameAr: 'بخاخ زيت النيم العضوي',
    nursery: 'Plant Care Essentials',
    imageAsset: 'icon:spray',
    price: 14.50,
    rating: 4.9,
    reviewCount: 310,
    badgeLabel: 'Organic',
    treats: {PlantProblem.pests, PlantProblem.fungus},
    categoryTags: <StoreCategory>{StoreCategory.treatments},
    description: LocalizedText(
      en: 'Cold-pressed neem oil spray. Treats leaf spots, mildew and common '
          'pests without harsh chemicals.',
      ar: 'بخاخ زيت النيم المعصور على البارد. يعالج بقع الأوراق والبياض '
          'والحشرات الشائعة بدون كيماويات قاسية.',
    ),
  ),
  StoreProduct(
    id: 'nordic-pot',
    name: 'Nordic Pot (8")',
    nameAr: 'أصيص نوردك (8 إنش)',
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
      ar: 'أصيص فخاري مصنوع يدوياً مع فتحة تصريف وصحن. يناسب النباتات حتى '
          'عرض 20 سم.',
    ),
  ),
];
