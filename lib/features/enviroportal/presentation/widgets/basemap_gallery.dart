import 'dart:convert';

import 'package:arcgis_maps/arcgis_maps.dart';
import 'package:edpapp/features/enviroportal/data/repositories/map_service_repository.dart';
import 'package:edpapp/features/enviroportal/domain/satellite_map.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ── ESRI standard basemap options ─────────────────────────────────────────────
class _EsriOption {
  final String label;
  final BasemapStyle style;
  final IconData icon;
  final Color color;
  const _EsriOption({
    required this.label,
    required this.style,
    required this.icon,
    required this.color,
  });
}

const _esriOptions = [
  _EsriOption(label: 'Imagery', style: BasemapStyle.arcGISImagery, icon: Icons.satellite_alt, color: Color(0xFF1565C0)),
  _EsriOption(label: 'Streets', style: BasemapStyle.arcGISStreets, icon: Icons.map, color: Color(0xFF2E7D32)),
  _EsriOption(label: 'Topographic', style: BasemapStyle.arcGISTopographic, icon: Icons.terrain, color: Color(0xFF558B2F)),
  _EsriOption(label: 'Light Gray', style: BasemapStyle.arcGISLightGray, icon: Icons.grid_on, color: Color(0xFF757575)),
  _EsriOption(label: 'Dark Gray', style: BasemapStyle.arcGISDarkGray, icon: Icons.dark_mode, color: Color(0xFF424242)),
  _EsriOption(label: 'Navigation', style: BasemapStyle.arcGISNavigation, icon: Icons.navigation, color: Color(0xFF00838F)),
  _EsriOption(label: 'Oceans', style: BasemapStyle.arcGISOceans, icon: Icons.water, color: Color(0xFF006064)),
  _EsriOption(label: 'Topo Vector', style: BasemapStyle.arcGISTopographic, icon: Icons.layers, color: Color(0xFF6A1B9A)),
];

/// Bottom-sheet Basemap Gallery — matches the web's 4-section accordion:
///
///  0. Gov Basemaps (DGE)   — from /PortalConfig/activeSatelliteMaps where URL contains arcgis.sdi.abudhabi.ae
///  1. Imagery Basemaps     — remaining entries from the same API
///  2. ESRI Basemaps        — standard ArcGIS styles (hardcoded)
///  3. Google Basemaps      — WebTileLayer using mt0-mt3.google.com
///
/// Mirrors: BasemapGallery.js → fetchBasemaps() → loadBasemapLayers() → getGoogleBasemap()
class BasemapGallery extends StatefulWidget {
  final ArcGISMap map;
  final VoidCallback? onChanged;

  const BasemapGallery({super.key, required this.map, this.onChanged});

  @override
  State<BasemapGallery> createState() => _BasemapGalleryState();
}

class _BasemapGalleryState extends State<BasemapGallery> {
  final _repo = MapServiceRepository();

  // Current selection tracking
  String? _selectedId; // for DGE/Imagery/Google (by SatelliteMap.id or 'google')
  BasemapStyle? _selectedStyle; // for ESRI

  // Loaded data
  List<SatelliteMap> _dge = [];
  List<SatelliteMap> _imagery = [];
  bool _loading = true;
  String _lang = 'en';

  // Active accordion section index
  int _activeSection = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    _lang = prefs.getString('selectedLanguage') ?? 'en';

    final maps = await _repo.getActiveSatelliteMaps();

