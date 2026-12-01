class PetModel {
  final String id;
  final String name;
  final String characterId; // 'dino', 'kitty', 'bear', 'sloth'
  final int level;
  final int xp;
  final int health; // 0 - 100
  final int hunger; // 0 - 100 (100 = full)
  final int energy; // 0 - 100 (100 = full)
  final int happiness; // 0 - 100
  final String mood; // 'ECSTATIC', 'HAPPY', 'WORRIED', 'EXHAUSTED', 'CRYING'
  final int focusCoins; // Earned by saving screen time
  final String equippedHat;
  final String equippedColor;
  final int totalSavedMinutes;
  final DateTime lastCaredTime;

  PetModel({
    required this.id,
    required this.name,
    this.characterId = 'dino',
    this.level = 1,
    this.xp = 0,
    this.health = 100,
    this.hunger = 90,
    this.energy = 90,
    this.happiness = 90,
    this.mood = 'HAPPY',
    this.focusCoins = 50,
    this.equippedHat = 'None',
    this.equippedColor = 'Default',
    this.totalSavedMinutes = 0,
    DateTime? lastCaredTime,
  }) : lastCaredTime = lastCaredTime ?? DateTime.now();

  PetModel copyWith({
    String? id,
    String? name,
    String? characterId,
    int? level,
    int? xp,
    int? health,
    int? hunger,
    int? energy,
    int? happiness,
    String? mood,
    int? focusCoins,
    String? equippedHat,
    String? equippedColor,
    int? totalSavedMinutes,
    DateTime? lastCaredTime,
  }) {
    return PetModel(
      id: id ?? this.id,
      name: name ?? this.name,
      characterId: characterId ?? this.characterId,
      level: level ?? this.level,
      xp: xp ?? this.xp,
      health: health != null ? health.clamp(0, 100) : this.health,
      hunger: hunger != null ? hunger.clamp(0, 100) : this.hunger,
      energy: energy != null ? energy.clamp(0, 100) : this.energy,
      happiness: happiness != null ? happiness.clamp(0, 100) : this.happiness,
      mood: mood ?? this.mood,
      focusCoins: focusCoins ?? this.focusCoins,
      equippedHat: equippedHat ?? this.equippedHat,
      equippedColor: equippedColor ?? this.equippedColor,
      totalSavedMinutes: totalSavedMinutes ?? this.totalSavedMinutes,
      lastCaredTime: lastCaredTime ?? this.lastCaredTime,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'characterId': characterId,
      'level': level,
      'xp': xp,
      'health': health,
      'hunger': hunger,
      'energy': energy,
      'happiness': happiness,
      'mood': mood,
      'focusCoins': focusCoins,
      'equippedHat': equippedHat,
      'equippedColor': equippedColor,
      'totalSavedMinutes': totalSavedMinutes,
      'lastCaredTime': lastCaredTime.toIso8601String(),
    };
  }

  factory PetModel.fromJson(Map<String, dynamic> json) {
    return PetModel(
      id: json['id'] as String? ?? 'pet_primary',
      name: json['name'] as String? ?? 'Reelz',
      characterId: json['characterId'] as String? ?? 'dino',
      level: json['level'] as int? ?? 1,
      xp: json['xp'] as int? ?? 0,
      health: json['health'] as int? ?? 100,
      hunger: json['hunger'] as int? ?? 85,
      energy: json['energy'] as int? ?? 90,
      happiness: json['happiness'] as int? ?? 90,
      mood: json['mood'] as String? ?? 'HAPPY',
      focusCoins: json['focusCoins'] as int? ?? 50,
      equippedHat: json['equippedHat'] as String? ?? 'None',
      equippedColor: json['equippedColor'] as String? ?? 'Default',
      totalSavedMinutes: json['totalSavedMinutes'] as int? ?? 0,
      lastCaredTime: json['lastCaredTime'] != null
          ? DateTime.parse(json['lastCaredTime'] as String)
          : DateTime.now(),
    );
  }

  static PetModel initial() {
    return PetModel(
      id: 'pet_primary',
      name: 'Reelz',
      characterId: 'dino',
      level: 1,
      xp: 0,
      health: 100,
      hunger: 90,
      energy: 90,
      happiness: 95,
      mood: 'HAPPY',
      focusCoins: 60,
    );
  }
}

