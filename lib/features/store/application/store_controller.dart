import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Store tab categories - the exact chip row from the
/// `smart_planet_plant_store_marketplace` mock. The application layer stays
/// Material-free: chips map each category to its icon in the presentation.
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

/// Human copy for the chip row, straight from the mock.
extension StoreCategoryLabel on StoreCategory {
  String get label => switch (this) {
        StoreCategory.allPlants => 'All Plants',
        StoreCategory.indoor => 'Indoor',
        StoreCategory.lowLight => 'Low Light',
        StoreCategory.petFriendly => 'Pet Friendly',
        StoreCategory.airPurifying => 'Air Purifying',
        StoreCategory.succulents => 'Succulents',
        StoreCategory.outdoor => 'Outdoor',
        StoreCategory.ceramics => 'Ceramics',
      };
}

/// One card of the "Featured Botanicals" grid.
///
/// Hand-rolled immutable model (no freezed), same convention as the home
/// module's models. Prices are doubles so the cart bar can re-derive its
/// total; the presentation formats them back to "$34.00".
class StoreProduct {
  const StoreProduct({
    required this.id,
    required this.name,
    required this.nursery,
    required this.imageAsset,
    required this.price,
    required this.rating,
    required this.reviewCount,
    required this.badgeLabel,
    this.oldPrice,
    this.discountLabel,
    this.categoryTags = const <StoreCategory>{},
  });

  final String id;
  final String name;

  /// Small brand line above the name, e.g. "GreenRoots Nursery".
  final String nursery;
  final String imageAsset;

  /// Current price in dollars - formatted as "$34.00" on the card.
  final double price;

  /// Struck-through original price, when the mock shows one (-19% row).
  final double? oldPrice;

  /// e.g. "-19%", rendered as a second chip on the discounted card.
  final String? discountLabel;
  final double rating;
  final int reviewCount;

  /// Corner chip copy from the mock: "Best Seller", "Low Light", ...
  final String badgeLabel;

  /// Which category chips surface this product. Empty = "All Plants" only,
  /// which is honest for care gear (Neem Spray) that is not a plant kind.
  final Set<StoreCategory> categoryTags;

  String get priceLabel => '\$${price.toStringAsFixed(2)}';

  String? get oldPriceLabel =>
      oldPrice == null ? null : '\$${oldPrice!.toStringAsFixed(2)}';

  bool matchesQuery(String query) {
    final String q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return name.toLowerCase().contains(q) ||
        nursery.toLowerCase().contains(q);
  }
}

/// Immutable store state for the Store tab.
///
/// The cart seed reproduces the mock's sticky bar exactly: "2 items in cart"
/// and "$62.00 total" = Monstera ($34.00) + ZZ Plant ($28.00).
class StoreState {
  const StoreState({
    required this.products,
    required this.selectedCategory,
    required this.searchQuery,
    required this.wishlistedIds,
    required this.cartQuantities,
  });

  /// Seed mirrors the mock grid top-to-bottom (badges, nurseries, ratings,
  /// review counts and prices all verbatim).
  static const StoreState seeded = StoreState(
    products: <StoreProduct>[
      StoreProduct(
        id: 'monstera',
        name: 'Monstera Deliciosa',
        nursery: 'GreenRoots Nursery',
        imageAsset: 'assets/images/store_monstera.jpg',
        price: 34.00,
        oldPrice: 42.00,
        discountLabel: '-19%',
        rating: 4.9,
        reviewCount: 240,
        badgeLabel: 'Best Seller',
        categoryTags: <StoreCategory>{StoreCategory.indoor},
      ),
      StoreProduct(
        id: 'zz-plant',
        name: 'ZZ Plant',
        nursery: 'Urban Jungle Co.',
        imageAsset: 'assets/images/store_zz_plant.jpg',
        price: 28.00,
        rating: 4.8,
        reviewCount: 115,
        badgeLabel: 'Low Light',
        categoryTags: <StoreCategory>{
          StoreCategory.indoor,
          StoreCategory.lowLight,
        },
      ),
      StoreProduct(
        id: 'bird-of-paradise',
        name: 'Bird of Paradise',
        nursery: 'Flora Botanics',
        imageAsset: 'assets/images/store_bird_of_paradise.jpg',
        price: 58.00,
        rating: 4.9,
        reviewCount: 88,
        badgeLabel: 'Statement',
        categoryTags: <StoreCategory>{
          StoreCategory.indoor,
          StoreCategory.outdoor,
        },
      ),
      StoreProduct(
        id: 'peace-lily',
        name: 'Peace Lily',
        nursery: 'GreenRoots Nursery',
        imageAsset: 'assets/images/store_peace_lily.jpg',
        price: 24.00,
        rating: 4.7,
        reviewCount: 96,
        badgeLabel: 'Air Purifying',
        categoryTags: <StoreCategory>{
          StoreCategory.indoor,
          StoreCategory.lowLight,
          StoreCategory.airPurifying,
        },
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
      ),
    ],
    selectedCategory: StoreCategory.allPlants,
    searchQuery: '',
    wishlistedIds: <String>{},
    cartQuantities: <String, int>{
      'monstera': 1,
      'zz-plant': 1,
    },
  );

