import 'package:arcgis_maps/arcgis_maps.dart';
import 'package:flutter/material.dart';

/// Coordinate input modes — matches web GotoPoint.js tabs:
/// DD (Decimal Degrees), DMS, UTM 39N, UTM 40N.
enum _CoordMode { dd, dms, utm39n, utm40n }

/// Fly-to sheet that accepts DD / DMS / UTM 39N / UTM 40N coordinates.
/// Mirrors React's GotoPoint component (src/modules/enviroportal/components/GotoPoint/).
class GotoPointSheet extends StatefulWidget {
  final ArcGISMapViewController mapController;

  const GotoPointSheet({super.key, required this.mapController});

  @override
  State<GotoPointSheet> createState() => _GotoPointSheetState();
}

class _GotoPointSheetState extends State<GotoPointSheet> {
  _CoordMode _mode = _CoordMode.dd;

  // ── DD controllers ────────────────────────────────────────────────────────
  final _ddLat = TextEditingController();
  final _ddLon = TextEditingController();

  // ── DMS controllers ───────────────────────────────────────────────────────
  final _dmsLatD = TextEditingController();
  final _dmsLatM = TextEditingController();
  final _dmsLatS = TextEditingController();
  final _dmsLonD = TextEditingController();
  final _dmsLonM = TextEditingController();
  final _dmsLonS = TextEditingController();

  // ── UTM controllers ───────────────────────────────────────────────────────
  final _utmE = TextEditingController();
  final _utmN = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  String? _error;

