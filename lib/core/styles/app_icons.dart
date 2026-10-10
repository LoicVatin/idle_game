import 'package:flutter/material.dart';

/// Icons stored in the database are referenced by name.
/// Every icon used by referential data must be registered here: building
/// an [IconData] from a raw code point would break icon tree shaking.
abstract final class AppIcons {
  static const IconData fallback = Icons.help_outline;

  static const Map<String, IconData> byName = {
    'fireplace_outlined': Icons.fireplace_outlined,
    'forest': Icons.forest,
    'forest_outlined': Icons.forest_outlined,
    'gavel_sharp': Icons.gavel_sharp,
    'grass_outlined': Icons.grass_outlined,
    'hiking_outlined': Icons.hiking_outlined,
    'inventory': Icons.inventory,
    'landscape_outlined': Icons.landscape_outlined,
    'landslide': Icons.landslide,
    'park': Icons.park,
    'pest_control_rodent': Icons.pest_control_rodent,
    'savings': Icons.savings,
    'scatter_plot': Icons.scatter_plot,
  };

  static IconData of(String name) => byName[name] ?? fallback;
}
