import 'dart:async';

import 'package:arcgis_maps/arcgis_maps.dart';
import 'package:edpapp/features/enviroportal/data/repositories/map_service_repository.dart';
import 'package:edpapp/features/enviroportal/data/services/portal_token_service.dart';
import 'package:edpapp/features/enviroportal/domain/map_layer.dart';
import 'package:edpapp/features/enviroportal/presentation/widgets/basemap_gallery.dart';
import 'package:edpapp/features/enviroportal/presentation/widgets/coordinate_bar.dart';
import 'package:edpapp/features/enviroportal/presentation/widgets/goto_point_sheet.dart';
import 'package:edpapp/features/enviroportal/presentation/widgets/identify_result_sheet.dart';
import 'package:edpapp/features/enviroportal/presentation/widgets/layer_panel.dart';
import 'package:edpapp/features/enviroportal/presentation/widgets/map_tools_panel.dart';
import 'package:edpapp/features/enviroportal/presentation/widgets/legend_sheet.dart';
import 'package:edpapp/features/enviroportal/presentation/widgets/measurement_sheet.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class EnviroportalMapScreen extends StatefulWidget {
  static const String routeName = '/enviroportalMap';

  final String? webMapId;
  final String title;

  const EnviroportalMapScreen({
    super.key,
    this.webMapId,
    this.title = 'Enviroportal',
  });

  @override
  State<EnviroportalMapScreen> createState() => _EnviroportalMapScreenState();
}

class _EnviroportalMapScreenState extends State<EnviroportalMapScreen> {
  static const String _portalUrl = 'https://gis12.smartgeoapps.com/portal';
  static const String _defaultWebMapId = 'cc93969413884680a1913c629da18304';

  final ArcGISMapViewController _mapViewController =
      ArcGISMapView.createController();

  ArcGISMap? _map;
  bool _isLoading = true;
  String? _errorMessage;
  List<MapLayer> _allServices = [];
  String? _edpToken;

  // Measurement tool state
  final _measureController = MeasurementController();
  bool _measureOpen = false;

  // Coordinate bar state
  double _lat = 23.8969;
  double _lon = 54.0821;
  int _scale = 1000000;
  StreamSubscription<void>? _viewpointSub;

  @override
  void initState() {
    super.initState();
    _initMap();
  }

  @override
  void dispose() {
    _viewpointSub?.cancel();
    super.dispose();
  }

  // ── Init ──────────────────────────────────────────────────────────────────

