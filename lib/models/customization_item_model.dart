enum CustomizationCategory {
  hat,
  glasses,
  neck,
  charm,
  effect,
  background;

  String get displayName {
    switch (this) {
      case CustomizationCategory.hat:
        return 'Hats';
      case CustomizationCategory.glasses:
        return 'Eyewear';
      case CustomizationCategory.neck:
        return 'Neckwear';
      case CustomizationCategory.charm:
        return 'Charms';
      case CustomizationCategory.effect:
        return 'Auras';
      case CustomizationCategory.background:
        return 'Backdrops';
    }
  }

  String get icon {
    switch (this) {
      case CustomizationCategory.hat:
        return '👑';
      case CustomizationCategory.glasses:
        return '🕶️';
      case CustomizationCategory.neck:
        return '🎀';
      case CustomizationCategory.charm:
        return '🔮';
      case CustomizationCategory.effect:
        return '✨';
      case CustomizationCategory.background:
        return '🖼️';
    }
  }
}

class CustomizationItem {
  final String id;
  final String name;
  final CustomizationCategory category;
  final String icon;
  final int cost;
  final int unlockLevel;
  final String description;

  const CustomizationItem({
    required this.id,
    required this.name,
    required this.category,
    required this.icon,
    this.cost = 0,
    this.unlockLevel = 1,
    required this.description,
  });

