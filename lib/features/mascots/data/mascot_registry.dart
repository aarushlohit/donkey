import 'package:donkey/features/mascots/domain/models/mascot_asset.dart';
import 'package:donkey/features/mascots/domain/models/mascot_profile.dart';
import 'package:donkey/core/constants/app_colors.dart';

class MascotRegistry {
  static MascotProfile getById(String id) {
    switch (id.toLowerCase()) {
      case 'mimi': return mimi;
      case 'mochi': return mochi;
      case 'bunny': return bunny;
      case 'panda': return panda;
      case 'puppy': return puppy;
      case 'donkey': default: return donkey;
    }
  }
  // Donkey Assets
  static const donkeyIdle = MascotAsset(
    id: "donkey_idle",
    mascotId: "donkey",
    name: "Donkey Idle",
    category: "idle",
    assetPath: "assets/characters/donkey/donkey_idle.png",
    animationType: "float",
    supportedTaskTypes: ["general", "daily"],
  );
  static const donkeyReminder = MascotAsset(
    id: "donkey_reminder",
    mascotId: "donkey",
    name: "Donkey Reminder",
    category: "reminder",
    assetPath: "assets/characters/donkey/donkey_reminder.png",
    animationType: "pulse",
    supportedTaskTypes: ["alert", "deadline"],
  );
  static const donkeySuccess = MascotAsset(
    id: "donkey_success",
    mascotId: "donkey",
    name: "Donkey Success",
    category: "success",
    assetPath: "assets/characters/donkey/donkey_success.png",
    animationType: "bounce",
    supportedTaskTypes: ["completed"],
  );
  static const donkeyEncouragement = MascotAsset(
    id: "donkey_encouragement",
    mascotId: "donkey",
    name: "Donkey Encouragement",
    category: "encouragement",
    assetPath: "assets/characters/donkey/donkey_encouragement.png",
    animationType: "float",
    supportedTaskTypes: ["support", "motivation"],
  );
  static const donkeyStudy = MascotAsset(
    id: "donkey_study",
    mascotId: "donkey",
    name: "Donkey Study",
    category: "study",
    assetPath: "assets/characters/donkey/donkey_study.png",
    animationType: "float",
    supportedTaskTypes: ["study", "work", "focus"],
  );
  static const donkeyLunch = MascotAsset(
    id: "donkey_lunch",
    mascotId: "donkey",
    name: "Donkey Lunch",
    category: "lunch",
    assetPath: "assets/characters/donkey/donkey_lunch.png",
    animationType: "bounce",
    supportedTaskTypes: ["meal", "lunch", "food"],
  );
  static const donkeySleep = MascotAsset(
    id: "donkey_sleep",
    mascotId: "donkey",
    name: "Donkey Sleep",
    category: "sleep",
    assetPath: "assets/characters/donkey/donkey_sleep.png",
    animationType: "float",
    supportedTaskTypes: ["sleep", "night", "bedtime"],
  );
  static const donkeyCelebration = MascotAsset(
    id: "donkey_celebration",
    mascotId: "donkey",
    name: "Donkey Celebration",
    category: "celebration",
    assetPath: "assets/characters/donkey/donkey_celebration.png",
    animationType: "bounce",
    supportedTaskTypes: ["achievement", "done"],
  );
  static const donkeyCalm = MascotAsset(
    id: "donkey_calm",
    mascotId: "donkey",
    name: "Donkey Calm",
    category: "calm",
    assetPath: "assets/characters/donkey/donkey_calm.png",
    animationType: "float",
  );
  static const donkeyPlayful = MascotAsset(
    id: "donkey_playful",
    mascotId: "donkey",
    name: "Donkey Playful",
    category: "playful",
    assetPath: "assets/characters/donkey/donkey_playful.png",
    animationType: "bounce",
  );

