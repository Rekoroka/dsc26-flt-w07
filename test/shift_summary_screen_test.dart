import 'package:dsc26_flt_w07/cod/cod_reconciler.dart';
import 'package:dsc26_flt_w07/cod/shift_summary_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> pumpScreen(WidgetTester tester, ReconciliationReport report) {
  return tester.pumpWidget(
    MaterialApp(home: ShiftSummaryScreen(report: report)),
  );
}

String textOf(WidgetTester tester, String key) {
  return tester.widget<Text>(find.byKey(Key(key))).data!;
}

void main() {
  testWidgets('shows expected, collected and discrepancy with formatEgp', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const ReconciliationReport(
        expectedTotal: 123450,
        collectedTotal: 100005,
        shortParcels: [],
        overParcels: [],
        invalidLines: [],
      ),
    );

    expect(textOf(tester, 'summary-expected'), 'EGP 1,234.50');
    expect(textOf(tester, 'summary-collected'), 'EGP 1,000.05');
    expect(textOf(tester, 'summary-discrepancy'), '-EGP 234.45');
  });

  testWidgets('positive discrepancy has no minus sign', (tester) async {
    await pumpScreen(
      tester,
      const ReconciliationReport(
        expectedTotal: 1000,
        collectedTotal: 1500,
        shortParcels: [],
        overParcels: [],
        invalidLines: [],
      ),
    );

    expect(textOf(tester, 'summary-discrepancy'), 'EGP 5.00');
  });

  testWidgets('balanced banner is shown when balanced', (tester) async {
    await pumpScreen(
      tester,
      const ReconciliationReport(
        expectedTotal: 1000,
        collectedTotal: 1000,
        shortParcels: [],
        overParcels: [],
        invalidLines: [],
      ),
    );

    expect(find.byKey(const Key('summary-balanced')), findsOneWidget);
    expect(textOf(tester, 'summary-discrepancy'), 'EGP 0.00');
  });

  testWidgets('balanced banner is hidden when discrepancy is not zero', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const ReconciliationReport(
        expectedTotal: 1000,
        collectedTotal: 999,
        shortParcels: ['a'],
        overParcels: [],
        invalidLines: [],
      ),
    );

    expect(find.byKey(const Key('summary-balanced')), findsNothing);
  });

  testWidgets('balanced banner is hidden when an invalid line exists', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const ReconciliationReport(
        expectedTotal: 1000,
        collectedTotal: 1000,
        shortParcels: [],
        overParcels: [],
        invalidLines: ['b'],
      ),
    );

    expect(find.byKey(const Key('summary-balanced')), findsNothing);
    expect(find.byKey(const Key('summary-issue-b')), findsOneWidget);
  });

  testWidgets('shows an issue row for short, over and invalid parcels', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const ReconciliationReport(
        expectedTotal: 3000,
        collectedTotal: 3000,
        shortParcels: ['s1'],
        overParcels: ['o1'],
        invalidLines: ['i1'],
      ),
    );

    expect(find.byKey(const Key('summary-issue-s1')), findsOneWidget);
    expect(find.byKey(const Key('summary-issue-o1')), findsOneWidget);
    expect(find.byKey(const Key('summary-issue-i1')), findsOneWidget);
    expect(find.byKey(const Key('summary-issue-other')), findsNothing);
  });

  testWidgets('no issue rows when everything is clean', (tester) async {
    await pumpScreen(
      tester,
      const ReconciliationReport(
        expectedTotal: 0,
        collectedTotal: 0,
        shortParcels: [],
        overParcels: [],
        invalidLines: [],
      ),
    );

    expect(find.textContaining('summary-issue'), findsNothing);
    expect(find.byKey(const Key('summary-balanced')), findsOneWidget);
  });

  testWidgets('works end to end with reconcile()', (tester) async {
    final report = reconcile(const [
      CodLine(
        parcelId: 'p1',
        status: DeliveryStatus.delivered,
        expectedPiasters: 5000,
        collectedPiasters: 4000,
      ),
      CodLine(
        parcelId: 'p2',
        status: DeliveryStatus.delivered,
        expectedPiasters: 2000,
        collectedPiasters: 2500,
      ),
      CodLine(
        parcelId: 'p3',
        status: DeliveryStatus.failed,
        expectedPiasters: 1000,
        collectedPiasters: 100,
      ),
    ]);
    await pumpScreen(tester, report);

    expect(textOf(tester, 'summary-expected'), 'EGP 70.00');
    expect(textOf(tester, 'summary-collected'), 'EGP 65.00');
    expect(textOf(tester, 'summary-discrepancy'), '-EGP 5.00');
    expect(find.byKey(const Key('summary-balanced')), findsNothing);
    expect(find.byKey(const Key('summary-issue-p1')), findsOneWidget);
    expect(find.byKey(const Key('summary-issue-p2')), findsOneWidget);
    expect(find.byKey(const Key('summary-issue-p3')), findsOneWidget);
  });
}
