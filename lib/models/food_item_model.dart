class FoodItem {
  final String id;
  final String name;
  final String icon;
  final int cost;
  final int hungerRestore;
  final int energyRestore;
  final int happinessRestore;
  final int xpReward;
  final String description;
  final int unlockLevel;

  const FoodItem({
    required this.id,
    required this.name,
    required this.icon,
    required this.cost,
    required this.hungerRestore,
    required this.energyRestore,
    required this.happinessRestore,
    required this.xpReward,
    required this.description,
    this.unlockLevel = 1,
  });

  static const List<FoodItem> defaultFoods = [
    FoodItem(
      id: 'focus_berry',
      name: 'Focus Berry',
      icon: '🍓',
      cost: 10,
      hungerRestore: 20,
      energyRestore: 15,
      happinessRestore: 10,
      xpReward: 10,
      description: 'A plump tart berry harvested from the focus orchard. Restores a quick burst of energy.',
      unlockLevel: 1,
    ),
    FoodItem(
      id: 'magic_apple',
      name: 'Magic Apple',
      icon: '🍎',
      cost: 25,
      hungerRestore: 35,
      energyRestore: 25,
      happinessRestore: 20,
      xpReward: 25,
      description: 'An enchanted crisp apple that sparkles with revitalizing morning starlight.',
      unlockLevel: 2,
    ),
    FoodItem(
      id: 'energy_crystal',
      name: 'Energy Crystal',
      icon: '💎',
      cost: 40,
      hungerRestore: 15,
      energyRestore: 50,
      happinessRestore: 15,
      xpReward: 30,
      description: 'A pure crystallised mana shard that fills Lumi\'s antennae with electric vitality.',
      unlockLevel: 5,
    ),
    FoodItem(
      id: 'golden_cookie',
      name: 'Golden Cookie',
      icon: '🍪',
      cost: 60,
      hungerRestore: 40,
      energyRestore: 30,
      happinessRestore: 40,
      xpReward: 50,
      description: 'Freshly baked with honeycomb and stardust. Brings pure bliss and happiness.',
      unlockLevel: 8,
    ),
    FoodItem(
      id: 'moon_fruit',
      name: 'Moon Fruit',
      icon: '🌙',
      cost: 80,
      hungerRestore: 50,
      energyRestore: 45,
      happinessRestore: 50,
      xpReward: 75,
      description: 'A mythical celestial pear that glows under the moon. Maximizes all of Lumi\'s spirits.',
      unlockLevel: 11,
    ),
  ];

  static FoodItem? findById(String id) {
    for (final food in defaultFoods) {
      if (food.id == id) return food;
    }
    return null;
  }
}
