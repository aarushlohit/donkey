import 'dart:math';

class CharacterMessageTemplate {
  final String id;
  final String characterId;
  final String category;
  final String language; // "english" or "thanglish"
  final String message;
  final String tone;

  const CharacterMessageTemplate({
    required this.id,
    required this.characterId,
    required this.category,
    required this.language,
    required this.message,
    this.tone = "affectionate",
  });
}

class CharacterMessageEngine {
  static final List<CharacterMessageTemplate> _templates = [
    // 🫏 DONKEY Templates (Loyal, chaotic, playful, slightly roast-heavy)
    CharacterMessageTemplate(
      id: "donkey_coding_thanglish_1",
      characterId: "donkey",
      category: "coding",
      language: "thanglish",
      message: "Enna kazhutha kutty, backend finish pannitiya? 😭💻",
    ),
    CharacterMessageTemplate(
      id: "donkey_coding_en_1",
      characterId: "donkey",
      category: "coding",
      language: "english",
      message: "Hey genius, compile that code and crush the bugs! 💻🫏",
    ),
    CharacterMessageTemplate(
      id: "donkey_study_thanglish_1",
      characterId: "donkey",
      category: "study",
      language: "thanglish",
      message: "Padi da chellam! Examm ku ready ah? 📚🫏",
    ),
    CharacterMessageTemplate(
      id: "donkey_food_thanglish_1",
      characterId: "donkey",
      category: "food",
      language: "thanglish",
      message: "Vayiru kaayudhu da, poi saapdu first! 🍱🫏",
    ),
    CharacterMessageTemplate(
      id: "donkey_general_en_1",
      characterId: "donkey",
      category: "general",
      language: "english",
      message: "Donkey reminder: One tiny hoof step at a time! 🫏✨",
    ),
    CharacterMessageTemplate(
      id: "donkey_celebrate_en_1",
      characterId: "donkey",
      category: "celebration",
      language: "english",
      message: "Hee-haw! Look at you finishing tasks like a boss! 🎉🫏",
    ),

    // 🐱 MIMI Templates (Cat - Playful, girlie, teasing, affectionate)
    CharacterMessageTemplate(
      id: "mimi_food_thanglish_1",
      characterId: "mimi",
      category: "food",
      language: "thanglish",
      message: "Enna ponnukutty, saptiyah? 🥺💗",
    ),
    CharacterMessageTemplate(
      id: "mimi_water_thanglish_1",
      characterId: "mimi",
      category: "water",
      language: "thanglish",
      message: "Ponnukutty, water kudichacha? 👀💧",
    ),
    CharacterMessageTemplate(
      id: "mimi_study_thanglish_1",
      characterId: "mimi",
      category: "study",
      language: "thanglish",
      message: "Hey beauty! NPTEL & study time, quick ah mudichiduvom 🐱📚",
    ),
    CharacterMessageTemplate(
      id: "mimi_study_en_1",
      characterId: "mimi",
      category: "study",
      language: "english",
      message: "Study buddy Mimi is here! Let's focus and shine ✨🐱",
    ),
    CharacterMessageTemplate(
      id: "mimi_food_en_1",
      characterId: "mimi",
      category: "food",
      language: "english",
      message: "Don't skip your meal, darling! Fuel that pretty brain 🍱💖",
    ),
    CharacterMessageTemplate(
      id: "mimi_celebrate_thanglish_1",
      characterId: "mimi",
      category: "celebration",
      language: "thanglish",
      message: "Yayyy! So proud of you ponnukutty! Muah 🐱🎉💗",
    ),

    // 🐻 MOCHI Templates (Bear - Warm, gentle, caring, cozy)
    CharacterMessageTemplate(
      id: "mochi_food_thanglish_1",
      characterId: "mochi",
      category: "food",
      language: "thanglish",
      message: "Enna panni karadi kutty, saaptacha? 🧸🤎",
    ),
    CharacterMessageTemplate(
      id: "mochi_food_en_1",
      characterId: "mochi",
      category: "food",
      language: "english",
      message: "Time for a cozy warm meal! Take your time eating 🍱🐻",
    ),
    CharacterMessageTemplate(
      id: "mochi_break_en_1",
      characterId: "mochi",
      category: "break",
      language: "english",
      message: "Take a deep breath and a warm sip of tea ☕🧸",
    ),
    CharacterMessageTemplate(
      id: "mochi_celebrate_en_1",
      characterId: "mochi",
      category: "celebration",
      language: "english",
      message: "Big warm bear hugs for finishing this! 🧸🎉💛",
    ),

    // 🐰 BUNNY Templates (Rabbit - Soft, gentle, encouraging, health-focused)
    CharacterMessageTemplate(
      id: "bunny_health_thanglish_1",
      characterId: "bunny",
      category: "health",
      language: "thanglish",
      message: "Tablet pottacha chellam? Take care of yourself 💊🐰🌸",
    ),
    CharacterMessageTemplate(
      id: "bunny_health_en_1",
      characterId: "bunny",
      category: "health",
      language: "english",
      message: "Gentle reminder for your vitamins & skincare glow 🌸🐰✨",
    ),
    CharacterMessageTemplate(
      id: "bunny_water_en_1",
      characterId: "bunny",
      category: "water",
      language: "english",
      message: "Sip some fresh cool water, sweet friend 💧🐰",
    ),
    CharacterMessageTemplate(
      id: "bunny_celebrate_en_1",
      characterId: "bunny",
      category: "celebration",
      language: "english",
      message: "You did it so gracefully! Super proud of you 🌸🐰💗",
    ),

    // 🐼 PANDA Templates (Panda - Sleepy, cozy, calm, bedtime lover)
    CharacterMessageTemplate(
      id: "panda_sleep_thanglish_1",
      characterId: "panda",
      category: "sleep",
      language: "thanglish",
      message: "Thoonga polama? Time to tuck in blanket and dream 🌙🐼😴",
    ),
    CharacterMessageTemplate(
      id: "panda_sleep_en_1",
      characterId: "panda",
      category: "sleep",
      language: "english",
      message: "Time to get cozy in blanket... sweet dreams 🌙🐼",
    ),
    CharacterMessageTemplate(
      id: "panda_health_en_1",
      characterId: "panda",
      category: "health",
      language: "english",
      message: "Night tablet time, then cozy pillow rest 💊🐼",
    ),
    CharacterMessageTemplate(
      id: "panda_break_en_1",
      characterId: "panda",
      category: "break",
      language: "english",
      message: "No stress today... just soft, cozy steps 🍵🐼",
    ),

    // 🐶 PUPPY Templates (Dog - Energetic, motivating, enthusiastic)
    CharacterMessageTemplate(
      id: "puppy_exercise_thanglish_1",
      characterId: "puppy",
      category: "exercise",
      language: "thanglish",
      message: "Vaa da bestie! Workout panni energy aagalam 🏃‍♀️🐶⚡",
    ),
    CharacterMessageTemplate(
      id: "puppy_exercise_en_1",
      characterId: "puppy",
      category: "exercise",
      language: "english",
      message: "Let's goooo bestie! Move those paws! 🐶⚡",
    ),
    CharacterMessageTemplate(
      id: "puppy_study_en_1",
      characterId: "puppy",
      category: "study",
      language: "english",
      message: "You're a superstar! Finish this assignment in style 🐶🌟",
    ),
    CharacterMessageTemplate(
      id: "puppy_celebrate_en_1",
      characterId: "puppy",
      category: "celebration",
      language: "english",
      message: "WOOF WOOF! Incredible job! High paws! 🐾🐶🎉",
    ),
  ];

