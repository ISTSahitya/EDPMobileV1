import 'dart:typed_data';

import 'package:arcgis_maps/arcgis_maps.dart';
import 'package:flutter/material.dart';

/// Native Legend sheet — reads LegendInfo from every operational layer
/// and renders symbol swatches + labels grouped by layer name.
class LegendSheet extends StatefulWidget {
  final ArcGISMap map;

  const LegendSheet({super.key, required this.map});

  @override
  State<LegendSheet> createState() => _LegendSheetState();
}

class _LegendSheetState extends State<LegendSheet> {
  List<_LayerLegend> _legend = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _buildLegend();
  }

  Future<void> _buildLegend() async {
    final entries = <_LayerLegend>[];

    for (final layer in widget.map.operationalLayers) {
      if (!layer.isVisible) continue;

      try {
        if (layer.loadStatus != LoadStatus.loaded) {
          await layer.load();
        }

        final infos = await layer.fetchLegendInfos();
        final items = <_LegendItem>[];

        for (final info in infos) {
          Uint8List? swatchBytes;
          try {
            final symbol = info.symbol;
            if (symbol != null) {
              final img = await symbol.createSwatch(screenScale: 2.0, width: 24, height: 24);
              swatchBytes = img.getEncodedBuffer();
            }
          } catch (_) {}

          items.add(_LegendItem(label: info.name, swatchBytes: swatchBytes));
        }

        if (items.isNotEmpty) {
          entries.add(_LayerLegend(name: layer.name, items: items));
        }
      } catch (_) {
        // Skip layers that fail
      }
    }

    if (mounted) setState(() { _legend = entries; _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF292a2b) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF0F0F0F);
    final subTextColor = isDark ? Colors.white70 : Colors.black54;

    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.75,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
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
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                const Icon(Icons.legend_toggle_outlined,
                    color: Color(0xFF0c8355), size: 20),
                const SizedBox(width: 8),
                Text(
                  'Legend',
                  style: TextStyle(
                    fontFamily: 'Omnes',
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: textColor,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          // Body
          Flexible(
            child: _loading
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: CircularProgressIndicator(
                        color: Color(0xFF0c8355),
                      ),
                    ),
                  )
                : _legend.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(32),
                        child: Center(
                          child: Text(
                            'No legend information available\nfor the visible layers.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Omnes',
                              color: subTextColor,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        padding: const EdgeInsets.fromLTRB(0, 8, 0, 16),
                        itemCount: _legend.length,
                        itemBuilder: (_, i) =>
                            _LayerSection(layer: _legend[i], isDark: isDark),
                      ),
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom + 4),
        ],
      ),
    );
  }
}

// ── Data classes ──────────────────────────────────────────────────────────────

class _LayerLegend {
  final String name;
  final List<_LegendItem> items;
  _LayerLegend({required this.name, required this.items});
}

class _LegendItem {
  final String label;
  final Uint8List? swatchBytes;
  _LegendItem({required this.label, this.swatchBytes});
}

// ── Widgets ───────────────────────────────────────────────────────────────────

class _LayerSection extends StatelessWidget {
  final _LayerLegend layer;
  final bool isDark;

  const _LayerSection({required this.layer, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final textColor = isDark ? Colors.white : const Color(0xFF0F0F0F);
    final subTextColor = isDark ? Colors.white70 : Colors.black87;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
          child: Text(
            layer.name,
            style: TextStyle(
              fontFamily: 'Omnes',
              fontWeight: FontWeight.w600,
              fontSize: 13,
              color: textColor,
            ),
          ),
        ),
        ...layer.items.map(
          (item) => Padding(
            padding: const EdgeInsets.fromLTRB(24, 3, 16, 3),
            child: Row(
              children: [
                _SwatchWidget(swatchBytes: item.swatchBytes),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    item.label.isNotEmpty ? item.label : '(no label)',
                    style: TextStyle(
                      fontFamily: 'Omnes',
                      fontSize: 12,
                      color: subTextColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const Divider(height: 1, indent: 16, endIndent: 16),
      ],
    );
  }
}

class _SwatchWidget extends StatelessWidget {
  final Uint8List? swatchBytes;

  const _SwatchWidget({this.swatchBytes});

  @override
  Widget build(BuildContext context) {
    if (swatchBytes == null || swatchBytes!.isEmpty) {
      return Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          color: const Color(0xFF0c8355).withOpacity(0.4),
          borderRadius: BorderRadius.circular(3),
        ),
      );
    }

    return SizedBox(
      width: 24,
      height: 24,
      child: Image.memory(
        swatchBytes!,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => Container(
          width: 20,
          height: 20,
          color: const Color(0xFF0c8355).withOpacity(0.3),
        ),
      ),
    );
  }
}
