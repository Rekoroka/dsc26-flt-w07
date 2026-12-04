import 'package:dsc26_flt_w07/cod/cod_reconciler.dart';
import 'package:flutter_test/flutter_test.dart';

CodLine line(String id, DeliveryStatus status, int expected, int collected) {
  return CodLine(
    parcelId: id,
    status: status,
    expectedPiasters: expected,
    collectedPiasters: collected,
  );
}

const delivered = DeliveryStatus.delivered;
const failed = DeliveryStatus.failed;
const returned = DeliveryStatus.returned;

void main() {
  group('totals', () {
    test('only delivered lines count towards the totals', () {
      final report = reconcile([
        line('a', delivered, 1000, 1000),
        line('b', failed, 5000, 0),
        line('c', returned, 7000, 0),
      ]);
      expect(report.expectedTotal, 1000);
      expect(report.collectedTotal, 1000);
      expect(report.balanced, isTrue);
    });

    test('empty list is balanced with zero totals', () {
      final report = reconcile([]);
      expect(report.expectedTotal, 0);
      expect(report.collectedTotal, 0);
      expect(report.discrepancy, 0);
      expect(report.balanced, isTrue);
    });

    test('discrepancy is collected minus expected (sign matters)', () {
      final short = reconcile([line('a', delivered, 1000, 700)]);
      expect(short.discrepancy, -300);
      final over = reconcile([line('a', delivered, 1000, 1300)]);
      expect(over.discrepancy, 300);
    });
  });

  group('tolerance boundaries', () {
    test('collected == expected - tolerance is NOT short', () {
      final report = reconcile([
        line('a', delivered, 1000, 990),
      ], tolerancePiasters: 10);
      expect(report.shortParcels, isEmpty);
    });

    test('collected == expected - tolerance - 1 IS short', () {
      final report = reconcile([
        line('a', delivered, 1000, 989),
      ], tolerancePiasters: 10);
      expect(report.shortParcels, ['a']);
    });

    test('collected == expected + tolerance is NOT over', () {
      final report = reconcile([
        line('a', delivered, 1000, 1010),
      ], tolerancePiasters: 10);
      expect(report.overParcels, isEmpty);
    });

    test('collected == expected + tolerance + 1 IS over', () {
      final report = reconcile([
        line('a', delivered, 1000, 1011),
      ], tolerancePiasters: 10);
      expect(report.overParcels, ['a']);
    });

    test('zero tolerance by default: off by one piaster is flagged', () {
      final report = reconcile([
        line('a', delivered, 1000, 999),
        line('b', delivered, 1000, 1001),
        line('c', delivered, 1000, 1000),
      ]);
      expect(report.shortParcels, ['a']);
      expect(report.overParcels, ['b']);
    });

    test('short and over lists are sorted by parcelId', () {
      final report = reconcile([
        line('c', delivered, 1000, 500),
        line('a', delivered, 1000, 500),
        line('b', delivered, 1000, 500),
        line('z', delivered, 1000, 2000),
        line('x', delivered, 1000, 2000),
      ]);
      expect(report.shortParcels, ['a', 'b', 'c']);
      expect(report.overParcels, ['x', 'z']);
    });

    test('a failed line is never short or over', () {
      final report = reconcile([line('a', failed, 1000, 0)]);
      expect(report.shortParcels, isEmpty);
      expect(report.overParcels, isEmpty);
    });
  });

  group('invalid lines', () {
    test('negative collected amount is invalid and excluded', () {
      final report = reconcile([
        line('a', delivered, 1000, -1),
        line('b', delivered, 500, 500),
      ]);
      expect(report.invalidLines, ['a']);
      expect(report.expectedTotal, 500);
      expect(report.collectedTotal, 500);
    });

    test(
      'zero collected on a delivered line is valid (short, not invalid)',
      () {
        final report = reconcile([line('a', delivered, 1000, 0)]);
        expect(report.invalidLines, isEmpty);
        expect(report.shortParcels, ['a']);
      },
    );

    test(
      'second line with the same parcelId is invalid, first stays valid',
      () {
        final report = reconcile([
          line('a', delivered, 1000, 1000),
          line('a', delivered, 2000, 2000),
        ]);
        expect(report.invalidLines, ['a']);
        expect(report.expectedTotal, 1000);
        expect(report.collectedTotal, 1000);
      },
    );

    test('third repeat is also invalid and listed each time', () {
      final report = reconcile([
        line('a', delivered, 100, 100),
        line('a', delivered, 100, 100),
        line('a', delivered, 100, 100),
      ]);
      expect(report.invalidLines, ['a', 'a']);
      expect(report.expectedTotal, 100);
    });

    test('a repeated id is invalid even if the first line was failed', () {
      final report = reconcile([
        line('a', failed, 1000, 0),
        line('a', delivered, 1000, 1000),
      ]);
      expect(report.invalidLines, ['a']);
      expect(report.expectedTotal, 0);
      expect(report.collectedTotal, 0);
    });

    test('failed with collected 0 is valid, with collected 1 is invalid', () {
      final ok = reconcile([line('a', failed, 1000, 0)]);
      expect(ok.invalidLines, isEmpty);
      expect(ok.balanced, isTrue);

      final bad = reconcile([line('a', failed, 1000, 1)]);
      expect(bad.invalidLines, ['a']);
    });

    test('returned with collected 0 is valid, with collected 1 is invalid', () {
      final ok = reconcile([line('a', returned, 1000, 0)]);
      expect(ok.invalidLines, isEmpty);

      final bad = reconcile([line('a', returned, 1000, 1)]);
      expect(bad.invalidLines, ['a']);
    });

    test('invalid lines never enter totals or short/over lists', () {
      final report = reconcile([
        line('a', failed, 9999, 5000),
        line('b', delivered, 1000, -500),
        line('c', delivered, 1000, 1000),
        line('c', delivered, 1000, 1),
      ]);
      expect(report.expectedTotal, 1000);
      expect(report.collectedTotal, 1000);
      expect(report.shortParcels, isEmpty);
      expect(report.overParcels, isEmpty);
    });

    test('invalidLines is sorted by parcelId', () {
      final report = reconcile([
        line('c', delivered, 100, -1),
        line('a', delivered, 100, -1),
        line('b', delivered, 100, -1),
      ]);
      expect(report.invalidLines, ['a', 'b', 'c']);
    });
  });

  group('balanced', () {
    test('balanced when discrepancy is 0 and no invalid lines', () {
      final report = reconcile([line('a', delivered, 1000, 1000)]);
      expect(report.balanced, isTrue);
    });

    test('not balanced when discrepancy is not 0', () {
      expect(reconcile([line('a', delivered, 1000, 999)]).balanced, isFalse);
      expect(reconcile([line('a', delivered, 1000, 1001)]).balanced, isFalse);
    });

    test('not balanced when discrepancy is 0 but an invalid line exists', () {
      final report = reconcile([
        line('a', delivered, 1000, 1000),
        line('b', failed, 500, 1),
      ]);
      expect(report.discrepancy, 0);
      expect(report.invalidLines, ['b']);
      expect(report.balanced, isFalse);
    });

    test(
      'not balanced when shorts and overs cancel out? no: totals differ',
      () {
        final report = reconcile([
          line('a', delivered, 1000, 900),
          line('b', delivered, 1000, 1100),
        ]);
        expect(report.discrepancy, 0);
        expect(report.shortParcels, ['a']);
        expect(report.overParcels, ['b']);
        expect(report.balanced, isTrue);
      },
    );
  });
}
