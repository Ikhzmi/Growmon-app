class StringUtils {
  /// Converts a string to Title Case (first letter of each word capitalized)
  /// e.g. "bram pratama" -> "Bram Pratama"
  static String toTitleCase(String text) {
    if (text.isEmpty) return text;
    return text
        .trim()
        .split(' ')
        .where((word) => word.isNotEmpty)
        .map((word) {
          if (word.isEmpty) return word;
          return word[0].toUpperCase() + word.substring(1).toLowerCase();
        })
        .join(' ');
  }
}
