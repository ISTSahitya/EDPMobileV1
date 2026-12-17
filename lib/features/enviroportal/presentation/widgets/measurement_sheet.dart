import 'dart:async';

import 'package:arcgis_maps/arcgis_maps.dart';
import 'package:flutter/material.dart';

/// Controller that lets the host screen forward map taps to the sheet
/// when the sheet is in location-pick mode.
class MeasurementController {
  bool Function(Offset)? _tapHandler;

  /// Register the sheet's tap handler (called by [_MeasurementSheetState]).
  void _register(bool Function(Offset) handler) => _tapHandler = handler;

  /// Unregister when the sheet is disposed.
  void _unregister() => _tapHandler = null;

  /// Forward a map tap. Returns true if consumed (sheet was in location mode).
  bool forwardTap(Offset screenPoint) => _tapHandler?.call(screenPoint) ?? false;
}

/// Measurement tool sheet — mirrors the web Measurement.js component.
///
/// Three modes (tabs): Area, Distance, Location.
///  • Area / Distance  → uses [GeometryEditor] on the map view to let the user
///    draw a polygon / polyline, then computes geodetic area or length.
///  • Location         → listens for a single tap on the map, places a marker
///    graphic, and shows the WGS84 coordinates.
///
/// Usage: show as a persistent bottom sheet while the map is interactive.
/// Pass [onClose] to remove the editor and graphics when the sheet is dismissed.
class MeasurementSheet extends StatefulWidget {
  final ArcGISMapViewController mapController;
  final VoidCallback onClose;
  final MeasurementController controller;

  const MeasurementSheet({
    super.key,
    required this.mapController,
    required this.onClose,
    required this.controller,
  });

  @override
  State<MeasurementSheet> createState() => _MeasurementSheetState();
}

// ── Mode enum ─────────────────────────────────────────────────────────────────

enum _MeasureMode { area, distance, location }

// ── Area unit options ─────────────────────────────────────────────────────────

class _AreaOpt {
  final String label;
  final AreaUnitId id;
  final String symbol;
  const _AreaOpt(this.label, this.id, this.symbol);
}

const _areaOptions = [
  _AreaOpt('Sq. Meters',     AreaUnitId.squareMeters,     'm²'),
  _AreaOpt('Sq. Kilometers', AreaUnitId.squareKilometers, 'km²'),
  _AreaOpt('Sq. Miles',      AreaUnitId.squareMiles,      'mi²'),
  _AreaOpt('Sq. Feet',       AreaUnitId.squareFeet,       'ft²'),
  _AreaOpt('Hectares',       AreaUnitId.hectares,         'ha'),
];

// ── Distance unit options ─────────────────────────────────────────────────────

class _DistOpt {
  final String label;
  final LinearUnitId id;
  final String symbol;
  const _DistOpt(this.label, this.id, this.symbol);
}

const _distOptions = [
  _DistOpt('Meters',         LinearUnitId.meters,         'm'),
  _DistOpt('Kilometers',     LinearUnitId.kilometers,     'km'),
  _DistOpt('Miles',          LinearUnitId.miles,          'mi'),
  _DistOpt('Feet',           LinearUnitId.feet,           'ft'),
  _DistOpt('Nautical Miles', LinearUnitId.nauticalMiles,  'nm'),
];

// ─────────────────────────────────────────────────────────────────────────────

class _MeasurementSheetState extends State<MeasurementSheet> {
  _MeasureMode _mode = _MeasureMode.area;

  // ── GeometryEditor for Area / Distance ───────────────────────────────────
  final _editor = GeometryEditor();
  StreamSubscription<Geometry?>? _geomSub;

  // ── GraphicsOverlay for Location pin ─────────────────────────────────────
  late final GraphicsOverlay _overlay;

  // ── State ─────────────────────────────────────────────────────────────────
  int _areaIdx = 0;
  int _distIdx = 0;
  String? _result;      // formatted result string
  bool _measuring = false; // editor is active

  // Location mode state
  double? _locLat;
  double? _locLon;
  bool _waitingForTap = false;

