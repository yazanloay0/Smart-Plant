import 'package:flutter_riverpod/flutter_riverpod.dart';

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

class StoreProduct {
  const StoreProduct({
    required this.id,
    required this.name,
    required this.nursery,
    required this.imageAsset,
    this.modelAsset,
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

  final String nursery;
  final String imageAsset;

  final String? modelAsset;

  final double price;

  final double? oldPrice;

  final String? discountLabel;
  final double rating;
  final int reviewCount;

  final String badgeLabel;

  final Set<StoreCategory> categoryTags;

  String get priceLabel => '\$${price.toStringAsFixed(2)}';

  String? get oldPriceLabel =>
      oldPrice == null ? null : '\$${oldPrice!.toStringAsFixed(2)}';

  bool matchesQuery(String query) {
    final String q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return name.toLowerCase().contains(q) || nursery.toLowerCase().contains(q);
  }
}

class StoreState {
  const StoreState({
    required this.products,
    required this.selectedCategory,
    required this.searchQuery,
    required this.wishlistedIds,
    required this.cartQuantities,
  });

  static const StoreState seeded = StoreState(
    products: <StoreProduct>[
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
        modelAsset: 'assets/models/bird_of_paradise.glb',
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

  final Map<String, int> cartQuantities;

  bool isWishlisted(String productId) => wishlistedIds.contains(productId);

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

  String get cartCountLabel =>
      '$cartItemCount ${cartItemCount == 1 ? 'item' : 'items'} in cart';

  String get cartTotalLabel => '\$${cartTotal.toStringAsFixed(2)} total';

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

  void addToCart(String productId) {
    final Map<String, int> next = Map<String, int>.of(state.cartQuantities);
    next[productId] = (next[productId] ?? 0) + 1;
    state = state.copyWith(cartQuantities: next);
  }
}

final storeControllerProvider =
    NotifierProvider<StoreController, StoreState>(StoreController.new);
