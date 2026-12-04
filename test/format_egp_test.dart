import 'package:dsc26_flt_w07/cod/cod_reconciler.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('formatEgp', () {
    test('formats pounds and piasters with a thousands separator', () {
      expect(formatEgp(123450), 'EGP 1,234.50');
    });

    test('pads piasters to two digits (smallest two-digit case)', () {
      expect(formatEgp(5), 'EGP 0.05');
      expect(formatEgp(10), 'EGP 0.10');
      expect(formatEgp(1), 'EGP 0.01');
    });

    test('zero and whole pounds', () {
      expect(formatEgp(0), 'EGP 0.00');
      expect(formatEgp(100), 'EGP 1.00');
    });

    test('no separator below 1,000 pounds', () {
      expect(formatEgp(99999), 'EGP 999.99');
    });

    test('separator appears exactly at 1,000 pounds', () {
      expect(formatEgp(100000), 'EGP 1,000.00');
    });

    test('multiple separators for millions', () {
      expect(formatEgp(123456789), 'EGP 1,234,567.89');
      expect(formatEgp(100000000), 'EGP 1,000,000.00');
    });

    test('negative amounts put the minus before EGP', () {
      expect(formatEgp(-1200), '-EGP 12.00');
      expect(formatEgp(-5), '-EGP 0.05');
      expect(formatEgp(-123450), '-EGP 1,234.50');
    });

    test('zero has no minus sign', () {
      expect(formatEgp(0).startsWith('-'), isFalse);
    });
  });
}