  @override
  void dispose() {
    for (final c in [
      _ddLat, _ddLon,
      _dmsLatD, _dmsLatM, _dmsLatS,
      _dmsLonD, _dmsLonM, _dmsLonS,
      _utmE, _utmN,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  // ── Coordinate parsing ─────────────────────────────────────────────────────

  ArcGISPoint? _parseDD() {
    final lat = double.tryParse(_ddLat.text.trim());
    final lon = double.tryParse(_ddLon.text.trim());
    if (lat == null || lon == null) return null;
    if (lat < -90 || lat > 90 || lon < -180 || lon > 180) return null;
    return ArcGISPoint(x: lon, y: lat, spatialReference: SpatialReference.wgs84);
  }

  ArcGISPoint? _parseDMS() {
    double? _dms(TextEditingController d, TextEditingController m, TextEditingController s) {
      final deg = double.tryParse(d.text.trim());
      final min = double.tryParse(m.text.trim());
      final sec = double.tryParse(s.text.trim());
      if (deg == null || min == null || sec == null) return null;
      return deg.abs() + min / 60 + sec / 3600;
    }

    final lat = _dms(_dmsLatD, _dmsLatM, _dmsLatS);
    final lon = _dms(_dmsLonD, _dmsLonM, _dmsLonS);
    if (lat == null || lon == null) return null;

    // Negative if degrees field is negative
    final latSign = (_dmsLatD.text.trim().startsWith('-')) ? -1.0 : 1.0;
    final lonSign = (_dmsLonD.text.trim().startsWith('-')) ? -1.0 : 1.0;

    return ArcGISPoint(
      x: lon * lonSign,
      y: lat * latSign,
      spatialReference: SpatialReference.wgs84,
    );
  }

  /// Convert UTM to WGS84 decimal degrees.
  /// zone = 39 or 40 (Northern hemisphere, UAE).
  /// Mirrors web getUTMZone() + proj4 conversion used in GotoPoint.js.
  ArcGISPoint? _parseUTM(int zone) {
    final easting = double.tryParse(_utmE.text.trim());
    final northing = double.tryParse(_utmN.text.trim());
    if (easting == null || northing == null) return null;

    // UTM → WGS84 via ArcGIS SDK projection
    // WKID for WGS84 / UTM zone 39N = 32639, zone 40N = 32640
    final wkid = 32600 + zone;
    final utmPoint = ArcGISPoint(
      x: easting,
      y: northing,
      spatialReference: SpatialReference(wkid: wkid),
    );

    final projected = GeometryEngine.project(
      utmPoint,
      outputSpatialReference: SpatialReference.wgs84,
    ) as ArcGISPoint?;

    return projected;
  }

  void _go() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    ArcGISPoint? point;
    switch (_mode) {
      case _CoordMode.dd:
        point = _parseDD();
      case _CoordMode.dms:
        point = _parseDMS();
      case _CoordMode.utm39n:
        point = _parseUTM(39);
      case _CoordMode.utm40n:
        point = _parseUTM(40);
    }

    if (point == null) {
      setState(() => _error = 'Invalid coordinates. Please check your input.');
      return;
    }

    widget.mapController.setViewpointCenter(point, scale: 50000);
    Navigator.pop(context);
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF292a2b) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF0F0F0F);
    final fillColor = isDark ? Colors.white.withOpacity(0.07) : const Color(0xFFF5F5F5);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle
              Center(
                child: Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[400],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Title
              Row(children: [
                const Icon(Icons.my_location, size: 20, color: Color(0xFF0c8355)),
                const SizedBox(width: 8),
                Text('Go to Point',
                    style: TextStyle(
                        fontFamily: 'Omnes',
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: textColor)),
              ]),
              const Divider(height: 20),

              // ── Mode selector tabs ────────────────────────────────────────
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _CoordMode.values.map((m) {
                    final isActive = _mode == m;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () => setState(() {
                          _mode = m;
                          _error = null;
                        }),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                          decoration: BoxDecoration(
                            color: isActive
                                ? const Color(0xFF0c8355)
                                : (isDark ? Colors.white12 : const Color(0xFFF0F0F0)),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _modeLabel(m),
                            style: TextStyle(
                              fontFamily: 'Omnes',
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isActive ? Colors.white : textColor,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),

              // ── Input fields ──────────────────────────────────────────────
              _buildInputs(isDark, fillColor, textColor),

              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(_error!,
                    style: const TextStyle(
                        fontFamily: 'Omnes', color: Colors.red, fontSize: 12)),
              ],
              const SizedBox(height: 16),

              // ── Go button ────────────────────────────────────────────────
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _go,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0c8355),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('Go',
                      style: TextStyle(fontFamily: 'Omnes', fontSize: 15)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _modeLabel(_CoordMode m) {
    switch (m) {
      case _CoordMode.dd:    return 'DD';
      case _CoordMode.dms:   return 'DMS';
      case _CoordMode.utm39n: return 'UTM 39N';
      case _CoordMode.utm40n: return 'UTM 40N';
    }
  }

  Widget _buildInputs(bool isDark, Color fillColor, Color textColor) {
    switch (_mode) {
      case _CoordMode.dd:
        return Column(children: [
          _field(_ddLat, 'Latitude', '23.8769', isDark, fillColor, textColor,
              validator: _validateLat),
          const SizedBox(height: 10),
          _field(_ddLon, 'Longitude', '54.2751', isDark, fillColor, textColor,
              validator: _validateLon),
        ]);

      case _CoordMode.dms:
        return Column(children: [
          Text('Latitude (D° M\' S")',
              style: TextStyle(fontFamily: 'Omnes', fontSize: 12, color: Colors.grey[600])),
          const SizedBox(height: 6),
          Row(children: [
            Expanded(child: _field(_dmsLatD, 'Deg', '23', isDark, fillColor, textColor,
                validator: _validateDeg)),
            const SizedBox(width: 6),
            Expanded(child: _field(_dmsLatM, 'Min', '52', isDark, fillColor, textColor,
                validator: _validateMinSec)),
            const SizedBox(width: 6),
            Expanded(child: _field(_dmsLatS, 'Sec', '36', isDark, fillColor, textColor,
                validator: _validateMinSec)),
          ]),
          const SizedBox(height: 10),
          Text('Longitude (D° M\' S")',
              style: TextStyle(fontFamily: 'Omnes', fontSize: 12, color: Colors.grey[600])),
          const SizedBox(height: 6),
          Row(children: [
            Expanded(child: _field(_dmsLonD, 'Deg', '54', isDark, fillColor, textColor,
                validator: _validateDeg)),
            const SizedBox(width: 6),
            Expanded(child: _field(_dmsLonM, 'Min', '16', isDark, fillColor, textColor,
                validator: _validateMinSec)),
            const SizedBox(width: 6),
            Expanded(child: _field(_dmsLonS, 'Sec', '33', isDark, fillColor, textColor,
                validator: _validateMinSec)),
          ]),
        ]);

      case _CoordMode.utm39n:
      case _CoordMode.utm40n:
        return Column(children: [
          _field(_utmE, 'Easting (m)', '410000', isDark, fillColor, textColor,
              validator: _validatePositive),
          const SizedBox(height: 10),
          _field(_utmN, 'Northing (m)', '2640000', isDark, fillColor, textColor,
              validator: _validatePositive),
        ]);
    }
  }

  // ── Validators ─────────────────────────────────────────────────────────────

  String? _validateLat(String? v) {
    if (v == null || v.trim().isEmpty) return 'Required';
    final n = double.tryParse(v.trim());
    if (n == null) return 'Must be a number';
    if (n < -90 || n > 90) return '-90 to 90';
    return null;
  }

  String? _validateLon(String? v) {
    if (v == null || v.trim().isEmpty) return 'Required';
    final n = double.tryParse(v.trim());
    if (n == null) return 'Must be a number';
    if (n < -180 || n > 180) return '-180 to 180';
    return null;
  }

  String? _validateDeg(String? v) {
    if (v == null || v.trim().isEmpty) return 'Required';
    if (double.tryParse(v.trim()) == null) return 'Number';
    return null;
  }

  String? _validateMinSec(String? v) {
    if (v == null || v.trim().isEmpty) return 'Required';
    final n = double.tryParse(v.trim());
    if (n == null) return 'Number';
    if (n < 0 || n >= 60) return '0–60';
    return null;
  }

  String? _validatePositive(String? v) {
    if (v == null || v.trim().isEmpty) return 'Required';
    final n = double.tryParse(v.trim());
    if (n == null) return 'Must be a number';
    if (n <= 0) return 'Must be positive';
    return null;
  }

  // ── Shared text field ──────────────────────────────────────────────────────

  Widget _field(
    TextEditingController ctrl,
    String label,
    String hint,
    bool isDark,
    Color fillColor,
    Color textColor, {
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: ctrl,
      keyboardType: const TextInputType.numberWithOptions(signed: true, decimal: true),
      style: TextStyle(fontFamily: 'Omnes', color: textColor, fontSize: 13),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        filled: true,
        fillColor: fillColor,
        isDense: true,
        labelStyle: const TextStyle(fontFamily: 'Omnes', color: Colors.grey, fontSize: 13),
        hintStyle: const TextStyle(fontFamily: 'Omnes', color: Colors.grey, fontSize: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        errorStyle: const TextStyle(fontFamily: 'Omnes', fontSize: 10),
      ),
      validator: validator,
    );
  }
}
