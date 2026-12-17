import 'package:arcgis_maps/arcgis_maps.dart';
import 'package:edpapp/features/enviroportal/domain/map_layer.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Bottom-sheet panel showing ALL configured map services.
/// Mirrors React's MapGallery (toggle on/off) + MapContent (opacity/zoom).
///
/// When [allServices] is provided, the panel lets users add or remove any
/// service layer — same as clicking a service in the web's Map Gallery.
/// Layers already on the map get a visibility toggle + opacity slider.
class LayerPanel extends StatefulWidget {
  final ArcGISMap map;
  final ArcGISMapViewController? mapController;
  /// Full list of services from the backend (auto + non-auto, public + user).
  final List<MapLayer> allServices;

  const LayerPanel({
    super.key,
    required this.map,
    this.mapController,
    this.allServices = const [],
  });

  @override
  State<LayerPanel> createState() => _LayerPanelState();
}

class _LayerPanelState extends State<LayerPanel> {
  String _lang = 'en';

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (mounted) setState(() => _lang = p.getString('selectedLanguage') ?? 'en');
    });
  }

  /// Check if a service is currently on the map (by ID or URL match).
  bool _isOnMap(MapLayer svc) {
    return widget.map.operationalLayers.any(
      (l) => l.id == svc.id || l.name == svc.titleFor(_lang),
    );
  }

  /// Add a service to the map as ArcGISMapImageLayer.
  void _addLayer(MapLayer svc) {
    final uri = Uri.tryParse(svc.url);
    if (uri == null) return;
    final layer = ArcGISMapImageLayer.withUri(uri);
    layer.name = svc.titleFor(_lang);
    layer.id = svc.id;
    widget.map.operationalLayers.add(layer);
    setState(() {});
  }

  /// Remove a service from the map.
  void _removeLayer(MapLayer svc) {
    widget.map.operationalLayers.removeWhere(
      (l) => l.id == svc.id || l.name == svc.titleFor(_lang),
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // If we have the full service catalog, use it; otherwise fall back to
    // layers already on the map.
    final useServiceList = widget.allServices.isNotEmpty;
    final layers = widget.map.operationalLayers.toList();

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF292a2b) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 10),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[400],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: [
                const Icon(Icons.layers, size: 20, color: Color(0xFF0c8355)),
                const SizedBox(width: 8),
                Text(
                  'Layers',
                  style: TextStyle(
                    fontFamily: 'Omnes',
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: isDark ? Colors.white : const Color(0xFF0F0F0F),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          // ── Service catalog mode (all services from API) ───────────────────
          if (useServiceList)
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.6,
              ),
              child: widget.allServices.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(24),
                      child: Text('No map services available.',
                          style: TextStyle(fontFamily: 'Omnes', color: Colors.grey)),
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      itemCount: widget.allServices.length,
                      separatorBuilder: (_, __) => const Divider(height: 1, indent: 16),
                      itemBuilder: (_, i) {
                        final svc = widget.allServices[i];
                        final onMap = _isOnMap(svc);
                        final mapLayer = onMap
                            ? widget.map.operationalLayers.firstWhere(
                                (l) => l.id == svc.id || l.name == svc.titleFor(_lang),
                              )
                            : null;
                        return onMap && mapLayer != null
                            ? _LayerTile(
                                key: ValueKey(svc.id),
                                layer: mapLayer,
                                isDark: isDark,
                                mapController: widget.mapController,
                                onChanged: () => setState(() {}),
                                onRemove: () => _removeLayer(svc),
                              )
                            : _ServiceListTile(
                                key: ValueKey('svc_${svc.id}'),
                                title: svc.titleFor(_lang),
                                isDark: isDark,
                                onAdd: () => _addLayer(svc),
                              );
                      },
                    ),
            )
          // ── Fallback: show only layers already on the map ─────────────────
          else if (layers.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'No layers loaded',
                style: TextStyle(fontFamily: 'Omnes', color: Colors.grey),
              ),
            )
          else
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.6,
              ),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: layers.length,
                separatorBuilder: (_, __) => const Divider(height: 1, indent: 16),
                itemBuilder: (context, index) {
                  final layer = layers[index];
                  return _LayerTile(
                    key: ValueKey(layer.id),
                    layer: layer,
                    isDark: isDark,
                    mapController: widget.mapController,
                    onChanged: () => setState(() {}),
                  );
                },
              ),
            ),
          SizedBox(height: MediaQuery.of(context).padding.bottom + 8),
        ],
      ),
    );
  }
}

/// Tile for a service NOT yet on the map — shows an add (+) button.
class _ServiceListTile extends StatelessWidget {
  final String title;
  final bool isDark;
  final VoidCallback onAdd;

