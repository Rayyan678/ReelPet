import 'dart:math';

class DialogueGenerator {
  static final Random _random = Random();

  static String getMoodDialogue(String mood, String petName) {
    switch (mood.toUpperCase()) {
      case 'ECSTATIC':
        return [
          "I feel AMAZING! We're crushing screen time today! 🎉",
          "Focus level 1000! You're my favorite human! 💖",
          "Zero doomscrolls! Look at me dance! 🕺✨",
        ][_random.nextInt(3)];

      case 'HAPPY':
        return [
          "Feeling energetic and ready to guard your attention! 🐾",
          "A healthy feed-free day makes me smile! 😊",
          "Pat my head for bonus good vibes! ✨",
        ][_random.nextInt(3)];

      case 'WORRIED':
        return [
          "Psst... I sense a short-form video app lurking nearby! 👀",
          "Don't lose track of time in that endless feed! ⏳",
          "Remember: just 1 reel turns into 45 minutes! ⚠️",
        ][_random.nextInt(3)];

      case 'EXHAUSTED':
        return [
          "Ugh... so dizzy from all those swipe gestures... 😵‍💫",
          "My energy is dropping! Please close the video feed! 📉",
          "Give me some focus snacks to revive my stamina! 🍖",
        ][_random.nextInt(3)];

      case 'CRYING':
        return [
          "WAAAH! You've been doomscrolling too long! 😭💔",
          "I can't watch anymore! Close the app or I'll pass out! 💀",
          "Emergency intervention! Put down the screen! 🚨",
        ][_random.nextInt(3)];

      default:
        return "Standing by to keep you focused! 🛡️";
    }
  }

  static String getFeedReaction() {
    return [
      "Yummy! My tummy is happy! 🍖😋",
      "Delicious focus snack! +Energy restored! ⚡",
      "Nom nom nom! That hit the spot! 🐾",
    ][_random.nextInt(3)];
  }

  static String getPetReaction() {
    return [
      "*Purrs happily and wiggles tail* 💕",
      "That feels so nice! Happiness +15! 🥰",
      "Aww! I promise to guard your productivity! ✨",
    ][_random.nextInt(3)];
  }
}

