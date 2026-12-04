# AI usage: dsc26-flt-w07

## 1. Tools I used

- Claude (chat): to explain the task, fix the parcel list, and draft tests.
- VS Code and the terminal (`flutter test`, `flutter analyze`, `dart format`).
- GitHub Actions: to run my CI workflow.

## 2. My best prompts

1. I pasted the three files in lib/parcels/ (parcel_list_app.dart, parcel_sorter.dart, parcel_tile.dart) and asked for the performance fix. It worked because Claude saw my real code, so the fix matched my constructors.
2. I pasted cod_reconciler.dart and shift_summary_screen.dart and asked for tests. It worked because Claude saw the exact rules and the `tolerancePiasters` parameter, so the tests passed on the first run.

## 3. The edge cases I tested, and who thought of each

Claude suggested all of these. I read each one, ran it against the correct code, and checked that I understand which bug it catches.

| Edge case | Who |
|---|---|
| collected == expected - tolerance (not short), one piaster below (short) | AI |
| collected == expected + tolerance (not over), one piaster above (over) | AI |
| Zero tolerance by default | AI |
| Duplicate parcelId: first valid, second invalid | AI |
| Third repeat of the same id is also listed | AI |
| Failed/returned with collected 0 (valid) versus 1 (invalid) | AI |
| Negative collected amount | AI |
| Invalid lines never enter totals or short/over lists | AI |
| Lists sorted by parcelId | AI |
| balanced is false when discrepancy is 0 but an invalid line exists | AI |
| formatEgp(1), (5), (10): two-digit piasters | AI |
| formatEgp at 999.99, 1,000.00, and millions | AI |
| formatEgp negative amounts | AI |
| Screen: discrepancy uses formatEgp, with and without minus sign | AI |
| Screen: summary-balanced shown only when balanced | AI |
| Screen: issue row for each short, over and invalid parcel | AI |

## 4. One AI-suggested test I deleted or changed, and why

In shift_summary_screen_test.dart, Claude's test had a check with `find.textContaining('summary-issue')`. It searches for text, not for a Key, and no text on the screen contains that string, so it would pass even if the screen had a bug. I deleted it, because the Key-based checks in the other tests already cover the issue rows.

I also renamed the last test in the `balanced` group. Its old name had a question mark and said "not balanced", but its assertions check that balanced is true. Now the name matches what it checks.

## 5. Before and after my performance fix

Before (public test output): ParcelTile.buildCount was 2000 on first display, and ParcelSorter.calls was 6 after a few clock ticks, when it should be 1.

After: all public tests pass, so ParcelTile.buildCount is below 60 and ParcelSorter.calls stays at 1.

What I changed: ListView.builder instead of a Column inside a SingleChildScrollView, so only visible rows are built; the sort moved to initState (and didUpdateWidget when a different list is passed); and the one-second clock moved into its own small widget, ShiftClock, so its setState does not rebuild the list.