  const _ServiceListTile({
    super.key,
    required this.title,
    required this.isDark,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = isDark ? Colors.white70 : const Color(0xFF0F0F0F);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          const Icon(Icons.layers_outlined, size: 18, color: Colors.grey),
          const SizedBox(width: 10),
          Expanded(
            child: Text(title,
                style: TextStyle(fontFamily: 'Omnes', fontSize: 14, color: textColor)),
          ),
          IconButton(
            icon: const Icon(Icons.add_circle_outline,
                size: 22, color: Color(0xFF0c8355)),
            tooltip: 'Add to map',
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: onAdd,
          ),
        ],
      ),
    );
  }
}

class _LayerTile extends StatefulWidget {
  final Layer layer;
  final bool isDark;
  final ArcGISMapViewController? mapController;
  final VoidCallback onChanged;
  /// When set, shows a remove button instead of relying solely on the toggle.
  final VoidCallback? onRemove;

  const _LayerTile({
    super.key,
    required this.layer,
    required this.isDark,
    required this.onChanged,
    this.mapController,
    this.onRemove,
  });

  @override
  State<_LayerTile> createState() => _LayerTileState();
}

class _LayerTileState extends State<_LayerTile> {
  late double _opacity;

  @override
  void initState() {
    super.initState();
    _opacity = widget.layer.opacity;
  }

  Future<void> _zoomToLayer() async {
    final controller = widget.mapController;
    if (controller == null) return;
    try {
      // ArcGISMapImageLayer exposes fullExtent after it is loaded
      if (widget.layer is ArcGISMapImageLayer) {
        final ml = widget.layer as ArcGISMapImageLayer;
        await ml.load();
        final extent = ml.fullExtent;
        if (extent != null) {
          await controller.setViewpointGeometry(extent, paddingInDiPs: 40);
          return;
        }
      }
      // FeatureLayer fallback (in case mixed layer types are added later)
      if (widget.layer is FeatureLayer) {
        final fl = widget.layer as FeatureLayer;
        final extent = fl.featureTable?.extent;
        if (extent != null) {
          await controller.setViewpointGeometry(extent, paddingInDiPs: 40);
          return;
        }
      }
    } catch (_) {}
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Layer extent not available', style: TextStyle(fontFamily: 'Omnes')),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textColor = widget.isDark ? Colors.white : const Color(0xFF0F0F0F);
    final subColor = widget.isDark ? Colors.white60 : Colors.black54;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Layer name + visibility toggle + zoom button ──────────────────
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.layer.name.isNotEmpty ? widget.layer.name : 'Unnamed layer',
                  style: TextStyle(
                    fontFamily: 'Omnes',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
              ),
              // Zoom to extent
              if (widget.mapController != null)
                IconButton(
                  icon: Icon(Icons.zoom_in_map, size: 20, color: subColor),
                  tooltip: 'Zoom to layer',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: _zoomToLayer,
                ),
              const SizedBox(width: 4),
              // Remove from map (only shown in service-catalog mode)
              if (widget.onRemove != null)
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline,
                      size: 20, color: Colors.redAccent),
                  tooltip: 'Remove from map',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: widget.onRemove,
                ),
              const SizedBox(width: 4),
              // Visibility toggle
              Switch.adaptive(
                value: widget.layer.isVisible,
                activeColor: const Color(0xFF0c8355),
                onChanged: (_) {
                  setState(() => widget.layer.isVisible = !widget.layer.isVisible);
                  widget.onChanged();
                },
              ),
            ],
          ),

          // ── Opacity slider (only when layer is visible) ───────────────────
          if (widget.layer.isVisible) ...[
            Row(
              children: [
                Icon(Icons.opacity, size: 14, color: subColor),
                const SizedBox(width: 6),
                Text(
                  'Opacity',
                  style: TextStyle(
                    fontFamily: 'Omnes',
                    fontSize: 12,
                    color: subColor,
                  ),
                ),
                const Spacer(),
                Text(
                  '${(_opacity * 100).round()}%',
                  style: TextStyle(
                    fontFamily: 'Omnes',
                    fontSize: 12,
                    color: subColor,
                  ),
                ),
              ],
            ),
            SliderTheme(
              data: SliderThemeData(
                trackHeight: 2,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
                activeTrackColor: const Color(0xFF0c8355),
                inactiveTrackColor: const Color(0xFF0c8355).withOpacity(0.2),
                thumbColor: const Color(0xFF0c8355),
                overlayColor: const Color(0xFF0c8355).withOpacity(0.15),
              ),
              child: Slider(
                value: _opacity,
                min: 0.0,
                max: 1.0,
                onChanged: (value) {
                  setState(() {
                    _opacity = value;
                    widget.layer.opacity = value;
                  });
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}