  @override
  void initState() {
    super.initState();
    _overlay = GraphicsOverlay();
    widget.mapController.graphicsOverlays.add(_overlay);
    widget.mapController.geometryEditor = _editor;

    _geomSub = _editor.onGeometryChanged.listen(_onGeometryChanged);

    // Register our tap handler with the controller so the host screen can
    // forward map taps when we are in location-pick mode.
    widget.controller._register(_handleMapTap);
  }

  @override
  void dispose() {
    widget.controller._unregister();
    _geomSub?.cancel();
    _stopEditor();
    widget.mapController.graphicsOverlays.remove(_overlay);
    widget.mapController.geometryEditor = null;
    super.dispose();
  }

  // ── Geometry editor lifecycle ─────────────────────────────────────────────

  void _startEditor() {
    if (_measuring) _stopEditor();
    final geomType = _mode == _MeasureMode.area
        ? GeometryType.polygon
        : GeometryType.polyline;
    _editor.startWithGeometryType(geomType);
    setState(() {
      _measuring = true;
      _result = null;
    });
  }

  void _stopEditor() {
    if (_editor.isStarted) {
      final geom = _editor.stop();
      if (geom != null && !geom.isEmpty) {
        _computeResult(geom);
      }
    }
    setState(() => _measuring = false);
  }

  void _onGeometryChanged(Geometry? geom) {
    // Live update while drawing — only compute once we have enough vertices.
    if (geom == null || geom.isEmpty) return;
    _computeResult(geom);
  }

  void _computeResult(Geometry geom) {
    try {
      if (_mode == _MeasureMode.area && geom is Polygon) {
        final opt = _areaOptions[_areaIdx];
        final val = GeometryEngine.areaGeodetic(
          geometry: geom,
          unit: AreaUnit(unitId: opt.id),
          curveType: GeodeticCurveType.geodesic,
        );
        setState(() => _result = '${_fmt(val)} ${opt.symbol}');
      } else if (_mode == _MeasureMode.distance && geom is Polyline) {
        final opt = _distOptions[_distIdx];
        final val = GeometryEngine.lengthGeodetic(
          geometry: geom,
          lengthUnit: LinearUnit(unitId: opt.id),
          curveType: GeodeticCurveType.geodesic,
        );
        setState(() => _result = '${_fmt(val)} ${opt.symbol}');
      }
    } catch (_) {
      // geometry not yet complete — skip
    }
  }

  String _fmt(double v) {
    if (v.abs() >= 1000) {
      return v.toStringAsFixed(2).replaceAllMapped(
        RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
        (m) => '${m[1]},',
      );
    }
    return v.toStringAsFixed(4);
  }

  void _reset() {
    _stopEditor();
    _overlay.graphics.clear();
    setState(() {
      _result = null;
      _measuring = false;
      _locLat = null;
      _locLon = null;
      _waitingForTap = false;
    });
  }

  // ── Location mode ─────────────────────────────────────────────────────────

  void _activateLocationMode() {
    _reset();
    setState(() => _waitingForTap = true);
  }

  /// Called via [MeasurementController] when the host screen receives a tap.
  /// Returns true if the tap was consumed (sheet was waiting for a location).
  bool _handleMapTap(Offset screenPoint) {
    if (_mode != _MeasureMode.location || !_waitingForTap) return false;

    final mapPoint = widget.mapController.screenToLocation(
      screen: screenPoint,
    );
    if (mapPoint == null) return false;

    final wgs = GeometryEngine.project(
          mapPoint,
          outputSpatialReference: SpatialReference.wgs84,
        ) as ArcGISPoint?
        ?? mapPoint;

    setState(() {
      _locLat = wgs.y;
      _locLon = wgs.x;
      _waitingForTap = false;
    });

    // Place a red pin graphic on the overlay
    _overlay.graphics.clear();
    final markerSymbol = SimpleMarkerSymbol(
      style: SimpleMarkerSymbolStyle.circle,
      color: Colors.red,
      size: 10,
    );
    markerSymbol.outline = SimpleLineSymbol(
      style: SimpleLineSymbolStyle.solid,
      color: Colors.white,
      width: 2,
    );
    final pin = Graphic(
      geometry: ArcGISPoint(
        x: wgs.x,
        y: wgs.y,
        spatialReference: SpatialReference.wgs84,
      ),
      symbol: markerSymbol,
    );
    _overlay.graphics.add(pin);
    return true;
  }

