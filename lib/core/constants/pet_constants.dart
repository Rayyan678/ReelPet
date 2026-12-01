class PetCharacterProfile {
  final String id;
  final String name;
  final String species;
  final String emoji;
  final String description;
  final int unlockCost;

  const PetCharacterProfile({
    required this.id,
    required this.name,
    required this.species,
    required this.emoji,
    required this.description,
    this.unlockCost = 0,
  });
}

class PetConstants {
  static const List<PetCharacterProfile> characters = [
    PetCharacterProfile(
      id: 'dino',
      name: 'Reelz',
      species: 'Chibi T-Rex',
      emoji: '🦖',
      description: 'A pocket dino with big appetite for focus and tiny tolerance for doomscrolling.',
      unlockCost: 0,
    ),
    PetCharacterProfile(
      id: 'kitty',
      name: 'Byte',
      species: 'Cyber Cat',
      emoji: '🐱',
      description: 'Paws at your screen whenever you scroll past your reel limit.',
      unlockCost: 100,
    ),
    PetCharacterProfile(
      id: 'bear',
      name: 'Pochi',
      species: 'Boba Bear',
      emoji: '🧸',
      description: 'A cozy guardian who gets sleepy when you waste hours on feeds.',
      unlockCost: 250,
    ),
    PetCharacterProfile(
      id: 'sloth',
      name: 'Nova',
      species: 'Astro Sloth',
      emoji: '🦥',
      description: 'Master of taking it slow. Ironically despises fast vertical swipes.',
      unlockCost: 500,
    ),
  ];

  static const List<String> availableHats = [
    'None',
    '🎓 Scholar Cap',
    '👑 Golden Crown',
    '🕶️ Cool Shades',
    '🎩 Top Hat',
    '🥳 Party Hat',
    '🎀 Cute Bow',
  ];

  static const List<String> doomscrollWarnings = [
    "Hey! My batteries are depleting fast! 🔋",
    "You just swiped 15 videos in 2 minutes! 😵‍💫",
    "Put the phone down and let's go outside! 🌳",
    "Doomscrolling hurts my heart! Stop! 💔",
    "One more reel and I'm fainting! 💀",
    "Focus on real life! You got this! ✨",
  ];
}