    if (!mounted) return;
    setState(() {
      // Split by DGE vs Imagery — mirrors web:
      // hasSDI = bmap.baseLayers?.some(bl => bl.url.includes("arcgis.sdi.abudhabi.ae"))
      _dge = maps.where((m) => m.isDge).toList();
      _imagery = maps.where((m) => !m.isDge).toList();
      _loading = false;
    });
  }

  // ── Basemap application ────────────────────────────────────────────────────

  void _applyFromSatelliteMap(SatelliteMap svc) {
    final uri = Uri.tryParse(svc.url);
    if (uri == null) return;
    final baseLayer = ArcGISMapImageLayer.withUri(uri);
    baseLayer.name = svc.nameFor(_lang);
    widget.map.basemap = Basemap.withBaseLayer(baseLayer);
    setState(() {
      _selectedId = svc.id;
      _selectedStyle = null;
    });
    widget.onChanged?.call();
    Navigator.pop(context);
  }

  void _applyGoogle() {
    // Mirrors web getGoogleBasemap():
    // urlTemplate: "https://{subDomain}.google.com/vt/lyrs=y&x={col}&y={row}&z={level}&hl=${lang}"
    // subDomains: ["mt0","mt1","mt2","mt3"]
    final googleLayer = WebTiledLayer(
      template: 'https://{subDomain}.google.com/vt/lyrs=y&x={col}&y={row}&z={level}&hl=$_lang',
      subDomains: ['mt0', 'mt1', 'mt2', 'mt3'],
    );
    googleLayer.name = 'Google Satellite';
    widget.map.basemap = Basemap.withBaseLayer(googleLayer);
    setState(() {
      _selectedId = 'google';
      _selectedStyle = null;
    });
    widget.onChanged?.call();
    Navigator.pop(context);
  }

  void _applyEsri(_EsriOption opt) {
    widget.map.basemap = Basemap.withStyle(opt.style);
    setState(() {
      _selectedStyle = opt.style;
      _selectedId = null;
    });
    widget.onChanged?.call();
    Navigator.pop(context);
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
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: [
                const Icon(Icons.map_outlined, size: 20, color: Color(0xFF0c8355)),
                const SizedBox(width: 8),
                Text('Basemap Gallery',
                    style: TextStyle(
                        fontFamily: 'Omnes',
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: textColor)),
              ],
            ),
          ),
          const Divider(height: 1),

          if (_loading)
            const Padding(
              padding: EdgeInsets.all(32),
              child: CircularProgressIndicator(color: Color(0xFF0c8355)),
            )
          else
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.65,
              ),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _Section(
                      title: 'Gov Basemaps',
                      index: 0,
                      activeIndex: _activeSection,
                      isDark: isDark,
                      textColor: textColor,
                      onTap: (i) => setState(() => _activeSection = _activeSection == i ? -1 : i),
                      child: _dge.isEmpty
                          ? _emptyMsg(isDark)
                          : _SatelliteGrid(
                              items: _dge,
                              lang: _lang,
                              selectedId: _selectedId,
                              isDark: isDark,
                              onSelect: _applyFromSatelliteMap,
                            ),
                    ),
                    _Section(
                      title: 'Imagery Basemaps',
                      index: 1,
                      activeIndex: _activeSection,
                      isDark: isDark,
                      textColor: textColor,
                      onTap: (i) => setState(() => _activeSection = _activeSection == i ? -1 : i),
                      child: _imagery.isEmpty
                          ? _emptyMsg(isDark)
                          : _SatelliteGrid(
                              items: _imagery,
                              lang: _lang,
                              selectedId: _selectedId,
                              isDark: isDark,
                              onSelect: _applyFromSatelliteMap,
                            ),
                    ),
                    _Section(
                      title: 'ESRI Basemaps',
                      index: 2,
                      activeIndex: _activeSection,
                      isDark: isDark,
                      textColor: textColor,
                      onTap: (i) => setState(() => _activeSection = _activeSection == i ? -1 : i),
                      child: _EsriGrid(
                        selectedStyle: _selectedStyle,
                        isDark: isDark,
                        onSelect: _applyEsri,
                      ),
                    ),
                    _Section(
                      title: 'Google Basemaps',
                      index: 3,
                      activeIndex: _activeSection,
                      isDark: isDark,
                      textColor: textColor,
                      onTap: (i) => setState(() => _activeSection = _activeSection == i ? -1 : i),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: GestureDetector(
                          onTap: _applyGoogle,
                          child: _BasemapThumbnail(
                            label: 'Google Satellite',
                            isSelected: _selectedId == 'google',
                            isDark: isDark,
                            child: const Icon(Icons.satellite, size: 32, color: Color(0xFF1565C0)),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          SizedBox(height: MediaQuery.of(context).padding.bottom + 8),
        ],
      ),
    );
  }

  Widget _emptyMsg(bool isDark) => Padding(
        padding: const EdgeInsets.all(16),
        child: Text('No basemaps available',
            style: TextStyle(
                fontFamily: 'Omnes',
                color: isDark ? Colors.white54 : Colors.black38)),
      );
}

// ── Accordion section ─────────────────────────────────────────────────────────

class _Section extends StatelessWidget {
  final String title;
  final int index;
  final int activeIndex;
  final bool isDark;
  final Color textColor;
  final void Function(int) onTap;
  final Widget child;

