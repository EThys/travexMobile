class Constantes {
  // URLs dynamiques basées sur le serveur actif
  static String _activeBaseUrl = "https://api.travex.cd";

  // Getters dynamiques qui utilisent le serveur actif
  static String get BASE_URL => "$_activeBaseUrl/api/";
  static String get URL_AUTH => "$_activeBaseUrl/auth/";
  static String get URL_BASE => "$_activeBaseUrl/";
  static String get URL_IMAGES => "$_activeBaseUrl/storage/";

  // Constantes qui ne changent pas
  static const String DefaultToken = "";
  static const String kIconPath = 'assets/icons';
  static const String appName = 'Travex';
  static const String appTagline =
      'Marketplace en ligne — Kinshasa, RDC et au-delà des frontières';

  // Méthode pour mettre à jour le serveur actif
  static void setActiveServer(String serverUrl) {
    _activeBaseUrl = serverUrl.endsWith('/')
        ? serverUrl.substring(0, serverUrl.length - 1)
        : serverUrl;
    print("🔄 [Constantes] Serveur actif changé: $_activeBaseUrl");
  }

  static String get activeServer => _activeBaseUrl;

  static const String defaultStompBrokerUrl = 'ws://127.0.0.1:8093/websocket';

  static String? webSocketUrlOverride;

  static String get webSocketUrl {
    final o = webSocketUrlOverride?.trim();
    if (o != null && o.isNotEmpty) return o;
    return defaultStompBrokerUrl;
  }
}
