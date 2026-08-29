/// Centralized Font Family Helper for the School App.
/// Controls the default font family globally across the application.
class FontHelper {
  FontHelper._();

  static const String plusJakartaSans = 'Plus Jakarta Sans';
  static const String inter = 'Inter';
  static const String publicSans = 'PublicSans';
  static const String sansSerif = 'sans-serif';

  /// The current application font family.
  /// Modifying this single property updates all TextStyleHelper getters globally.
  static String get current => plusJakartaSans;
}
