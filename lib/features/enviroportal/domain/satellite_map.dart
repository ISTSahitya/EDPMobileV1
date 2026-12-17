/// Domain model for a satellite/imagery basemap entry.
/// Mirrors the JSON returned by GET /PortalConfig/activeSatelliteMaps.
/// Web fields: satImgId, satURL, satName, satArName, imgOrder, image{imgContent,mimeType}
class SatelliteMap {
  final String id;
  final String enName;
  final String arName;
  final String url;
  final int order;
  final String? thumbnailBase64;
  final String? thumbnailMime;

  SatelliteMap({
    required this.id,
    required this.enName,
    required this.arName,
    required this.url,
    required this.order,
    this.thumbnailBase64,
    this.thumbnailMime,
  });

  String nameFor(String lang) => lang == 'ar' ? arName : enName;

  /// Whether this layer comes from the Abu Dhabi SDI (DGE / Gov basemap).
  /// Web check: bl.url.includes("arcgis.sdi.abudhabi.ae")
  bool get isDge => url.contains('arcgis.sdi.abudhabi.ae');

  factory SatelliteMap.fromJson(Map<String, dynamic> json) {
    final image = json['image'] as Map<String, dynamic>?;
    return SatelliteMap(
      id: (json['satImgId'] ?? json['id'] ?? '').toString(),
      enName: (json['satName'] ?? json['enName'] ?? '').toString(),
      arName: (json['satArName'] ?? json['arName'] ?? json['satName'] ?? '').toString(),
      url: (json['satURL'] ?? json['url'] ?? '').toString(),
      order: (json['imgOrder'] ?? json['order'] ?? 0) as int,
      thumbnailBase64: image?['imgContent'] as String?,
      thumbnailMime: image?['mimeType'] as String?,
    );
  }
}
