import 'package:budgetti/core/providers/providers.dart';
import 'package:flutter/material.dart' show DateTimeRange;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// The filter's default period (the current month) ends today, and the app process outlives
/// midnight: a default frozen at start-up would hide everything booked on the
/// next day from the ledger until the app is killed.
void main() {
  late ProviderContainer container;
  late TransactionFiltersNotifier filters;

  setUp(() {
    container = ProviderContainer();
    addTearDown(container.dispose);
    filters = container.read(transactionFiltersProvider.notifier);
  });

  DateTime day(DateTime d) => DateTime(d.year, d.month, d.day);
  final tomorrow = DateTime.now().add(const Duration(days: 1));

  test('an untouched default moves on with the day', () {
    filters.rollDefaultRange(tomorrow);

    final r = container.read(transactionFiltersProvider).dateRange!;
    expect(day(r.end), day(tomorrow));
    expect(r.start, DateTime(tomorrow.year, tomorrow.month, 1));
  });

  test('a range the owner picked is left alone', () {
    final picked = DateTimeRange(start: DateTime(2026, 3, 1), end: DateTime(2026, 3, 31));
    filters.setDateRange(picked);

    filters.rollDefaultRange(tomorrow);

    final r = container.read(transactionFiltersProvider).dateRange!;
    expect(r.start, DateTime(2026, 3, 1));
    expect(day(r.end), DateTime(2026, 3, 31));
  });

  test('all time stays all time', () {
    filters.setDateRange(null);

    filters.rollDefaultRange(tomorrow);

    expect(container.read(transactionFiltersProvider).dateRange, isNull);
  });

  test('rolling twice on the same day changes nothing the second time', () {
    filters.rollDefaultRange(tomorrow);
    final first = container.read(transactionFiltersProvider).dateRange;

    filters.rollDefaultRange(tomorrow);

    expect(container.read(transactionFiltersProvider).dateRange, first);
  });
}