  Future<void> _initMap() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      _edpToken = prefs.getString('user_access_token') ?? '';
      await _registerPortalCredential();
      _map = await _buildMap();
      _allServices = await _fetchMapServices();
      if (mounted) setState(() => _isLoading = false);
    } catch (e) {
      if (mounted) setState(() { _isLoading = false; _errorMessage = e.toString(); });
    }
  }

  Future<void> _registerPortalCredential() async {
    if (_edpToken == null || _edpToken!.isEmpty) return;
    try {
      String? portalToken = await PortalTokenService.instance.getToken();
      portalToken ??= _edpToken;
      if (portalToken == null || portalToken.isEmpty) return;

      final tokenInfo = TokenInfo.create(
        accessToken: portalToken,
        expirationDate: DateTime.now().add(const Duration(hours: 2)),
        isSslRequired: true,
      );
      if (tokenInfo == null) return;

      final store = ArcGISEnvironment.authenticationManager.arcGISCredentialStore;
      for (final url in [_portalUrl, '$_portalUrl/sharing/rest', 'https://gis12.smartgeoapps.com']) {
        try {
          store.add(credential: PregeneratedTokenCredential(
            uri: Uri.parse(url),
            tokenInfo: tokenInfo,
            referer: _portalUrl,
          ));
        } catch (_) {}
      }
    } catch (_) {}
  }

  Future<ArcGISMap> _buildMap() async {
    final webMapId = widget.webMapId ?? _defaultWebMapId;
    try {
      final portal = Portal(Uri.parse(_portalUrl), connection: PortalConnection.authenticated);
      final portalItem = PortalItem.withPortalAndItemId(portal: portal, itemId: webMapId);
      final webMap = ArcGISMap.withItem(portalItem);
      await webMap.load();
      if (webMap.loadStatus == LoadStatus.loaded) return webMap;
    } catch (_) {}

    // Fallback: satellite basemap centred on Abu Dhabi
    final map = ArcGISMap.withBasemap(Basemap.withStyle(BasemapStyle.arcGISImagery));
    map.initialViewpoint = Viewpoint.withLatLongScale(latitude: 23.8969, longitude: 54.0821, scale: 1000000);
    return map;
  }

  Future<List<MapLayer>> _fetchMapServices() async {
    try {
      return await MapServiceRepository().getMapServices();
    } catch (_) {
      return [];
    }
  }

  // ── Tool actions ──────────────────────────────────────────────────────────

  void _showToolsMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => MapToolsPanel(onToolSelected: _handleTool),
    );
  }

  void _handleTool(MapTool tool) {
    switch (tool) {
      case MapTool.layers:
        _showLayers();
      case MapTool.basemap:
        _showBasemapGallery();
      case MapTool.measure:
        _toggleMeasure();
      case MapTool.gotoPoint:
        _showGotoPoint();
      case MapTool.search:
        _showSearchBar();
      case MapTool.legend:
        _showLegend();
    }
  }

  void _showLegend() {
    if (_map == null) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => LegendSheet(map: _map!),
    );
  }

  void _showLayers() {
    if (_map == null) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => LayerPanel(
        map: _map!,
        mapController: _mapViewController,
        allServices: _allServices,
      ),
    );
  }

  void _showBasemapGallery() {
    if (_map == null) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BasemapGallery(
        map: _map!,
        onChanged: () => setState(() {}),
      ),
    );
  }

  void _toggleMeasure() {
    setState(() => _measureOpen = !_measureOpen);
  }

  void _showGotoPoint() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => GotoPointSheet(mapController: _mapViewController),
    );
  }

  void _showSearchBar() {
    showDialog(
      context: context,
      builder: (ctx) => _MapSearchDialog(mapController: _mapViewController),
    );
  }

  // ── Identify on tap ───────────────────────────────────────────────────────

  Future<void> _onMapTap(Offset screenPoint) async {
    // If measurement sheet is open and waiting for a location tap — forward it
    if (_measureOpen && _measureController.forwardTap(screenPoint)) return;

    if (_map == null) return;
    try {
      final results = await _mapViewController.identifyLayers(
        screenPoint: screenPoint,
        tolerance: 12,
        returnPopupsOnly: false,
      );
      final nonEmpty = results.where((r) => r.geoElements.isNotEmpty).toList();
      if (!mounted) return;
      if (nonEmpty.isEmpty) return;
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => IdentifyResultSheet(results: nonEmpty),
      );
    } catch (_) {}
  }

  // ── Viewpoint change → update coordinate bar ─────────────────────────────

  void _onViewpointChanged() {
    final vp = _mapViewController.getCurrentViewpoint(ViewpointType.centerAndScale);
    if (vp == null) return;
    final center = vp.targetGeometry;
    if (center is! ArcGISPoint) return;
    // Project to WGS84 if needed
    ArcGISPoint wgs;
    if (center.spatialReference?.wkid == 4326) {
      wgs = center;
    } else {
      final projected = GeometryEngine.project(center, outputSpatialReference: SpatialReference.wgs84);
      if (projected is! ArcGISPoint) return;
      wgs = projected;
    }
    final newScale = vp.targetScale.round();
    if ((wgs.y - _lat).abs() > 0.00001 ||
        (wgs.x - _lon).abs() > 0.00001 ||
        newScale != _scale) {
      setState(() {
        _lat = wgs.y;
        _lon = wgs.x;
        _scale = newScale;
      });
    }
  }

  // ── Zoom helpers ──────────────────────────────────────────────────────────

  void _zoomIn() {
    final vp = _mapViewController.getCurrentViewpoint(ViewpointType.centerAndScale);
    if (vp == null) return;
    _mapViewController.setViewpointCenter(
      vp.targetGeometry as ArcGISPoint,
      scale: vp.targetScale / 2,
    );
  }

  void _zoomOut() {
    final vp = _mapViewController.getCurrentViewpoint(ViewpointType.centerAndScale);
    if (vp == null) return;
    _mapViewController.setViewpointCenter(
      vp.targetGeometry as ArcGISPoint,
      scale: vp.targetScale * 2,
    );
  }

  void _zoomHome() {
    _mapViewController.setViewpointCenter(
      ArcGISPoint(x: 54.0821, y: 23.8969, spatialReference: SpatialReference.wgs84),
      scale: 1000000,
    );
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final appBarBg = isDark ? const Color(0xFF1e1e1f) : const Color(0xFF004975);
    final fabBg = isDark ? const Color(0xFF292a2b) : Colors.white;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: appBarBg,
        foregroundColor: Colors.white,
        title: Text(
          widget.title,
          style: const TextStyle(fontFamily: 'Omnes', fontWeight: FontWeight.w600, fontSize: 17),
        ),
        actions: [
          if (!_isLoading && _errorMessage == null) ...[
            IconButton(
              icon: const Icon(Icons.layers_outlined),
              tooltip: 'Layers',
              onPressed: _showLayers,
            ),
            IconButton(
              icon: const Icon(Icons.search),
              tooltip: 'Search',
              onPressed: _showSearchBar,
            ),
          ],
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Reload',
            onPressed: _initMap,
          ),
        ],
      ),
      body: _buildBody(isDark),
      // Zoom controls + tools button
      floatingActionButton: (!_isLoading && _errorMessage == null)
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FloatingActionButton.small(
                  heroTag: 'zoom_in',
                  backgroundColor: fabBg,
                  foregroundColor: const Color(0xFF0c8355),
                  tooltip: 'Zoom in',
                  onPressed: _zoomIn,
                  child: const Icon(Icons.add),
                ),
                const SizedBox(height: 6),
                FloatingActionButton.small(
                  heroTag: 'zoom_out',
                  backgroundColor: fabBg,
                  foregroundColor: const Color(0xFF0c8355),
                  tooltip: 'Zoom out',
                  onPressed: _zoomOut,
                  child: const Icon(Icons.remove),
                ),
                const SizedBox(height: 6),
                FloatingActionButton.small(
                  heroTag: 'home',
                  backgroundColor: fabBg,
                  foregroundColor: const Color(0xFF0c8355),
                  tooltip: 'Home',
                  onPressed: _zoomHome,
                  child: const Icon(Icons.home_outlined),
                ),
                const SizedBox(height: 10),
                FloatingActionButton(
                  heroTag: 'tools',
                  backgroundColor: const Color(0xFF0c8355),
                  foregroundColor: Colors.white,
                  tooltip: 'Map Tools',
                  onPressed: _showToolsMenu,
                  child: const Icon(Icons.widgets_outlined),
                ),
              ],
            )
          : null,
    );
  }

  Widget _buildBody(bool isDark) {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: Color(0xFF0c8355)),
            SizedBox(height: 16),
            Text('Loading map…', style: TextStyle(fontFamily: 'Omnes', color: Colors.grey)),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.map_outlined, size: 64, color: Colors.grey),
              const SizedBox(height: 16),
              const Text('Could not load map',
                  style: TextStyle(fontFamily: 'Omnes', fontWeight: FontWeight.bold, fontSize: 18)),
              const SizedBox(height: 8),
              Text(_errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontFamily: 'Omnes', color: Colors.grey, fontSize: 13)),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0c8355), foregroundColor: Colors.white),
                onPressed: _initMap,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry', style: TextStyle(fontFamily: 'Omnes')),
              ),
            ],
          ),
        ),
      );
    }

    if (_map == null) return const SizedBox.shrink();

    return Stack(
      children: [
        // ── ArcGIS map ──────────────────────────────────────────────────────
        ArcGISMapView(
          controllerProvider: () => _mapViewController,
          onMapViewReady: () {
            _mapViewController.arcGISMap = _map;
            _viewpointSub = _mapViewController.onViewpointChanged.listen((_) => _onViewpointChanged());
          },
          onTap: _onMapTap,
        ),

        // ── Coordinate bar ──────────────────────────────────────────────────
        Positioned(
          left: 0,
          right: 0,
          bottom: 8,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: CoordinateBar(
              latitude: _lat,
              longitude: _lon,
              scale: _scale,
            ),
          ),
        ),

        // ── Measurement sheet pinned at bottom ──────────────────────────────
        if (_measureOpen)
          Positioned(
            left: 0, right: 0, bottom: 0,
            child: MeasurementSheet(
              mapController: _mapViewController,
              controller: _measureController,
              onClose: () => setState(() => _measureOpen = false),
            ),
          ),
      ],
    );
  }
}

