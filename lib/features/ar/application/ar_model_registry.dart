abstract final class ArModelRegistry {
  static const String defaultModel = 'assets/models/monstera_plant.glb';

  static const Map<String, String> _byProductId = <String, String>{
    'monstera': 'assets/models/monstera_plant.glb',
    'zz-plant': 'assets/models/zz_plant_pot.glb',
    'bird-of-paradise': 'assets/models/bird_of_paradise.glb',
    'peace-lily': 'assets/models/peace_lily.glb',
    'snake-plant': 'assets/models/snake_plant.glb',
    'cactus': 'assets/models/cactus_pot.glb',
    'succulent': 'assets/models/succulent_pot.glb',
  };

  static String? assetFor(String productId) => _byProductId[productId];
}