  // ── Mode switching ────────────────────────────────────────────────────────

  void _switchMode(_MeasureMode m) {
    if (m == _mode) return;
    _reset();
    setState(() => _mode = m);
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF292a2b) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF0F0F0F);

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.18),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── drag handle ──────────────────────────────────────────────────
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 10),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[400],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          // ── title row ────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 8, 4),
            child: Row(
              children: [
                const Icon(Icons.straighten_outlined,
                    size: 20, color: Color(0xFF0c8355)),
                const SizedBox(width: 8),
                Text('Measurement',
                    style: TextStyle(
                        fontFamily: 'Omnes',
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: textColor)),
                const Spacer(),
                // Reset button
                TextButton.icon(
                  onPressed: _reset,
                  icon: const Icon(Icons.refresh, size: 16),
                  label: const Text('Reset',
                      style: TextStyle(fontFamily: 'Omnes', fontSize: 12)),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF0c8355),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                ),
                // Close button — calls host's onClose which closes the sheet
                IconButton(
                  icon: const Icon(Icons.close, size: 20),
                  onPressed: widget.onClose,
                  color: isDark ? Colors.white60 : Colors.black54,
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // ── Mode tabs ────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                _ModeTab(
                  label: 'Area',
                  icon: Icons.crop_square,
                  active: _mode == _MeasureMode.area,
                  onTap: () => _switchMode(_MeasureMode.area),
                  isDark: isDark,
                ),
                const SizedBox(width: 8),
                _ModeTab(
                  label: 'Distance',
                  icon: Icons.show_chart,
                  active: _mode == _MeasureMode.distance,
                  onTap: () => _switchMode(_MeasureMode.distance),
                  isDark: isDark,
                ),
                const SizedBox(width: 8),
                _ModeTab(
                  label: 'Location',
                  icon: Icons.place_outlined,
                  active: _mode == _MeasureMode.location,
                  onTap: () {
                    _switchMode(_MeasureMode.location);
                    _activateLocationMode();
                  },
                  isDark: isDark,
                ),
              ],
            ),
          ),

          // ── Mode body ────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: _buildModeBody(isDark, textColor),
          ),

          SizedBox(height: MediaQuery.of(context).padding.bottom + 4),
        ],
      ),
    );
  }

  Widget _buildModeBody(bool isDark, Color textColor) {
    switch (_mode) {
      case _MeasureMode.area:
        return _buildAreaDistanceBody(isDark, textColor, isArea: true);
      case _MeasureMode.distance:
        return _buildAreaDistanceBody(isDark, textColor, isArea: false);
      case _MeasureMode.location:
        return _buildLocationBody(isDark, textColor);
    }
  }

  Widget _buildAreaDistanceBody(bool isDark, Color textColor,
      {required bool isArea}) {
    // Unit picker
    final units = isArea
        ? _areaOptions.map((o) => o.label).toList()
        : _distOptions.map((o) => o.label).toList();
    final selectedIdx = isArea ? _areaIdx : _distIdx;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Unit selector
        Text(isArea ? 'Area Units' : 'Distance Units',
            style: TextStyle(
                fontFamily: 'Omnes', fontSize: 12, color: Colors.grey[600])),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 4,
          children: List.generate(units.length, (i) {
            final active = i == selectedIdx;
            return GestureDetector(
              onTap: () {
                setState(() {
                  if (isArea) {
                    _areaIdx = i;
                  } else {
                    _distIdx = i;
                  }
                  // Re-compute with new unit if we have a geometry
                  if (_measuring && _editor.isStarted) {
                    final geom = _editor.geometry;
                    if (geom != null && !geom.isEmpty) _computeResult(geom);
                  }
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: active
                      ? const Color(0xFF0c8355)
                      : (isDark ? Colors.white12 : const Color(0xFFF0F0F0)),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  units[i],
                  style: TextStyle(
                    fontFamily: 'Omnes',
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: active ? Colors.white : textColor,
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 14),

        // Instruction / result
        if (!_measuring && _result == null)
          Text(
            isArea
                ? 'Tap "Start" then draw a polygon on the map.\nDouble-tap to finish.'
                : 'Tap "Start" then draw a line on the map.\nDouble-tap to finish.',
            style: TextStyle(
                fontFamily: 'Omnes', fontSize: 12, color: Colors.grey[600]),
          ),

        if (_measuring)
          Text(
            isArea
                ? 'Draw polygon vertices on the map.\nDouble-tap to finish.'
                : 'Draw line vertices on the map.\nDouble-tap to finish.',
            style: const TextStyle(
                fontFamily: 'Omnes',
                fontSize: 12,
                color: Color(0xFF0c8355)),
          ),

        if (_result != null) ...[
          const SizedBox(height: 4),
          Text('Result',
              style: TextStyle(
                  fontFamily: 'Omnes', fontSize: 11, color: Colors.grey[500])),
          const SizedBox(height: 4),
          Text(
            _result!,
            style: TextStyle(
              fontFamily: 'Omnes',
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF0c8355),
            ),
          ),
        ],

        const SizedBox(height: 14),

        // Start / Stop button
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _measuring ? _stopEditor : _startEditor,
                icon: Icon(_measuring ? Icons.stop : Icons.play_arrow, size: 18),
                label: Text(
                  _measuring ? 'Finish' : 'Start',
                  style: const TextStyle(fontFamily: 'Omnes', fontSize: 14),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _measuring
                      ? Colors.red.shade600
                      : const Color(0xFF0c8355),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLocationBody(bool isDark, Color textColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_waitingForTap)
          Text(
            'Tap a location on the map to get its coordinates.',
            style: const TextStyle(
                fontFamily: 'Omnes',
                fontSize: 12,
                color: Color(0xFF0c8355)),
          ),
        if (!_waitingForTap && _locLat == null)
          Text(
            'Tap "Pick Location" then tap on the map.',
            style: TextStyle(
                fontFamily: 'Omnes', fontSize: 12, color: Colors.grey[600]),
          ),
        if (_locLat != null) ...[
          _CoordRow(label: 'Latitude',  value: _locLat!.toStringAsFixed(8), isDark: isDark),
          const SizedBox(height: 6),
          _CoordRow(label: 'Longitude', value: _locLon!.toStringAsFixed(8), isDark: isDark),
          const SizedBox(height: 4),
          Text(
            '(WGS84 Decimal Degrees)',
            style: TextStyle(
                fontFamily: 'Omnes', fontSize: 10, color: Colors.grey[500]),
          ),
        ],
        const SizedBox(height: 14),
        if (!_waitingForTap)
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _activateLocationMode,
              icon: const Icon(Icons.place_outlined, size: 18),
              label: const Text('Pick Location',
                  style: TextStyle(fontFamily: 'Omnes', fontSize: 14)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0c8355),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        if (_waitingForTap)
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _reset,
              icon: const Icon(Icons.cancel_outlined, size: 18),
              label: const Text('Cancel',
                  style: TextStyle(fontFamily: 'Omnes', fontSize: 14)),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
      ],
    );
  }
}

// ── Small helpers ─────────────────────────────────────────────────────────────

class _ModeTab extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;
  final bool isDark;

  const _ModeTab({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: active
              ? const Color(0xFF0c8355)
              : (isDark ? Colors.white12 : const Color(0xFFF0F0F0)),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                size: 15,
                color: active
                    ? Colors.white
                    : (isDark ? Colors.white60 : Colors.black54)),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Omnes',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: active
                    ? Colors.white
                    : (isDark ? Colors.white70 : const Color(0xFF0F0F0F)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CoordRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isDark;

  const _CoordRow({
    required this.label,
    required this.value,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final fillColor = isDark ? Colors.white10 : const Color(0xFFF5F5F5);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: fillColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Text('$label: ',
              style: TextStyle(
                  fontFamily: 'Omnes',
                  fontSize: 12,
                  color: Colors.grey[600])),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontFamily: 'Omnes',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : const Color(0xFF0F0F0F),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