// ── Simple place-name search dialog ──────────────────────────────────────────

class _MapSearchDialog extends StatefulWidget {
  final ArcGISMapViewController mapController;
  const _MapSearchDialog({required this.mapController});

  @override
  State<_MapSearchDialog> createState() => _MapSearchDialogState();
}

class _MapSearchDialogState extends State<_MapSearchDialog> {
  final _ctrl = TextEditingController();
  final _locator = LocatorTask.withUri(
    Uri.parse('https://geocode-api.arcgis.com/arcgis/rest/services/World/GeocodeServer'),
  );
  List<GeocodeResult> _results = [];
  bool _searching = false;

  Future<void> _search() async {
    final q = _ctrl.text.trim();
    if (q.isEmpty) return;
    setState(() { _searching = true; _results = []; });
    try {
      final params = GeocodeParameters();
      params.maxResults = 6;
      params.outputSpatialReference = SpatialReference.wgs84;
      final r = await _locator.geocode(searchText: q, parameters: params);
      if (mounted) setState(() { _results = r; _searching = false; });
    } catch (_) {
      if (mounted) setState(() => _searching = false);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AlertDialog(
      backgroundColor: isDark ? const Color(0xFF292a2b) : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text('Search Location',
          style: TextStyle(fontFamily: 'Omnes', fontWeight: FontWeight.bold, fontSize: 16)),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _ctrl,
              autofocus: true,
              style: const TextStyle(fontFamily: 'Omnes'),
              decoration: InputDecoration(
                hintText: 'Search place or address…',
                hintStyle: const TextStyle(fontFamily: 'Omnes', color: Colors.grey),
                suffixIcon: _searching
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(width: 18, height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF0c8355))))
                    : IconButton(icon: const Icon(Icons.search, color: Color(0xFF0c8355)), onPressed: _search),
                filled: true,
                fillColor: isDark ? Colors.white10 : const Color(0xFFF5F5F5),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
              ),
              onSubmitted: (_) => _search(),
            ),
            if (_results.isNotEmpty) ...[
              const SizedBox(height: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 240),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: _results.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (_, i) {
                    final r = _results[i];
                    return ListTile(
                      dense: true,
                      leading: const Icon(Icons.place_outlined, color: Color(0xFF0c8355), size: 20),
                      title: Text(r.label,
                          style: TextStyle(
                              fontFamily: 'Omnes', fontSize: 13,
                              color: isDark ? Colors.white : const Color(0xFF0F0F0F))),
                      onTap: () {
                        final pt = r.displayLocation;
                        if (pt != null) {
                          widget.mapController.setViewpointCenter(pt, scale: 50000);
                        }
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel', style: TextStyle(fontFamily: 'Omnes', color: Colors.grey)),
        ),
      ],
    );
  }
}
