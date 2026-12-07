/// Dropdown choices for the plant form.

class PlantChoices {
  PlantChoices._();

  static const List<String> light = [
    'Bright, indirect',
    'Filtered light',
    'Low to medium',
    'Low to bright',
    'Full sun',
    'Part shade',
    'Full shade',
  ];

  static const List<String> watering = [
    'Moderate',
    'Keep lightly moist',
    'When topsoil dries',
    'Minimum',
    'Average',
    'Frequent',
  ];

  static const List<String> difficulty = ['Easy', 'Moderate', 'Hard'];

  /// Defaults first, then catalog values, then [current]; each shown once
  /// (ignoring case, like the server's filters).
  static List<String> merge(
    List<String> defaults,
    Iterable<String> fromCatalog, {
    String current = '',
  }) {
    final seen = <String>{};
    final result = <String>[];
    for (final value in [...defaults, ...fromCatalog, current]) {
      final trimmed = value.trim();
      if (trimmed.isEmpty) continue;
      if (seen.add(trimmed.toLowerCase())) result.add(trimmed);
    }
    return result;
  }
}
