import 'package:dio/dio.dart';
import 'package:edpapp/common/api_constants.dart';
import 'package:edpapp/features/enviroportal/domain/map_layer.dart';
import 'package:edpapp/features/enviroportal/domain/satellite_map.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Fetches the list of configured map services from the EDP backend.
///
/// Mirrors the web React app logic in MapServiceContext.js:
///   1. If logged in → GET /PortalConfig/userMapServices/{userId}  (Bearer JWT)
///   2. Always       → GET /PortalConfig/publicMapServices          (no auth)
///   3. Deduplicates by mapServiceURL (same as web uniqueLayers filter).
class MapServiceRepository {
  final Dio _dio;

  MapServiceRepository({Dio? dio}) : _dio = dio ?? Dio();

  Future<List<MapLayer>> getMapServices() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('user_access_token') ?? '';
    final userId = prefs.getInt('userId');
    final lang = prefs.getString('selectedLanguage') ?? 'en';

    final List<MapLayer> combined = [];

    // 1. Authenticated user services (mirrors /PortalConfig/userMapServices/{userId})
    if (token.isNotEmpty && userId != null) {
      try {
        final resp = await _dio.get(
          '${ApiConstants.API_BASE_URL}/PortalConfig/userMapServices/$userId',
          options: Options(headers: {
            'Authorization': 'Bearer $token',
            'Accept-Language': lang,
          }),
        );
        if (resp.statusCode == 200 && resp.data is List) {
          combined.addAll(
            (resp.data as List).map((e) => MapLayer.fromJson(e as Map<String, dynamic>)),
          );
        }
      } catch (_) {
        // Non-fatal: fall through to public services
      }
    }

    // 2. Public services — no auth required (mirrors /PortalConfig/publicMapServices)
    try {
      final resp = await _dio.get(
        '${ApiConstants.API_BASE_URL}/PortalConfig/publicMapServices',
        options: Options(headers: {'Accept-Language': lang}),
      );
      if (resp.statusCode == 200 && resp.data is List) {
        combined.addAll(
          (resp.data as List).map((e) => MapLayer.fromJson(e as Map<String, dynamic>)),
        );
      }
    } catch (_) {
      // Return whatever we already have
    }

    // 3. Deduplicate by URL — mirrors web: filter((l,i,self) => i===self.findIndex(...))
    final seen = <String>{};
    return combined.where((l) => l.url.isNotEmpty && seen.add(l.url)).toList();
  }

  /// Fetches satellite/imagery basemaps for the basemap gallery.
  /// Mirrors web BasemapGallery.fetchBasemaps() →
  ///   GET /PortalConfig/activeSatelliteMaps (no auth required).
  Future<List<SatelliteMap>> getActiveSatelliteMaps() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lang = prefs.getString('selectedLanguage') ?? 'en';

      final resp = await _dio.get(
        '${ApiConstants.API_BASE_URL}/PortalConfig/activeSatelliteMaps',
        options: Options(headers: {'Accept-Language': lang}),
      );

      if (resp.statusCode == 200 && resp.data is List) {
        final list = (resp.data as List)
            .map((e) => SatelliteMap.fromJson(e as Map<String, dynamic>))
            .toList();
        // Sort by imgOrder — matches web: sortedBasemaps = basemapsSource.sort((a,b) => a.imgOrder - b.imgOrder)
        list.sort((a, b) => a.order.compareTo(b.order));
        return list;
      }
      return [];
    } catch (_) {
      return [];
    }
  }
}
