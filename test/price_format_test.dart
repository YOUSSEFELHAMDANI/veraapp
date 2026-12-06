import 'package:flutter_test/flutter_test.dart';
import 'package:veraapp/core/price_format.dart';

void main() {
  group('PriceFormat.parse', () {
    test('reads numbers and numeric strings', () {
      expect(PriceFormat.parse(299), 299);
      expect(PriceFormat.parse(299.5), 299.5);
      expect(PriceFormat.parse('299'), 299);
      expect(PriceFormat.parse('299.00'), 299);
    });

    test('strips currency text', () {
      expect(PriceFormat.parse('AED 299'), 299);
      expect(PriceFormat.parse('1,299.00 AED'), 1299);
      expect(PriceFormat.parse('٢٩٩'), 299);
    });

    test('returns null when there is no amount', () {
      expect(PriceFormat.parse(null), isNull);
      expect(PriceFormat.parse(''), isNull);
      expect(PriceFormat.parse('AED'), isNull);
    });
  });

  group('PriceFormat discounts', () {
    test('a real discount is detected', () {
      expect(PriceFormat.hasDiscount(299, 399), isTrue);
      expect(PriceFormat.discountPercent(299, 399), 25);
    });

    test('equal or missing reference prices are not discounts', () {
      expect(PriceFormat.hasDiscount(200, 200), isFalse);
      expect(PriceFormat.hasDiscount(200, null), isFalse);
      expect(PriceFormat.discountPercent(200, 200), isNull);
    });
  });

  test('amount groups thousands and keeps decimals', () {
    expect(PriceFormat.amount(1299), 'AED 1,299');
    expect(PriceFormat.amount(299.5), 'AED 299.50');
    expect(PriceFormat.amount(1299, withCode: false), '1,299');
  });
}