  // Mimi Assets
  static const mimiIdle = MascotAsset(
    id: "mimi_idle",
    mascotId: "mimi",
    name: "Mimi Idle",
    category: "idle",
    assetPath: "assets/characters/mimi/mimi_idle.png",
    animationType: "float",
  );
  static const mimiHappy = MascotAsset(
    id: "mimi_happy",
    mascotId: "mimi",
    name: "Mimi Happy",
    category: "happy",
    assetPath: "assets/characters/mimi/mimi_happy.png",
    animationType: "bounce",
  );
  static const mimiStudy = MascotAsset(
    id: "mimi_study",
    mascotId: "mimi",
    name: "Mimi Study",
    category: "study",
    assetPath: "assets/characters/mimi/mimi_study.png",
    animationType: "float",
    supportedTaskTypes: ["study", "homework", "assignment", "nptel", "reading"],
  );
  static const mimiSleep = MascotAsset(
    id: "mimi_sleep",
    mascotId: "mimi",
    name: "Mimi Sleep",
    category: "sleep",
    assetPath: "assets/characters/mimi/mimi_sleep.png",
    animationType: "float",
  );
  static const mimiCelebration = MascotAsset(
    id: "mimi_celebration",
    mascotId: "mimi",
    name: "Mimi Celebration",
    category: "celebration",
    assetPath: "assets/characters/mimi/mimi_celebration.png",
    animationType: "bounce",
  );
  static const mimiEncouragement = MascotAsset(
    id: "mimi_encouragement",
    mascotId: "mimi",
    name: "Mimi Encouragement",
    category: "encouragement",
    assetPath: "assets/characters/mimi/mimi_encouragement.png",
    animationType: "float",
  );
  static const mimiLifestyle = MascotAsset(
    id: "mimi_lifestyle",
    mascotId: "mimi",
    name: "Mimi Lifestyle",
    category: "lifestyle",
    assetPath: "assets/characters/mimi/mimi_lifestyle.png",
    animationType: "float",
  );

  // Mochi Assets
  static const mochiIdle = MascotAsset(
    id: "mochi_idle",
    mascotId: "mochi",
    name: "Mochi Idle",
    category: "idle",
    assetPath: "assets/characters/mochi/mochi_idle.png",
    animationType: "float",
  );
  static const mochiHappy = MascotAsset(
    id: "mochi_happy",
    mascotId: "mochi",
    name: "Mochi Happy",
    category: "happy",
    assetPath: "assets/characters/mochi/mochi_happy.png",
    animationType: "bounce",
  );
  static const mochiStudy = MascotAsset(
    id: "mochi_study",
    mascotId: "mochi",
    name: "Mochi Study",
    category: "study",
    assetPath: "assets/characters/mochi/mochi_study.png",
    animationType: "float",
  );
  static const mochiSleep = MascotAsset(
    id: "mochi_sleep",
    mascotId: "mochi",
    name: "Mochi Sleep",
    category: "sleep",
    assetPath: "assets/characters/mochi/mochi_sleep.png",
    animationType: "float",
  );
  static const mochiLunch = MascotAsset(
    id: "mochi_lunch",
    mascotId: "mochi",
    name: "Mochi Lunch",
    category: "lunch",
    assetPath: "assets/characters/mochi/mochi_lunch.png",
    animationType: "bounce",
    supportedTaskTypes: ["lunch", "breakfast", "dinner", "snack", "food"],
  );
  static const mochiCelebration = MascotAsset(
    id: "mochi_celebration",
    mascotId: "mochi",
    name: "Mochi Celebration",
    category: "celebration",
    assetPath: "assets/characters/mochi/mochi_celebration.png",
    animationType: "bounce",
  );
  static const mochiEncouragement = MascotAsset(
    id: "mochi_encouragement",
    mascotId: "mochi",
    name: "Mochi Encouragement",
    category: "encouragement",
    assetPath: "assets/characters/mochi/mochi_encouragement.png",
    animationType: "float",
  );
  static const mochiSuccess = MascotAsset(
    id: "mochi_success",
    mascotId: "mochi",
    name: "Mochi Success",
    category: "success",
    assetPath: "assets/characters/mochi/mochi_success.png",
    animationType: "bounce",
  );

