/// Constantes generales de la aplicación
class AppConstants {
  // Hive
  static const String cardBoxName = 'ar_cards';
  static const String settingsBoxName = 'app_settings';

  // Categorías de tarjetas
  static const String categoryAncient = 'ancient';
  static const String categoryMythical = 'mythical';
  static const String categoryNature = 'nature';
  static const String categoryTechnology = 'technology';

  // Animaciones
  static const Duration rotationDuration = Duration(milliseconds: 800);
  static const Duration captureAnimationDuration = Duration(milliseconds: 1500);
  static const Duration mysticalEffectDuration = Duration(milliseconds: 2000);

  // Audio
  static const String captureSound = 'assets/sounds/capture.mp3';

  // Vibración
  static const Duration vibrationDuration = Duration(milliseconds: 200);

  // UI
  static const double cardAspectRatio = 0.7;
  static const double cardBorderRadius = 16.0;
  static const double galleryItemSize = 120.0;
}
