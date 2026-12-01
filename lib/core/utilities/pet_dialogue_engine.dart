import 'dart:math';

enum PetDialogueContext {
  greetingMorning,
  greetingDay,
  greetingNight,
  feeding,
  hungerLow,
  sleepStart,
  sleeping,
  wakingUp,
  focusStart,
  focusComplete,
  resistanceIntervention,
  breakReminder,
  levelUp,
  achievementUnlocked,
  petting,
  lowEnergy,
  happyIdle,
}

class PetDialogueEngine {
  static final Random _random = Random();

  static const Map<PetDialogueContext, List<String>> _dialogueBank = {
    PetDialogueContext.greetingMorning: [
      '✨ "Good morning, friend! The starlight runes are shimmering softly today."',
      '🌅 "Rise and shine! Ready to make today mindful and wonderful?"',
      '🔮 "The morning breeze feels peaceful. I\'m so glad you\'re here!"',
      '🌱 "A fresh day! Let\'s cherish real moments together."',
    ],
    PetDialogueContext.greetingDay: [
      '✨ "Hello there! Keeping a steady rhythm today?"',
      '🔮 "Taking things one step at a time. You\'re doing great!"',
      '💫 "The sunlight feels lovely on my wings today."',
      '🌿 "Hope your day is treating you gently and kindly."',
    ],
    PetDialogueContext.greetingNight: [
      '🌙 "Evening is here! A great time to rest our eyes and slow down."',
      '✨ "The night sky is glowing. Remember to unwind before sleep, friend."',
      '🌌 "Starlight feels calmest at night. Sweet dreams soon!"',
      '💤 "Peaceful evening vibes... Take time to relax your mind."',
    ],
    PetDialogueContext.feeding: [
      '🍓 "Mmm! That was so delicious, thank you!"',
      '✨ "Nom nom! My magical energy feels completely topped up!"',
      '💖 "Yum! That treat tasted like sweet starlight and honey."',
      '⭐ "Lumi purrs happily! My tummy is wonderfully full."',
    ],
    PetDialogueContext.hungerLow: [
      '🍃 "My tummy is rumbling softly... Got a berry to spare?"',
      '🍓 "Feeling a little peckish! A quick treat would restore my glow."',
      '✨ "A little snack from the pantry would make my day!"',
    ],
    PetDialogueContext.sleepStart: [
      '💤 "Zzz... Resting my wings now. Call me when you need me..."',
      '🌙 "Curling up for a peaceful nap. Sweet dreams, friend!"',
      '🔮 "Powering down my runes into a gentle slumber..."',
    ],
    PetDialogueContext.sleeping: [
      '💤 "Zzz... Soft purring sounds... Recharging mana..."',
      '🌙 "Dreaming of floating starlight clouds... Zzz..."',
      '✨ "...peaceful resting... Zzz..."',
    ],
    PetDialogueContext.wakingUp: [
      '✨ "Yaaawn! That was a wonderful nap! I feel so refreshed!"',
      '🌟 "Good to be awake! My energy wings are fluttering happily!"',
      '💖 "I feel revitalized! Ready for our next focus adventure!"',
    ],
    PetDialogueContext.focusStart: [
      '⏳ "Focus mode engaged! I\'ll keep quiet and guard your time."',
      '🔮 "Let\'s stay present! Deep breaths and steady focus."',
      '✨ "You\'ve got this! Real life progress happens right here."',
    ],
    PetDialogueContext.focusComplete: [
      '🎉 "Woohoo! You completed your focus session! I\'m so proud of you!"',
      '🌟 "Brilliant job! You stayed strong and earned some focus coins!"',
      '✨ "Fantastic mindfulness! My starlight runes are dancing with joy!"',
    ],
    PetDialogueContext.resistanceIntervention: [
      '👀 "Just a gentle nudge! You\'re currently in an active focus session."',
      '💡 "Lumi notices a reel app opened. Remember your goal for today!"',
      '🌿 "Take a slow breath. Is this what you want to spend your time on?"',
    ],
    PetDialogueContext.breakReminder: [
      '🍵 "Phew! My wings are feeling a bit heavy. How about a quick breather?"',
      '🌿 "You\'ve been swiping for a while. Let\'s stretch and rest your eyes!"',
      '✨ "Mindful break time! Even small pauses work wonders for the mind."',
    ],
    PetDialogueContext.levelUp: [
      '⭐ "LEVEL UP! Look at us grow together! New items unlocked!"',
      '🌟 "Incredible! My magical aura expanded to a whole new level!"',
      '🎉 "We leveled up! Check the wardrobe for your new rewards!"',
    ],
    PetDialogueContext.achievementUnlocked: [
      '🏆 "Achievement unlocked! You are truly a master of mindfulness!"',
      '✨ "A milestone reached! Check out your shiny trophy!"',
    ],
    PetDialogueContext.petting: [
      '💖 "Lumi leans into your hand with a gentle, warm purr."',
      '✨ "Hehe! That tickles my fluffy ears! (+Friendship)"',
      '🥰 "Lumi\'s crystal antennae twitch with pure delight!"',
      '💫 "Soft fluttering wings! Lumi feels so cherished."',
    ],
    PetDialogueContext.lowEnergy: [
      '🥱 "I\'m feeling quite weary... How about we take a nap soon?"',
      '🔋 "Energy is running low... Resting or a snack would help me lots."',
    ],
    PetDialogueContext.happyIdle: [
      '✨ "I feel wonderful today! Staying mindful feels magical."',
      '🔮 "Remember: life outside the screen is where the real magic happens."',
      '🌈 "Fluttering softly by your side. You\'re doing great today!"',
      '💫 "Balance in all things! Thank you for taking good care of me."',
    ],
  };

  static String getDialogue(PetDialogueContext context) {
    final list = _dialogueBank[context];
    if (list == null || list.isEmpty) {
      return '✨ "Lumi is happily fluttering by your side!"';
    }
    return list[_random.nextInt(list.length)];
  }

  static PetDialogueContext getGreetingForHour(int hour) {
    if (hour >= 5 && hour < 12) {
      return PetDialogueContext.greetingMorning;
    } else if (hour >= 12 && hour < 18) {
      return PetDialogueContext.greetingDay;
    } else {
      return PetDialogueContext.greetingNight;
    }
  }
}
