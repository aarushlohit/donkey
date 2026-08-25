class AppConstants {
  static const String appName = "DONKEY";
  static const String appTagline = "A tiny digital companion for life\\s little things";
  static const String appVersion = "1.0.0";
  
  // Notification Channel Constants
  static const String notificationChannelId = "donkey_reminders_channel";
  static const String notificationChannelName = "DONKEY Little Reminders";
  static const String notificationChannelDesc = "Gentle, cute mascot reminders for your tasks";

  // Pairing Constants
  static const int pairingTokenValidityMinutes = 15;
  static const int defaultSnoozeMinutes = 15;
  
  // Local Storage Keys
  static const String keyUserRole = "donkey_user_role"; // "companion" or "controller"
  static const String keySelectedMascot = "donkey_selected_mascot";
  static const String keyHasCompletedOnboarding = "donkey_has_completed_onboarding";
  static const String keySoundEnabled = "donkey_sound_enabled";
  static const String keyVibrationEnabled = "donkey_vibration_enabled";
  static const String keyThemeMode = "donkey_theme_mode";
  static const String keyRemotePermissions = "donkey_remote_permissions";
  static const String keyTasksCache = "donkey_cached_tasks";
  static const String keyActivePairings = "donkey_active_pairings";
}