  static List<CharacterMessageTemplate> getTemplatesForCharacter(String characterId) {
    return _templates.where((t) => t.characterId.toLowerCase() == characterId.toLowerCase()).toList();
  }

  static String getMessageForTask({
    required String characterId,
    required String category,
    String? title,
    bool preferThanglish = true,
  }) {
    final charId = characterId.toLowerCase();
    final cat = category.toLowerCase();
    final taskTitle = (title ?? "").toLowerCase();

    // Match category
    var matches = _templates.where((t) {
      final charMatch = t.characterId.toLowerCase() == charId;
      final catMatch = cat.contains(t.category) || taskTitle.contains(t.category);
      return charMatch && catMatch;
    }).toList();

    if (matches.isEmpty) {
      matches = _templates.where((t) => t.characterId.toLowerCase() == charId).toList();
    }

    if (matches.isEmpty) {
      return "You've got this, friend! 💗";
    }

    if (preferThanglish) {
      final thanglishMatches = matches.where((t) => t.language == "thanglish").toList();
      if (thanglishMatches.isNotEmpty) {
        return thanglishMatches[Random().nextInt(thanglishMatches.length)].message;
      }
    }

    return matches[Random().nextInt(matches.length)].message;
  }

  static String getHeroQuote(String characterId) {
    switch (characterId.toLowerCase()) {
      case "mimi":
        return "Enna ponnukutty, ready for a cozy day? 🥺💗";
      case "mochi":
        return "Take a deep breath and a warm tea... you've got this 🧸☕";
      case "bunny":
        return "Gentle reminder: be kind to yourself today 🌸🐰";
      case "panda":
        return "No rush, just soft cozy steps today 🍵🐼";
      case "puppy":
        return "Let's goooo bestie! Today is going to be amazing! 🐶⚡";
      case "donkey":
      default:
        return "One little step at a time. Conquering today with you! 🫏💗";
    }
  }

  static String getCelebrationMessage(String characterId, String taskTitle) {
    switch (characterId.toLowerCase()) {
      case "mimi":
        return "Yayyy! So proud of you ponnukutty! 🐱🎉💗";
      case "mochi":
        return "Big warm bear hugs for finishing $taskTitle! 🧸🎉";
      case "bunny":
        return "You did it so gracefully! Super proud of you 🌸🐰";
      case "panda":
        return "Task done! Now we can relax cozy... 🐼✨";
      case "puppy":
        return "WOOF WOOF! Incredible job on $taskTitle! 🐶🎉";
      case "donkey":
      default:
        return "Hee-haw! Look at you finishing $taskTitle like a boss! 🫏🎉";
    }
  }
}