  const _Section({
    required this.title,
    required this.index,
    required this.activeIndex,
    required this.isDark,
    required this.textColor,
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final isOpen = activeIndex == index;
    final headerBg = isDark ? const Color(0xFF3a3b3c) : const Color(0xFFF5F5F5);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () => onTap(index),
          child: Container(
            color: headerBg,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Text(title,
                    style: TextStyle(
                        fontFamily: 'Omnes',
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: textColor)),
                const Spacer(),
                Icon(
                  isOpen ? Icons.expand_less : Icons.expand_more,
                  color: textColor,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
        if (isOpen) child,
        Divider(height: 1, color: isDark ? Colors.white12 : Colors.black12),
      ],
    );
  }
}

// ── Satellite/imagery grid ────────────────────────────────────────────────────

class _SatelliteGrid extends StatelessWidget {
  final List<SatelliteMap> items;
  final String lang;
  final String? selectedId;
  final bool isDark;
  final void Function(SatelliteMap) onSelect;

  const _SatelliteGrid({
    required this.items,
    required this.lang,
    required this.selectedId,
    required this.isDark,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 0.9,
        crossAxisSpacing: 6,
        mainAxisSpacing: 6,
      ),
      itemCount: items.length,
      itemBuilder: (_, i) {
        final svc = items[i];
        final isSelected = selectedId == svc.id;
        return GestureDetector(
          onTap: () => onSelect(svc),
          child: _BasemapThumbnail(
            label: svc.nameFor(lang),
            isSelected: isSelected,
            isDark: isDark,
            thumbnailBase64: svc.thumbnailBase64,
            thumbnailMime: svc.thumbnailMime,
            child: const Icon(Icons.satellite_alt, size: 28, color: Color(0xFF1565C0)),
          ),
        );
      },
    );
  }
}

// ── ESRI grid ─────────────────────────────────────────────────────────────────

class _EsriGrid extends StatelessWidget {
  final BasemapStyle? selectedStyle;
  final bool isDark;
  final void Function(_EsriOption) onSelect;

  const _EsriGrid({
    required this.selectedStyle,
    required this.isDark,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        childAspectRatio: 0.85,
        crossAxisSpacing: 4,
        mainAxisSpacing: 4,
      ),
      itemCount: _esriOptions.length,
      itemBuilder: (_, i) {
        final opt = _esriOptions[i];
        final isSelected = selectedStyle == opt.style;
        return GestureDetector(
          onTap: () => onSelect(opt),
          child: _BasemapThumbnail(
            label: opt.label,
            isSelected: isSelected,
            isDark: isDark,
            iconColor: opt.color,
            child: Icon(opt.icon, size: 26, color: opt.color),
          ),
        );
      },
    );
  }
}

// ── Shared thumbnail tile ─────────────────────────────────────────────────────

class _BasemapThumbnail extends StatelessWidget {
  final String label;
  final bool isSelected;
  final bool isDark;
  final Widget child;
  final Color? iconColor;
  final String? thumbnailBase64;
  final String? thumbnailMime;

  const _BasemapThumbnail({
    required this.label,
    required this.isSelected,
    required this.isDark,
    required this.child,
    this.iconColor,
    this.thumbnailBase64,
    this.thumbnailMime,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = isDark ? Colors.white : const Color(0xFF0F0F0F);

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Stack(
          alignment: Alignment.bottomRight,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: (iconColor ?? const Color(0xFF1565C0)).withOpacity(isDark ? 0.4 : 0.12),
                borderRadius: BorderRadius.circular(10),
                border: isSelected
                    ? Border.all(color: const Color(0xFF0c8355), width: 2.5)
                    : Border.all(
                        color: isDark ? Colors.white12 : Colors.black12,
                        width: 1,
                      ),
              ),
              clipBehavior: Clip.antiAlias,
              child: thumbnailBase64 != null && thumbnailMime != null
                  ? Image.memory(
                      base64Decode(thumbnailBase64!),
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => child,
                    )
                  : Center(child: child),
            ),
            if (isSelected)
              Container(
                width: 18,
                height: 18,
                decoration: const BoxDecoration(
                  color: Color(0xFF0c8355),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, size: 11, color: Colors.white),
              ),
          ],
        ),
        const SizedBox(height: 5),
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Omnes',
            fontSize: 10,
            color: textColor,
          ),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
