import 'package:flutter/material.dart';

/// The expandable tool palette shown when the user taps the "+" button.
/// Only contains tools that are fully implemented natively via ArcGIS SDK.
enum MapTool {
  layers,
  basemap,
  search,
  measure,
  gotoPoint,
  legend,
}

class MapToolsPanel extends StatelessWidget {
  final void Function(MapTool) onToolSelected;

  const MapToolsPanel({super.key, required this.onToolSelected});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final tools = [
      _ToolItem(MapTool.layers,   Icons.layers_outlined,       'Layers'),
      _ToolItem(MapTool.basemap,  Icons.map_outlined,           'Basemap'),
      _ToolItem(MapTool.search,   Icons.search,                 'Search'),
      _ToolItem(MapTool.measure,  Icons.straighten_outlined,    'Measure'),
      _ToolItem(MapTool.gotoPoint,Icons.my_location_outlined,   'Go To Point'),
      _ToolItem(MapTool.legend,   Icons.legend_toggle_outlined, 'Legend'),
    ];

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF292a2b) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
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
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Map Tools',
                style: TextStyle(
                  fontFamily: 'Omnes',
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: isDark ? Colors.white : const Color(0xFF0F0F0F),
                ),
              ),
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            child: GridView.count(
              crossAxisCount: 4,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: tools
                  .map((t) => _ToolButton(
                        item: t,
                        isDark: isDark,
                        onTap: () {
                          Navigator.pop(context);
                          onToolSelected(t.tool);
                        },
                      ))
                  .toList(),
            ),
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom + 4),
        ],
      ),
    );
  }
}

class _ToolItem {
  final MapTool tool;
  final IconData icon;
  final String label;
  _ToolItem(this.tool, this.icon, this.label);
}

class _ToolButton extends StatelessWidget {
  final _ToolItem item;
  final bool isDark;
  final VoidCallback onTap;

  const _ToolButton({
    required this.item,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = isDark ? Colors.white : const Color(0xFF0F0F0F);

    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withOpacity(0.07)
                  : const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(item.icon,
                size: 24, color: const Color(0xFF0c8355)),
          ),
          const SizedBox(height: 6),
          Text(
            item.label,
            style: TextStyle(
              fontFamily: 'Omnes',
              fontSize: 11,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}
