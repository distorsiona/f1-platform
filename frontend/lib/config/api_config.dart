class ApiConfig {
  ApiConfig._();

  // ============================================================
  // BASE URL
  // ============================================================

  // Windows
  static const String baseUrl = 'http://127.0.0.1:8000';

  // Android Emulator
  // static const String baseUrl = 'http://10.0.2.2:8000';

  // Teléfono físico
  // Ejemplo:
  // static const String baseUrl = 'http://192.168.1.100:8000';

  // ============================================================
  // ENDPOINTS BASE
  // ============================================================

  static const String home =
      '$baseUrl/api/home';

  static const String drivers =
      '$baseUrl/api/drivers';

  static const String constructors =
      '$baseUrl/api/constructors';

  static const String seasons =
      '$baseUrl/api/seasons';

  static const String races =
      '$baseUrl/api/races';

  // ============================================================
  // DRIVERS
  // ============================================================

  static String driver(String id) {
    return '$drivers/$id';
  }

  static String driverRaces(String id) {
    return '$drivers/$id/races';
  }

  // ============================================================
  // CONSTRUCTORS
  // ============================================================

  static String constructor(String id) {
    return '$constructors/$id';
  }

  static String constructorRaces(String id) {
    return '$constructors/$id/races';
  }

  // ------------------------------------------------------------
  // TEAM PROFILE
  //
  // GET:
  // /api/constructors/{constructor_id}/profile?year=2026
  // ------------------------------------------------------------

  static String constructorProfile(
    String id,
    int year,
  ) {
    return '$constructors/$id/profile?year=$year';
  }

  // ============================================================
  // SEASONS
  // ============================================================

  static String season(int year) {
    return '$seasons/$year';
  }

  static String racesBySeason(int year) {
    return '$races/season/$year';
  }

  // ============================================================
  // RACES
  // ============================================================

  static String race(String id) {
    return '$races/$id';
  }
}