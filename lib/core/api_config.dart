class ApiConfig {
  static const bool isEmulator = false;

  static String get baseUrl {
    if (isEmulator) {
      return "http://10.0.2.2:3000";
    } else {
      return "http://10.88.226.252:3000";
    }
  }
}
