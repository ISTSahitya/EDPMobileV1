import 'package:arcgis_maps/arcgis_maps.dart';
import 'package:flutter/material.dart';

/// Displays feature attributes returned by an identify operation.
/// Mirrors React's Identify.js / IdentifyResult.js components.
class IdentifyResultSheet extends StatelessWidget {
  final List<IdentifyLayerResult> results;

  const IdentifyResultSheet({super.key, required this.results});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF292a2b) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF0F0F0F);

    // Flatten all features across layers
    final features = <_FeatureEntry>[];
    for (final layerResult in results) {
      for (final geoElement in layerResult.geoElements) {
        features.add(_FeatureEntry(
          layerName: layerResult.layerContent.name,
          attributes: geoElement.attributes,
        ));
      }
    }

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
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: [
                const Icon(Icons.info_outline,
                    size: 20, color: Color(0xFF0c8355)),
                const SizedBox(width: 8),
                Text(
                  'Feature Info',
                  style: TextStyle(
                    fontFamily: 'Omnes',
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: textColor,
                  ),
                ),
                const Spacer(),
                Text(
                  '${features.length} result${features.length == 1 ? '' : 's'}',
                  style: const TextStyle(
                      fontFamily: 'Omnes',
                      fontSize: 12,
                      color: Colors.grey),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          if (features.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'No features found at this location.',
                style: TextStyle(fontFamily: 'Omnes', color: Colors.grey[600]),
              ),
            )
          else
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.55,
              ),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: features.length,
                itemBuilder: (_, i) =>
                    _FeatureTile(entry: features[i], isDark: isDark),
              ),
            ),
          SizedBox(height: MediaQuery.of(context).padding.bottom + 8),
        ],
      ),
    );
  }
}

class _FeatureEntry {
  final String layerName;
  final Map<String, Object?> attributes;
  _FeatureEntry({required this.layerName, required this.attributes});
}

class _FeatureTile extends StatelessWidget {
  final _FeatureEntry entry;
  final bool isDark;

  const _FeatureTile({required this.entry, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final labelColor = isDark ? Colors.grey[300]! : const Color(0xFF898989);
    final valColor = isDark ? Colors.white : const Color(0xFF0F0F0F);

    // Filter out null/empty values and system fields like Shape
    final attrs = entry.attributes.entries
        .where((e) =>
            e.value != null &&
            e.value.toString().isNotEmpty &&
            !e.key.toLowerCase().startsWith('shape'))
        .toList();

    return ExpansionTile(
      tilePadding: const EdgeInsets.symmetric(horizontal: 16),
      title: Text(
        entry.layerName,
        style: TextStyle(
          fontFamily: 'Omnes',
          fontWeight: FontWeight.w600,
          fontSize: 13,
          color: valColor,
        ),
      ),
      children: attrs.isEmpty
          ? [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Text('No attributes',
                    style:
                        TextStyle(fontFamily: 'Omnes', color: Colors.grey)),
              )
            ]
          : attrs
              .map(
                (e) => Padding(
                  padding: const EdgeInsets.fromLTRB(16, 2, 16, 2),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 130,
                        child: Text(
                          e.key,
                          style: TextStyle(
                            fontFamily: 'Omnes',
                            fontSize: 12,
                            color: labelColor,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          e.value.toString(),
                          style: TextStyle(
                            fontFamily: 'Omnes',
                            fontSize: 12,
                            color: valColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )
              .toList(),
    );
  }
}
