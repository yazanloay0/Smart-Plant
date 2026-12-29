import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/session/session_provider.dart';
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

  static const StoreState empty = StoreState(
    products: <StoreProduct>[],
    selectedCategory: StoreCategory.allPlants,
    searchQuery: '',
    wishlistedIds: <String>{},
    cartQuantities: <String, int>{},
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
  /// True once the catalogue came from the server.
  bool fromServer = false;

  @override
  StoreState build() {
    ref.listen<Session>(sessionProvider, (prev, next) {
      if (prev?.token == next.token) return;
      // The cart and favorites belong to the account that left.
      if (prev?.token != null && prev?.userId != next.userId) {
        _leaveAccount(prev!.token!);
      }
      load();
    });
    Future.microtask(load);
    return StoreState.empty;
  }

  String? get _token => ref.read(sessionProvider).token;

  void _leaveAccount(String token) {
    // A change made just before signing out is still saved.
    if (_cartTimer?.isActive ?? false) {
      _cartTimer!.cancel();
      _putCart(token, state.cartQuantities);
    }
    _cartUnsaved = false;
    _cartChange++;
    state = state.copyWith(
      wishlistedIds: <String>{},
      cartQuantities: <String, int>{},
    );
  }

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
      debugPrint('Store: not loaded (${e.code}).');
    }
    // Favorites and cart belong to the customer's account.
    if (session.token == null || session.role != SessionRole.customer) return;
    final change = _cartChange;
    try {
      final fav = await apiSend('GET', '/favorites', token: session.token);
      final cart = await apiSend('GET', '/cart', token: session.token);
      // Someone else signed in while this was loading.
      if (_token != session.token) return;
      // A cart changed here meanwhile is newer than what the server sent.
      final keepCart = _cartUnsaved || change != _cartChange;
      state = state.copyWith(
        wishlistedIds: {...(fav as List).cast<String>()},
        cartQuantities: keepCart
            ? null
            : {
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

  int _cartChange = 0;
  bool _cartUnsaved = false;

  Future<void> _putCart(String? token, Map<String, int> cart) async {
    final change = _cartChange;
    try {
      await apiSend('PUT', '/cart', token: token, body: cart);
    } catch (e) {
      debugPrint('Store: cart not saved ($e).');
    }
    if (change == _cartChange) _cartUnsaved = false;
  }

  /// Saves the cart a moment after the last change (PUT /cart).
  void _saveCart() {
    if (!_customerOnline) return;
    _cartTimer?.cancel();
    _cartChange++;
    _cartUnsaved = true;
    _cartTimer = Timer(const Duration(milliseconds: 600),
        () => _putCart(_token, state.cartQuantities));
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

  /// Empties the cart, on the server too before it returns.
  Future<void> clearCart() async {
    _cartTimer?.cancel();
    _cartChange++;
    state = state.copyWith(cartQuantities: <String, int>{});
    if (!_customerOnline) return;
    _cartUnsaved = true;
    await _putCart(_token, const {});
  }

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
    if (token == null) return 'no_token';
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

  Future<String?> updateProduct(
    String id,
    StoreProduct Function(StoreProduct) change,
  ) async {
    final token = _token;
    if (token == null) return 'no_token';
    final before = state.productById(id);
    if (before == null) return 'not_found';
    final after = change(before);
    state = state.copyWith(
      products: [
        for (final p in state.products)
          if (p.id == id) after else p,
      ],
    );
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
    final token = _token;
    if (token == null) return 'no_token';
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
