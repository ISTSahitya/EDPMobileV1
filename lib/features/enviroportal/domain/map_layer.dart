/// Domain model for a configurable map layer.
/// Mirrors the JSON shape returned by:
///   GET /PortalConfig/publicMapServices
///   GET /PortalConfig/userMapServices/{userId}
/// Field names match the web React app (MapGallery.js / MapServiceContext.js).
class MapLayer {
  final String id;
  final String enTitle;
  final String arTitle;
  final String url;
  bool isVisible;
  final bool isAutomaticDisplay;
  final bool isSecured;

  MapLayer({
    required this.id,
    required this.enTitle,
    required this.arTitle,
    required this.url,
    this.isVisible = false,
    this.isAutomaticDisplay = false,
    this.isSecured = false,
  });

  /// Returns the display title based on the given language code ('ar' or 'en').
  String titleFor(String lang) =>
      lang == 'ar' ? arTitle : enTitle;

  /// Web API returns: mapServiceID, enMapServiceName, arMapServiceName,
  /// mapServiceURL, isAutomaticDisplay, isSecured.
  factory MapLayer.fromJson(Map<String, dynamic> json) => MapLayer(
        id: (json['mapServiceID'] ?? json['id'] ?? '').toString(),
        enTitle: (json['enMapServiceName'] ?? json['mapServiceName'] ?? json['title'] ?? '').toString(),
        arTitle: (json['arMapServiceName'] ?? json['mapServiceName'] ?? json['title'] ?? '').toString(),
        url: (json['mapServiceURL'] ?? json['url'] ?? '').toString(),
        isVisible: json['isAutomaticDisplay'] == true,
        isAutomaticDisplay: json['isAutomaticDisplay'] == true,
        isSecured: json['isSecured'] == true,
      );
}
