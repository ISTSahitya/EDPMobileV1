import 'package:flutter/material.dart';

/// Displays the current map coordinates and scale in a pill at the bottom of
/// the map view.  Mirrors the React `.enviro-long-lat` overlay in MapComponent.js.
///
/// Shows: Lat/Long (WGS84) · UTM zone · Current Scale
class CoordinateBar extends StatelessWidget {
  final double latitude;
  final double longitude;
  final int scale;

  const CoordinateBar({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.scale,
  });

  /// Returns UTM zone string (e.g. "UTM-39N") from WGS84 lat/lon.
  String _utmZone(double lat, double lon) {
    final zone = ((lon + 180) / 6).floor() + 1;
    final hemi = lat >= 0 ? 'N' : 'S';
    return 'UTM-$zone$hemi';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final utmZone = _utmZone(latitude, longitude);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.black.withOpacity(0.70)
            : Colors.white.withOpacity(0.88),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.location_on, size: 13, color: Color(0xFF0c8355)),
          const SizedBox(width: 4),
          Text(
            'Lat ${latitude.toStringAsFixed(4)}  '
            'Lon ${longitude.toStringAsFixed(4)}',
            style: TextStyle(
              fontSize: 11,
              fontFamily: 'Omnes',
              color: isDark ? Colors.white : const Color(0xFF0F0F0F),
            ),
          ),
          _Divider(isDark: isDark),
          Text(
            utmZone,
            style: TextStyle(
              fontSize: 11,
              fontFamily: 'Omnes',
              fontWeight: FontWeight.w600,
              color: const Color(0xFF0c8355),
            ),
          ),
          _Divider(isDark: isDark),
          Text(
            '1:${_formatScale(scale)}',
            style: TextStyle(
              fontSize: 11,
              fontFamily: 'Omnes',
              color: isDark ? Colors.white70 : Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  String _formatScale(int s) {
    if (s >= 1000000) return '${(s / 1000000).toStringAsFixed(1)}M';
    if (s >= 1000) return '${(s / 1000).toStringAsFixed(0)}K';
    return s.toString();
  }
}

class _Divider extends StatelessWidget {
  final bool isDark;
  const _Divider({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 6),
      width: 1,
      height: 12,
      color: isDark ? Colors.white24 : Colors.black12,
    );
  }
}
