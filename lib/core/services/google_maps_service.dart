import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class GoogleMapsService {
  static const String _apiKeyPref = 'biletixx_google_maps_api_key';
  static const String _envApiKey = String.fromEnvironment('GOOGLE_MAPS_API_KEY');

  String? _cachedKey;

  Future<String> getApiKey() async {
    if (_cachedKey != null && _cachedKey!.isNotEmpty) return _cachedKey!;
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_apiKeyPref)?.trim() ?? '';
      if (saved.isNotEmpty) {
        _cachedKey = saved;
        return saved;
      }
    } catch (_) {}
    return _envApiKey.trim();
  }

  Future<void> saveApiKey(String key) async {
    final trimmed = key.trim();
    _cachedKey = trimmed;
    final prefs = await SharedPreferences.getInstance();
    if (trimmed.isEmpty) {
      await prefs.remove(_apiKeyPref);
    } else {
      await prefs.setString(_apiKeyPref, trimmed);
    }
  }

  Future<bool> hasApiKey() async => (await getApiKey()).isNotEmpty;

  /// Google Maps Embed URL üretir.
  /// API anahtarı kayıtlıysa resmi Google Maps Embed API v1 kullanılır;
  /// anahtar yoksa standart interaktif Google Maps görünümü kullanılır.
  String buildEmbedUrl({
    required double latitude,
    required double longitude,
    required String venueName,
    String apiKey = '',
    int zoom = 15,
  }) {
    final encodedQuery = Uri.encodeComponent('$venueName, İstanbul');
    if (apiKey.trim().isNotEmpty) {
      return 'https://www.google.com/maps/embed/v1/place'
          '?key=${Uri.encodeComponent(apiKey.trim())}'
          '&q=$encodedQuery'
          '&center=$latitude,$longitude'
          '&zoom=$zoom'
          '&language=tr';
    }
    return 'https://maps.google.com/maps'
        '?q=$latitude,$longitude($encodedQuery)'
        '&hl=tr'
        '&z=$zoom'
        '&output=embed';
  }

  Future<void> openDirections({
    required double latitude,
    required double longitude,
    required String venueName,
  }) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$latitude,$longitude&destination_place_id=&travelmode=driving',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

final GoogleMapsService googleMapsService = GoogleMapsService();
