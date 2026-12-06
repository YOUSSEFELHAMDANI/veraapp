/// Shared price parsing / formatting helpers.
///
/// The API layer is inconsistent: some endpoints return numbers (299.0),
/// others return display strings ("AED 299", "AED 1,299.00" or, in broken
/// payloads, a bare currency code such as "AED"). Rendering those values
/// directly is what produced the "price shows only AED" bug, so every product
/// surface should go through this class instead.
class PriceFormat {
  PriceFormat._();

  static const String currencyCode = 'AED';

  /// Extracts a numeric value from any price-ish payload.
  ///
  /// Supports:
  ///  * num (int / double)
  ///  * "299", "299.00", "1,299", "AED 299.00", "299 درهم"
  ///  * Arabic-Indic digits (٢٩٩)
  ///
  /// Returns `null` when no usable number exists (empty text, just "AED", ...).
  static double? parse(dynamic raw) {
    if (raw == null) return null;
    if (raw is num) {
      final value = raw.toDouble();
      return value.isFinite ? value : null;
    }

    var text = raw.toString().trim();
    if (text.isEmpty) return null;

    // Normalise Arabic-Indic digits (٠١٢٣٤٥٦٧٨٩) to ASCII.
    text = text.replaceAllMapped(
      RegExp('[\u0660-\u0669]'),
      (m) => '${m[0]!.codeUnitAt(0) - 0x0660}',
    );

    // Keep only number-friendly characters.
    text = text.replaceAll(RegExp(r'[^0-9.,\-]'), '');
    if (text.isEmpty) return null;

    // Resolve decimal vs. thousands separators.
    if (text.contains(',') && text.contains('.')) {
      if (text.lastIndexOf(',') > text.lastIndexOf('.')) {
        // 1.299,00 -> 1299.00
        text = text.replaceAll('.', '').replaceAll(',', '.');
      } else {
        // 1,299.00 -> 1299.00
        text = text.replaceAll(',', '');
      }
    } else if (text.contains(',')) {
      final parts = text.split(',');
      final looksDecimal = parts.length == 2 && parts[1].length <= 2;
      text = looksDecimal
          ? '${parts[0]}.${parts[1]}'
          : text.replaceAll(',', '');
    }

    final value = double.tryParse(text);
    if (value == null || !value.isFinite) return null;
    return value;
  }

  /// Returns true when the value contains a usable positive amount.
  static bool hasValue(dynamic raw) {
    final value = parse(raw);
    return value != null && value > 0;
  }

  /// Formats an amount as "AED 1,299" / "AED 299.50".
  static String amount(double value, {bool withCode = true}) {
    final isWhole = value == value.roundToDouble();
    final plain = isWhole ? value.toStringAsFixed(0) : value.toStringAsFixed(2);
    final grouped = _groupThousands(plain);
    return withCode ? '$currencyCode $grouped' : grouped;
  }

  /// Formats a raw price payload as "AED 299".
  ///
  /// When the payload has no usable amount the caller-provided [fallback]
  /// (normally the localised "Price on request" label) is returned. A bare
  /// currency code is never returned.
  static String aed(dynamic raw, {String fallback = ''}) {
    final value = parse(raw);
    if (value == null || value <= 0) return fallback;
    return amount(value);
  }

  /// Whole-number percentage off, e.g. 24 for 299 from 399.
  static int? discountPercent(dynamic price, dynamic originalPrice) {
    final current = parse(price);
    final original = parse(originalPrice);
    if (current == null || original == null) return null;
    if (current <= 0 || original <= current) return null;
    return ((original - current) / original * 100).round();
  }

  /// True when [originalPrice] is a genuine higher reference price.
  static bool hasDiscount(dynamic price, dynamic originalPrice) {
    final current = parse(price);
    final original = parse(originalPrice);
    return current != null &&
        original != null &&
        current > 0 &&
        original > current;
  }

  static String _groupThousands(String plain) {
    final parts = plain.split('.');
    final integer = parts[0];
    final negative = integer.startsWith('-');
    final digits = negative ? integer.substring(1) : integer;
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final remaining = digits.length - i;
      buffer.write(digits[i]);
      if (remaining > 1 && remaining % 3 == 1) buffer.write(',');
    }
    final grouped = '${negative ? '-' : ''}$buffer';
    return parts.length > 1 ? '$grouped.${parts[1]}' : grouped;
  }
}
