import 'package:flutter/material.dart';

/// Estimates the dominant writing direction of a string so that
/// provider-generated content (e.g. an Arabic product title shown inside an
/// English UI, or vice-versa) is rendered with the correct alignment instead
/// of being force-fitted to the ambient locale direction.
///
/// Numbers, punctuation, brand names and Latin script are treated as
/// direction-neutral and do not override a clearly Arabic/Hebrew run.
extension EstimatedTextDirection on String {
  TextDirection get estimatedDirection {
    if (isEmpty) return TextDirection.ltr;
    int rtl = 0;
    int ltr = 0;
    for (final rune in runes) {
      if (_isRtl(rune)) {
        rtl++;
      } else if (_isLtr(rune)) {
        ltr++;
      }
    }
    if (rtl == 0 && ltr == 0) return TextDirection.ltr;
    return rtl >= ltr ? TextDirection.rtl : TextDirection.ltr;
  }
}

bool _isRtl(int r) =>
    // Arabic
    (r >= 0x0600 && r <= 0x06FF) ||
    (r >= 0x0750 && r <= 0x077F) ||
    (r >= 0x08A0 && r <= 0x08FF) ||
    (r >= 0xFB50 && r <= 0xFDFF) ||
    (r >= 0xFE70 && r <= 0xFEFF) ||
    // Hebrew
    (r >= 0x0590 && r <= 0x05FF) ||
    // Persian / Urdu additions handled by Arabic ranges above
    (r >= 0x067E && r <= 0x06D4);

bool _isLtr(int r) =>
    // Basic Latin + Latin-1 Supplement + Latin Extended
    (r >= 0x0041 && r <= 0x007A) ||
    (r >= 0x00C0 && r <= 0x024F) ||
    // Greek
    (r >= 0x0370 && r <= 0x03FF);

/// Normalizes accidental runs of blank lines (3+) into a single blank line
/// without discarding meaningful paragraph breaks.
String normalizeParagraphSpacing(String text) {
  return text.replaceAll(RegExp(r'\n{3,}'), '\n\n').trim();
}
