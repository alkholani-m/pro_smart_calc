class AppConstants {
  AppConstants._();

  static const String appName = 'KAWLANI';
  static const String appVersion = '1.0.0';

  static const String githubOwner = 'alkholani-m';
  static const String githubRepo = 'pro_smart_calc';

  static String get githubLatestReleaseUrl =>
      'https://api.github.com/repos/$githubOwner/$githubRepo/releases/latest';

  // أبعاد ثابتة لمنع اهتزاز الواجهة أثناء الكتابة والتنقل
  static const double displayPanelHeight = 210.0;
  static const double expressionLineHeight = 36.0;
  static const double previewLineHeight = 32.0;
  static const double statusChipHeight = 30.0;
  static const double buttonSpacing = 10.0;
  static const double cardBorderRadius = 20.0;
  static const double buttonBorderRadius = 16.0;

  // مفاتيح التخزين المحلي
  static const String keyHistory = 'calc_history_v1';
  static const String keyThemeIndex = 'calc_theme_index_v1';
  static const String keyIsDarkMode = 'calc_dark_mode_v1';
  static const String keySoundEnabled = 'calc_sound_enabled_v1';
  static const String keyIsDegree = 'calc_is_degree_v1';
  static const String keyVaultPin = 'calc_vault_pin_v1';
  static const String keyVaultNotes = 'calc_vault_notes_v1';
  static const String defaultVaultPin = '1337';
}