  // Bunny Assets
  static const bunnyIdle = MascotAsset(
    id: "bunny_idle",
    mascotId: "bunny",
    name: "Bunny Idle",
    category: "idle",
    assetPath: "assets/characters/bunny/bunny_idle.png",
    animationType: "float",
  );
  static const bunnyHappy = MascotAsset(
    id: "bunny_happy",
    mascotId: "bunny",
    name: "Bunny Happy",
    category: "happy",
    assetPath: "assets/characters/bunny/bunny_happy.png",
    animationType: "bounce",
  );
  static const bunnyStudy = MascotAsset(
    id: "bunny_study",
    mascotId: "bunny",
    name: "Bunny Study",
    category: "study",
    assetPath: "assets/characters/bunny/bunny_study.png",
    animationType: "float",
  );
  static const bunnySleep = MascotAsset(
    id: "bunny_sleep",
    mascotId: "bunny",
    name: "Bunny Sleep",
    category: "sleep",
    assetPath: "assets/characters/bunny/bunny_sleep.png",
    animationType: "float",
  );
  static const bunnyCalm = MascotAsset(
    id: "bunny_calm",
    mascotId: "bunny",
    name: "Bunny Calm",
    category: "calm",
    assetPath: "assets/mascots/bunny/bunny_calm.png",
    animationType: "float",
    supportedTaskTypes: ["meditate", "relax", "tea", "breathe"],
  );
  static const bunnyCelebration = MascotAsset(
    id: "bunny_celebration",
    mascotId: "bunny",
    name: "Bunny Celebration",
    category: "celebration",
    assetPath: "assets/characters/bunny/bunny_celebration.png",
    animationType: "bounce",
  );
  static const bunnyEnergetic = MascotAsset(
    id: "bunny_energetic",
    mascotId: "bunny",
    name: "Bunny Energetic",
    category: "energetic",
    assetPath: "assets/mascots/bunny/bunny_energetic.png",
    animationType: "bounce",
  );
  static const bunnyLifestyle = MascotAsset(
    id: "bunny_lifestyle",
    mascotId: "bunny",
    name: "Bunny Lifestyle",
    category: "lifestyle",
    assetPath: "assets/characters/bunny/bunny_lifestyle.png",
    animationType: "float",
    supportedTaskTypes: ["water", "plant", "journal", "habits"],
  );

  // Panda Assets
  static const pandaIdle = MascotAsset(
    id: "panda_idle",
    mascotId: "panda",
    name: "Panda Idle",
    category: "idle",
    assetPath: "assets/characters/panda/panda_idle.png",
    animationType: "float",
  );
  static const pandaHappy = MascotAsset(
    id: "panda_happy",
    mascotId: "panda",
    name: "Panda Happy",
    category: "happy",
    assetPath: "assets/characters/panda/panda_happy.png",
    animationType: "bounce",
  );
  static const pandaSleep = MascotAsset(
    id: "panda_sleep",
    mascotId: "panda",
    name: "Panda Sleep",
    category: "sleep",
    assetPath: "assets/characters/panda/panda_sleep.png",
    animationType: "float",
    supportedTaskTypes: ["sleep", "bedtime", "tablet", "night", "medicine"],
  );
  static const pandaStudy = MascotAsset(
    id: "panda_study",
    mascotId: "panda",
    name: "Panda Study",
    category: "study",
    assetPath: "assets/characters/panda/panda_study.png",
    animationType: "float",
  );
  static const pandaCelebration = MascotAsset(
    id: "panda_celebration",
    mascotId: "panda",
    name: "Panda Celebration",
    category: "celebration",
    assetPath: "assets/characters/panda/panda_happy.png",
    animationType: "bounce",
  );
  static const pandaCozy = MascotAsset(
    id: "panda_cozy",
    mascotId: "panda",
    name: "Panda Cozy",
    category: "cozy",
    assetPath: "assets/characters/panda/panda_sleep.png",
    animationType: "float",
  );
  static const pandaReminder = MascotAsset(
    id: "panda_reminder",
    mascotId: "panda",
    name: "Panda Reminder",
    category: "reminder",
    assetPath: "assets/characters/panda/panda_idle.png",
    animationType: "pulse",
  );

  // Puppy Assets
  static const puppyIdle = MascotAsset(
    id: "puppy_idle",
    mascotId: "puppy",
    name: "Puppy Idle",
    category: "idle",
    assetPath: "assets/characters/puppy/puppy_idle.png",
    animationType: "float",
  );
  static const puppyHappy = MascotAsset(
    id: "puppy_happy",
    mascotId: "puppy",
    name: "Puppy Happy",
    category: "happy",
    assetPath: "assets/characters/puppy/puppy_happy.png",
    animationType: "bounce",
  );
  static const puppyPlayful = MascotAsset(
    id: "puppy_playful",
    mascotId: "puppy",
    name: "Puppy Playful",
    category: "playful",
    assetPath: "assets/mascots/dog/dog_pose(3).png",
    animationType: "bounce",
  );
  static const puppyRunning = MascotAsset(
    id: "puppy_running",
    mascotId: "puppy",
    name: "Puppy Running",
    category: "running",
    assetPath: "assets/mascots/dog/dog_pose(4).png",
    animationType: "bounce",
    supportedTaskTypes: ["workout", "exercise", "walk", "gym", "run"],
  );
  static const puppyCelebration = MascotAsset(
    id: "puppy_celebration",
    mascotId: "puppy",
    name: "Puppy Celebration",
    category: "celebration",
    assetPath: "assets/characters/puppy/puppy_happy.png",
    animationType: "bounce",
  );

