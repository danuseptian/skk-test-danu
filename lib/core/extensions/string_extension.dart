/// Extension methods for String
extension StringExtension on String {
  /// Capitalizes the first letter of the string
  String get capitalize {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }

  /// Capitalizes the first letter of each word
  String get titleCase {
    if (isEmpty) return this;
    return split(' ').map((word) => word.capitalize).join(' ');
  }

  /// Converts string to camelCase
  String get toCamelCase {
    if (isEmpty) return this;
    final words = split(RegExp(r'[\s_-]+'));
    if (words.isEmpty) return this;
    return words.first.toLowerCase() +
        words.skip(1).map((w) => w.capitalize).join();
  }

  /// Converts string to snake_case
  String get toSnakeCase {
    if (isEmpty) return this;
    return replaceAllMapped(
      RegExp(r'[A-Z]'),
      (match) => '_${match.group(0)!.toLowerCase()}',
    ).replaceFirst(RegExp(r'^_'), '');
  }

  /// Checks if string is a valid email
  bool get isEmail {
    return RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    ).hasMatch(this);
  }

  /// Checks if string is a valid phone number
  bool get isPhoneNumber {
    return RegExp(r'^[+]?[(]?[0-9]{1,4}[)]?[-\s./0-9]*$').hasMatch(this);
  }

  /// Checks if string is a valid URL
  bool get isUrl {
    return RegExp(
      r'^(https?:\/\/)?([\da-z\.-]+)\.([a-z\.]{2,6})([\/\w \.-]*)*\/?$',
    ).hasMatch(this);
  }

  /// Checks if string is numeric
  bool get isNumeric {
    return double.tryParse(this) != null;
  }

  /// Checks if string is alphanumeric
  bool get isAlphanumeric {
    return RegExp(r'^[a-zA-Z0-9]+$').hasMatch(this);
  }

  /// Truncates string to specified length with ellipsis
  String truncate(int maxLength, {String suffix = '...'}) {
    if (length <= maxLength) return this;
    return '${substring(0, maxLength - suffix.length)}$suffix';
  }

  /// Removes all whitespace from string
  String get removeWhitespace {
    return replaceAll(RegExp(r'\s+'), '');
  }

  /// Checks if string is null or empty
  bool get isNullOrEmpty => isEmpty;

  /// Checks if string is not null or empty
  bool get isNotNullOrEmpty => isNotEmpty;

  /// Converts string to int or returns null
  int? toIntOrNull() => int.tryParse(this);

  /// Converts string to double or returns null
  double? toDoubleOrNull() => double.tryParse(this);

  /// Converts string to DateTime or returns null
  DateTime? toDateTimeOrNull() => DateTime.tryParse(this);

  /// Returns null if string is empty
  String? get nullIfEmpty => isEmpty ? null : this;
}

/// Extension methods for nullable String
extension NullableStringExtension on String? {
  /// Returns true if string is null or empty
  bool get isNullOrEmpty => this == null || this!.isEmpty;

  /// Returns true if string is not null and not empty
  bool get isNotNullOrEmpty => this != null && this!.isNotEmpty;

  /// Returns the string or empty string if null
  String get orEmpty => this ?? '';

  /// Returns the string or default value if null or empty
  String orDefault(String defaultValue) => isNullOrEmpty ? defaultValue : this!;
}
