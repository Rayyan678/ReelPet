class LevelDefinition {
  final int level;
  final int requiredTotalXp;
  final String title;
  final String unlockName;
  final String unlockCategory;
  final String unlockIcon;
  final int bonusCoins;

  const LevelDefinition({
    required this.level,
    required this.requiredTotalXp,
    required this.title,
    required this.unlockName,
    required this.unlockCategory,
    required this.unlockIcon,
    this.bonusCoins = 25,
  });

  static const List<LevelDefinition> allLevels = [
    LevelDefinition(
      level: 1,
      requiredTotalXp: 0,
      title: 'Novice Dreamer',
      unlockName: 'Focus Berries & Starter Wardrobe',
      unlockCategory: 'FOOD',
      unlockIcon: '🍓',
      bonusCoins: 0,
    ),
    LevelDefinition(
      level: 2,
      requiredTotalXp: 100,
      title: 'Mindful Seeker',
      unlockName: 'Magic Apple & 🕶️ Cool Shades',
      unlockCategory: 'GLASSES',
      unlockIcon: '🕶️',
      bonusCoins: 25,
    ),
    LevelDefinition(
      level: 3,
      requiredTotalXp: 250,
      title: 'Quiet Listener',
      unlockName: '🎀 Cute Bow',
      unlockCategory: 'NECK',
      unlockIcon: '🎀',
      bonusCoins: 30,
    ),
    LevelDefinition(
      level: 4,
      requiredTotalXp: 450,
      title: 'Apprentice Scholar',
      unlockName: '🎓 Scholar Cap & Cosmic Blue Background',
      unlockCategory: 'HAT',
      unlockIcon: '🎓',
      bonusCoins: 35,
    ),
    LevelDefinition(
      level: 5,
      requiredTotalXp: 700,
      title: 'Starlight Guardian',
      unlockName: 'Energy Crystal & 🧣 Cozy Scarf',
      unlockCategory: 'FOOD',
      unlockIcon: '💎',
      bonusCoins: 50,
    ),
    LevelDefinition(
      level: 6,
      requiredTotalXp: 1000,
      title: 'Keen Observer',
      unlockName: '👓 Reading Spectacles',
      unlockCategory: 'GLASSES',
      unlockIcon: '👓',
      bonusCoins: 50,
    ),
    LevelDefinition(
      level: 7,
      requiredTotalXp: 1350,
      title: 'Forest Wanderer',
      unlockName: '⭐ Star Pendant & Starlight Forest Background',
      unlockCategory: 'CHARM',
      unlockIcon: '⭐',
      bonusCoins: 60,
    ),
    LevelDefinition(
      level: 8,
      requiredTotalXp: 1750,
      title: 'Gentle Caretaker',
      unlockName: '🎩 Top Hat & Golden Cookie',
      unlockCategory: 'HAT',
      unlockIcon: '🎩',
      bonusCoins: 75,
    ),
    LevelDefinition(
      level: 9,
      requiredTotalXp: 2200,
      title: 'Amber Sentinel',
      unlockName: '📿 Amber Choker',
      unlockCategory: 'NECK',
      unlockIcon: '📿',
      bonusCoins: 80,
    ),
    LevelDefinition(
      level: 10,
      requiredTotalXp: 2700,
      title: 'Lumi Monarch',
      unlockName: '👑 Golden Crown & Sparkle Trail Effect',
      unlockCategory: 'HAT',
      unlockIcon: '👑',
      bonusCoins: 100,
    ),
    LevelDefinition(
      level: 11,
      requiredTotalXp: 3250,
      title: 'Celestial Sage',
      unlockName: 'Moon Fruit & Mystic Rune Aura Effect',
      unlockCategory: 'FOOD',
      unlockIcon: '🌙',
      bonusCoins: 100,
    ),
    LevelDefinition(
      level: 12,
      requiredTotalXp: 3850,
      title: 'Aether Tinkerer',
      unlockName: '🥽 Steampunk Goggles',
      unlockCategory: 'GLASSES',
      unlockIcon: '🥽',
      bonusCoins: 110,
    ),
    LevelDefinition(
      level: 13,
      requiredTotalXp: 4500,
      title: 'Sanctuary Keeper',
      unlockName: '🔮 Focus Rune Charm & Amethyst Shrine Background',
      unlockCategory: 'CHARM',
      unlockIcon: '🔮',
      bonusCoins: 125,
    ),
    LevelDefinition(
      level: 14,
      requiredTotalXp: 5200,
      title: 'Joyful Spirit',
      unlockName: '🥳 Party Hat & Confetti Glow Effect',
      unlockCategory: 'HAT',
      unlockIcon: '🥳',
      bonusCoins: 130,
    ),
    LevelDefinition(
      level: 15,
      requiredTotalXp: 5950,
      title: 'Diamond Luminary',
      unlockName: '💎 Diamond Monocle',
      unlockCategory: 'GLASSES',
      unlockIcon: '💎',
      bonusCoins: 150,
    ),
    LevelDefinition(
      level: 16,
      requiredTotalXp: 6750,
      title: 'Twilight Warden',
      unlockName: '💎 Amethyst Crystal Charm & Twilight Meadow Background',
      unlockCategory: 'CHARM',
      unlockIcon: '💎',
      bonusCoins: 160,
    ),
    LevelDefinition(
      level: 17,
      requiredTotalXp: 7600,
      title: 'Seraphic Protector',
      unlockName: '🪽 Celestial Halo & Feather Drift Effect',
      unlockCategory: 'HAT',
      unlockIcon: '🪽',
      bonusCoins: 175,
    ),
    LevelDefinition(
      level: 18,
      requiredTotalXp: 8500,
      title: 'Heart of Gold',
      unlockName: '💖 Heart of Vitality Charm',
      unlockCategory: 'CHARM',
      unlockIcon: '💖',
      bonusCoins: 200,
    ),
    LevelDefinition(
      level: 19,
      requiredTotalXp: 9450,
      title: 'Mystic Archmage',
      unlockName: '🧙 Wizard Hat & Aurora Borealis Background',
      unlockCategory: 'HAT',
      unlockIcon: '🧙',
      bonusCoins: 220,
    ),
    LevelDefinition(
      level: 20,
      requiredTotalXp: 10500,
      title: 'Eternal Starweaver',
      unlockName: '🌟 Mythic Archmage Cape & Rainbow Starlight Aura',
      unlockCategory: 'NECK',
      unlockIcon: '🌟',
      bonusCoins: 300,
    ),
  ];

  static LevelDefinition getLevelForXp(int xp) {
    LevelDefinition current = allLevels.first;
    for (final lvl in allLevels) {
      if (xp >= lvl.requiredTotalXp) {
        current = lvl;
      } else {
        break;
      }
    }
    return current;
  }

  static LevelDefinition? getNextLevel(int currentLevel) {
    for (final lvl in allLevels) {
      if (lvl.level == currentLevel + 1) return lvl;
    }
    return null;
  }
}