  // Mascot Profiles
  static final donkey = MascotProfile(
    id: "donkey",
    displayName: "Donkey",
    emoji: "🫏",
    subtitle: "The Faithful Companion",
    personality: "Patient, reliable, and always cheering for you with a big gentle heart.",
    primaryColor: AppColors.donkeyPrimary,
    lightColor: AppColors.donkeyLight,
    assets: [
      donkeyIdle, donkeyReminder, donkeySuccess, donkeyEncouragement,
      donkeyStudy, donkeyLunch, donkeySleep, donkeyCelebration, donkeyCalm, donkeyPlayful,
    ],
  );

  static final mimi = MascotProfile(
    id: "mimi",
    displayName: "Mimi",
    emoji: "🐱",
    subtitle: "Playful & Witty",
    personality: "Curious, smart, and playful study buddy who keeps tasks lively and fun.",
    primaryColor: AppColors.mimiPink,
    lightColor: AppColors.mimiPinkLight,
    assets: [mimiIdle, mimiHappy, mimiStudy, mimiSleep, mimiCelebration, mimiEncouragement, mimiLifestyle],
  );

  static final mochi = MascotProfile(
    id: "mochi",
    displayName: "Mochi",
    emoji: "🐻",
    subtitle: "Caring & Cozy",
    personality: "Warm, cozy teddy bear who makes sure you eat well and take relaxing pauses.",
    primaryColor: AppColors.mochiAmber,
    lightColor: AppColors.mochiLight,
    assets: [mochiIdle, mochiHappy, mochiStudy, mochiSleep, mochiLunch, mochiCelebration, mochiEncouragement, mochiSuccess],
  );

  static final bunny = MascotProfile(
    id: "bunny",
    displayName: "Bunny",
    emoji: "🐰",
    subtitle: "Soft & Mindful",
    personality: "Serene, gentle, and calm. Encourages drinking water, journaling, and peaceful habits.",
    primaryColor: AppColors.bunnyMint,
    lightColor: AppColors.bunnyLight,
    assets: [
      bunnyIdle, bunnyHappy, bunnyStudy, bunnySleep,
      bunnyCalm, bunnyCelebration, bunnyEnergetic, bunnyLifestyle,
    ],
  );

  static final panda = MascotProfile(
    id: "panda",
    displayName: "Panda",
    emoji: "🐼",
    subtitle: "Sleepy & Calm",
    personality: "Sleepy, cuddly, and sweet. Watches over nighttime routines, medicines, and restful sleep.",
    primaryColor: AppColors.pandaLavender,
    lightColor: AppColors.pandaLight,
    assets: [pandaIdle, pandaHappy, pandaSleep, pandaStudy, pandaCelebration, pandaCozy, pandaReminder],
  );

  static final puppy = MascotProfile(
    id: "puppy",
    displayName: "Puppy",
    emoji: "🐶",
    subtitle: "Energetic & Cheerful",
    personality: "Full of boundless energy, always ready to run, play, exercise, and hype you up!",
    primaryColor: AppColors.puppyGold,
    lightColor: AppColors.puppyLight,
    assets: [puppyIdle, puppyHappy, puppyPlayful, puppyRunning, puppyCelebration],
  );

  static final List<MascotProfile> allMascots = [mimi, mochi, bunny, panda, puppy, donkey];

  static MascotProfile getMascotById(String id) {
    return allMascots.firstWhere(
      (m) => m.id == id.toLowerCase(),
      orElse: () => donkey,
    );
  }

  static MascotAsset getAsset(String mascotId, String? assetId) {
    final mascot = getMascotById(mascotId);
    if (assetId == null || assetId.isEmpty) return mascot.idleAsset;
    return mascot.assets.firstWhere(
      (a) => a.id == assetId || a.category == assetId,
      orElse: () => mascot.idleAsset,
    );
  }
}