  final List<StoreProduct> products;
  final StoreCategory selectedCategory;
  final String searchQuery;
  final Set<String> wishlistedIds;

  /// Product id -> units in cart. Drives the sticky cart bar and the header
  /// badge; both re-derive from this one map.
  final Map<String, int> cartQuantities;

  bool isWishlisted(String productId) => wishlistedIds.contains(productId);

  /// Category + search combined filter. "All Plants" skips the tag check;
  /// empty-tags products (care gear) surface only under All Plants.
  List<StoreProduct> get visibleProducts => <StoreProduct>[
        for (final StoreProduct product in products)
          if ((selectedCategory == StoreCategory.allPlants ||
                  product.categoryTags.contains(selectedCategory)) &&
              product.matchesQuery(searchQuery))
            product,
      ];

  int get cartItemCount =>
      cartQuantities.values.fold(0, (int sum, int qty) => sum + qty);

  double get cartTotal => <double>[
        for (final MapEntry<String, int> entry in cartQuantities.entries)
          for (final StoreProduct product in products)
            if (product.id == entry.key) product.price * entry.value,
      ].fold(0.0, (double sum, double value) => sum + value);

  /// Sticky bar copy with plural handling ("2 items in cart" / "1 item").
  String get cartCountLabel =>
      '$cartItemCount ${cartItemCount == 1 ? 'item' : 'items'} in cart';

  String get cartTotalLabel => '\$${cartTotal.toStringAsFixed(2)} total';

  /// Grid section counter ("6 items" / "1 item"), derived live so filters
  /// and search stay honest instead of the mock's static "124 items".
  String get itemsCountLabel =>
      '${visibleProducts.length} ${visibleProducts.length == 1 ? 'item' : 'items'}';

  StoreState copyWith({
    StoreCategory? selectedCategory,
    String? searchQuery,
    Set<String>? wishlistedIds,
    Map<String, int>? cartQuantities,
  }) {
    return StoreState(
      products: products,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      searchQuery: searchQuery ?? this.searchQuery,
      wishlistedIds: wishlistedIds ?? this.wishlistedIds,
      cartQuantities: cartQuantities ?? this.cartQuantities,
    );
  }
}

/// Store controller: category chips, search, hearts and the cart all mutate
/// this one state object; the screen stays a pure reflection of it.
class StoreController extends Notifier<StoreState> {
  @override
  StoreState build() => StoreState.seeded;

  void setCategory(StoreCategory category) =>
      state = state.copyWith(selectedCategory: category);

  void onSearchChanged(String query) =>
      state = state.copyWith(searchQuery: query);

  /// Heart toggle on a product card (same contract as the home carousel).
  void toggleWishlist(String productId) {
    final Set<String> next = Set<String>.of(state.wishlistedIds);
    if (!next.add(productId)) next.remove(productId);
    state = state.copyWith(wishlistedIds: next);
  }

  /// The dark "+" on a card bumps that product's quantity, and the cart
  /// bar's count/total re-derive on the same frame.
  void addToCart(String productId) {
    final Map<String, int> next = Map<String, int>.of(state.cartQuantities);
    next[productId] = (next[productId] ?? 0) + 1;
    state = state.copyWith(cartQuantities: next);
  }
}

/// camelCase + `Provider` suffix - naming convention enforced by the blueprint.
final storeControllerProvider =
    NotifierProvider<StoreController, StoreState>(StoreController.new);