  static const List<CustomizationItem> allItems = [
    // --- HATS ---
    CustomizationItem(
      id: 'hat_none',
      name: 'None',
      category: CustomizationCategory.hat,
      icon: '🚫',
      cost: 0,
      unlockLevel: 1,
      description: 'Lumi\'s natural, adorable fluffy ears without headwear.',
    ),
    CustomizationItem(
      id: 'hat_scholar',
      name: 'Scholar Cap',
      category: CustomizationCategory.hat,
      icon: '🎓',
      cost: 50,
      unlockLevel: 4,
      description: 'Given to scholarly pets who value learning over mindless scrolling.',
    ),
    CustomizationItem(
      id: 'hat_tophat',
      name: 'Top Hat',
      category: CustomizationCategory.hat,
      icon: '🎩',
      cost: 80,
      unlockLevel: 8,
      description: 'An elegant vintage silk hat suited for distinguished focus masters.',
    ),
    CustomizationItem(
      id: 'hat_crown',
      name: 'Golden Crown',
      category: CustomizationCategory.hat,
      icon: '👑',
      cost: 150,
      unlockLevel: 10,
      description: 'Radiant polished gold studded with royal rubies and starlight sapphire.',
    ),
    CustomizationItem(
      id: 'hat_party',
      name: 'Party Hat',
      category: CustomizationCategory.hat,
      icon: '🥳',
      cost: 70,
      unlockLevel: 14,
      description: 'Festive celebrations for reaching milestone focus achievements!',
    ),
    CustomizationItem(
      id: 'hat_halo',
      name: 'Celestial Halo',
      category: CustomizationCategory.hat,
      icon: '🪽',
      cost: 200,
      unlockLevel: 17,
      description: 'A floating ring of golden divine starlight hovering gently above Lumi.',
    ),
    CustomizationItem(
      id: 'hat_wizard',
      name: 'Wizard Hat',
      category: CustomizationCategory.hat,
      icon: '🧙',
      cost: 250,
      unlockLevel: 19,
      description: 'Deep indigo cone embroidered with shimmering silver constellations.',
    ),

    // --- GLASSES / EYEWEAR ---
    CustomizationItem(
      id: 'glasses_none',
      name: 'None',
      category: CustomizationCategory.glasses,
      icon: '🚫',
      cost: 0,
      unlockLevel: 1,
      description: 'Clear, wide curious eyes unobstructed.',
    ),
    CustomizationItem(
      id: 'glasses_shades',
      name: 'Cool Shades',
      category: CustomizationCategory.glasses,
      icon: '🕶️',
      cost: 40,
      unlockLevel: 2,
      description: 'Dark-tinted sunglasses that block out distracting screen glare.',
    ),
    CustomizationItem(
      id: 'glasses_spectacles',
      name: 'Reading Spectacles',
      category: CustomizationCategory.glasses,
      icon: '👓',
      cost: 65,
      unlockLevel: 6,
      description: 'Wire-rimmed round glasses giving Lumi a studious, wise appearance.',
    ),
    CustomizationItem(
      id: 'glasses_goggles',
      name: 'Steampunk Goggles',
      category: CustomizationCategory.glasses,
      icon: '🥽',
      cost: 120,
      unlockLevel: 12,
      description: 'Brass-rimmed adventurer goggles fitted with magnifying quartz lenses.',
    ),
    CustomizationItem(
      id: 'glasses_monocle',
      name: 'Diamond Monocle',
      category: CustomizationCategory.glasses,
      icon: '💎',
      cost: 180,
      unlockLevel: 15,
      description: 'A luxurious gemstone lens tied with an ornate silver chain.',
    ),

    // --- NECK ACCESSORIES ---
    CustomizationItem(
      id: 'neck_none',
      name: 'None',
      category: CustomizationCategory.neck,
      icon: '🚫',
      cost: 0,
      unlockLevel: 1,
      description: 'Free neckline showing off Lumi\'s soft lavender fur.',
    ),
    CustomizationItem(
      id: 'neck_bow',
      name: 'Cute Bow',
      category: CustomizationCategory.neck,
      icon: '🎀',
      cost: 35,
      unlockLevel: 3,
      description: 'A cheerful pink satin ribbon tied in a neat little knot.',
    ),
    CustomizationItem(
      id: 'neck_scarf',
      name: 'Cozy Scarf',
      category: CustomizationCategory.neck,
      icon: '🧣',
      cost: 75,
      unlockLevel: 5,
      description: 'Warm knitted woolen scarf to keep Lumi cozy on chilly mornings.',
    ),
    CustomizationItem(
      id: 'neck_choker',
      name: 'Amber Choker',
      category: CustomizationCategory.neck,
      icon: '📿',
      cost: 95,
      unlockLevel: 9,
      description: 'Beaded golden amber that glows softly when Lumi is happy.',
    ),
    CustomizationItem(
      id: 'neck_cape',
      name: 'Archmage Cape',
      category: CustomizationCategory.neck,
      icon: '🌟',
      cost: 300,
      unlockLevel: 20,
      description: 'Flowing regal mantle woven from pure starlight and ancient runes.',
    ),

    // --- CHARMS ---
    CustomizationItem(
      id: 'charm_dawn',
      name: 'Amulet of Dawn',
      category: CustomizationCategory.charm,
      icon: '✨',
      cost: 0,
      unlockLevel: 1,
      description: 'Lumi\'s heirloom amulet pulsing with warm sunlight gold energy.',
    ),
    CustomizationItem(
      id: 'charm_star',
      name: 'Star Pendant',
      category: CustomizationCategory.charm,
      icon: '⭐',
      cost: 60,
      unlockLevel: 7,
      description: 'Fallen meteorite core shining with radiant cosmic blue light.',
    ),
    CustomizationItem(
      id: 'charm_rune',
      name: 'Focus Rune',
      category: CustomizationCategory.charm,
      icon: '🔮',
      cost: 110,
      unlockLevel: 13,
      description: 'Mystic carved obsidian stone channeling calm mindfulness.',
    ),
    CustomizationItem(
      id: 'charm_amethyst',
      name: 'Amethyst Crystal',
      category: CustomizationCategory.charm,
      icon: '💎',
      cost: 160,
      unlockLevel: 16,
      description: 'Deep royal purple crystal that harmonizes with Lumi\'s rest aura.',
    ),
    CustomizationItem(
      id: 'charm_heart',
      name: 'Heart of Vitality',
      category: CustomizationCategory.charm,
      icon: '💖',
      cost: 220,
      unlockLevel: 18,
      description: 'Glowing ruby pendant that beats gently in rhythm with Lumi\'s breath.',
    ),

    // --- VISUAL EFFECTS / AURAS ---
    CustomizationItem(
      id: 'effect_none',
      name: 'None',
      category: CustomizationCategory.effect,
      icon: '🚫',
      cost: 0,
      unlockLevel: 1,
      description: 'Clean classic appearance without floating aura particles.',
    ),
    CustomizationItem(
      id: 'effect_sparkle',
      name: 'Sparkle Trail',
      category: CustomizationCategory.effect,
      icon: '✨',
      cost: 90,
      unlockLevel: 10,
      description: 'Glittering stardust specks that gently drift around Lumi.',
    ),
    CustomizationItem(
      id: 'effect_rune',
      name: 'Mystic Rune Aura',
      category: CustomizationCategory.effect,
      icon: '🔮',
      cost: 140,
      unlockLevel: 11,
      description: 'Ethereal arcane glyphs floating in orbit around Lumi\'s body.',
    ),
    CustomizationItem(
      id: 'effect_confetti',
      name: 'Confetti Glow',
      category: CustomizationCategory.effect,
      icon: '🎉',
      cost: 100,
      unlockLevel: 14,
      description: 'Bright playful party flakes falling softly like magical snow.',
    ),
    CustomizationItem(
      id: 'effect_feathers',
      name: 'Feather Drift',
      category: CustomizationCategory.effect,
      icon: '🪶',
      cost: 175,
      unlockLevel: 17,
      description: 'Floating luminous feathers shedding from Lumi\'s wings.',
    ),
    CustomizationItem(
      id: 'effect_rainbow',
      name: 'Rainbow Starlight',
      category: CustomizationCategory.effect,
      icon: '🌈',
      cost: 280,
      unlockLevel: 20,
      description: 'Dazzling chromatic aura that cycles through spectrum colors.',
    ),

    // --- BACKGROUNDS ---
    CustomizationItem(
      id: 'bg_chamber',
      name: 'Cozy Chamber',
      category: CustomizationCategory.background,
      icon: '🏡',
      cost: 0,
      unlockLevel: 1,
      description: 'A warm violet-lit chamber with plush cushions and soft ambient glow.',
    ),
    CustomizationItem(
      id: 'bg_cosmic',
      name: 'Cosmic Blue',
      category: CustomizationCategory.background,
      icon: '🌌',
      cost: 50,
      unlockLevel: 4,
      description: 'Deep midnight space filled with distant spiral galaxies and nebulae.',
    ),
    CustomizationItem(
      id: 'bg_forest',
      name: 'Starlight Forest',
      category: CustomizationCategory.background,
      icon: '🌲',
      cost: 85,
      unlockLevel: 7,
      description: 'A tranquil enchanted grove illuminated by glowing bioluminescent mushrooms.',
    ),
    CustomizationItem(
      id: 'bg_shrine',
      name: 'Amethyst Shrine',
      category: CustomizationCategory.background,
      icon: '🏛️',
      cost: 130,
      unlockLevel: 13,
      description: 'Ancient crystalline sanctuary resonating with serene frequencies.',
    ),
    CustomizationItem(
      id: 'bg_meadow',
      name: 'Twilight Meadow',
      category: CustomizationCategory.background,
      icon: '🌸',
      cost: 170,
      unlockLevel: 16,
      description: 'Rolling violet hills speckled with fireflies and blossoming dream lilies.',
    ),
    CustomizationItem(
      id: 'bg_aurora',
      name: 'Aurora Borealis',
      category: CustomizationCategory.background,
      icon: '✨',
      cost: 260,
      unlockLevel: 19,
      description: 'Vibrant northern curtain lights dancing across a starry polar sky.',
    ),
  ];

  static CustomizationItem? findById(String id) {
    for (final item in allItems) {
      if (item.id == id) return item;
    }
    return null;
  }

  static List<CustomizationItem> getByCategory(CustomizationCategory category) {
    return allItems.where((item) => item.category == category).toList();
  }
}
