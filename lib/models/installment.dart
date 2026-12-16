import 'package:uuid/uuid.dart';

/// The most rates a plan may have: more than a mortgage's worth, and a bound
/// before the calendar arithmetic and the tick strip are asked for the moon.
const maxRates = 999;

/// One rate of a plan: a local day and what is due on it.
class Rate {
  const Rate(this.date, this.amount);

  final DateTime date;
  final double amount;

  @override
  bool operator ==(Object other) =>
      other is Rate && other.date == date && other.amount == amount;

  @override
  int get hashCode => Object.hash(date, amount);

  /// The stored and synced shape: the day travels as `YYYY-MM-DD`, so it reads
  /// the same in every time zone.
  Map<String, dynamic> toJson() => {
        'date': '${date.year.toString().padLeft(4, '0')}-'
            '${date.month.toString().padLeft(2, '0')}-'
            '${date.day.toString().padLeft(2, '0')}',
        'amount': amount,
      };
}

/// A stored schedule, in date order. Never throws (a PocketBase `json` field
/// holds anything): an entry without a day and a number is dropped, and what is
/// not a list is null.
List<Rate>? rateScheduleFromJson(dynamic v) {
  if (v is! List) return null;
  final rates = <Rate>[];
  for (final e in v) {
    if (e is! Map) continue;
    final date = DateTime.tryParse('${e['date']}');
    final amount = e['amount'];
    if (date == null || amount is! num) continue;
    rates.add(Rate(
        DateTime(date.year, date.month, date.day), amount.toDouble()));
  }
  return rates..sort((a, b) => a.date.compareTo(b.date));
}

/// An installment plan and everything derived from it.
///
/// A plan is the total, an optional down payment and the rates the rest is paid
/// in: equal monthly ones from the first date, or a [schedule] typed by hand.
/// Nothing about progress is stored: "how many are paid" is a function of
/// today's date. No monthly bookkeeping job, no drift between devices, and the
/// same answer on the phone and the web (`web/src/finance.ts installmentStatus`
/// is the mirror of this file).
class Installment {
  final String id;
  final String userId;
  final String description;
  final double totalAmount;
  final int installmentCount;

  /// Date the first rate is charged; every later rate falls on the same
  /// day-of-month (clamped to short months).
  final DateTime startDate;
  final String? category;
  final String? accountId;

  /// Paid at the purchase: never a rate, always counted as paid. 0 = none.
  final double downPayment;

  /// The rates typed by hand, in date order; empty = equal monthly rates. When
  /// there is one it is what counts, and [installmentCount] / [startDate] read
  /// from it.
  final List<Rate> schedule;

  Installment({
    required this.id,
    required this.userId,
    required this.description,
    required this.totalAmount,
    required int installmentCount,
    required DateTime startDate,
    this.category,
    this.accountId,
    this.downPayment = 0,
    this.schedule = const [],
  })  : installmentCount =
            schedule.isEmpty ? installmentCount : schedule.length,
        startDate = schedule.isEmpty ? startDate : schedule.first.date;

  bool get isCustom => schedule.isNotEmpty;

  /// Every rate in date order, the one thing all the figures come from. A
  /// 0-count row (a corrupt/imported plan) has none, so nothing divides by zero.
  late final List<Rate> rates = isCustom
      ? schedule
      : [
          for (var i = 0; i < installmentCount && i < maxRates; i++)
            Rate(
              addMonths(startDate, i),
              (totalAmount - downPayment) / installmentCount,
            ),
        ];

  /// Rates already due as of [now]: a rate counts from its own day.
  int paidCount([DateTime? now]) {
    final today = _dateOnly(now ?? DateTime.now());
    return rates.where((r) => !r.date.isAfter(today)).length;
  }

  int remainingCount([DateTime? now]) => rates.length - paidCount(now);

  /// Down payment included.
  double paidAmount([DateTime? now]) =>
      downPayment + _sum(rates.take(paidCount(now)));

  double remainingAmount([DateTime? now]) => _sum(rates.skip(paidCount(now)));

  /// The rate that comes next; the last one once the plan is settled.
  double nextAmount([DateTime? now]) {
    if (rates.isEmpty) return 0;
    final paid = paidCount(now);
    return rates[paid < rates.length ? paid : rates.length - 1].amount;
  }

  /// What the ledger should hold, all of it ([paymentCount]) and by [now]: the
  /// down payment is a movement like a rate, so a linked one is not mistaken
  /// for a rate.
  int get paymentCount => rates.length + (downPayment > 0 ? 1 : 0);
  int duePayments([DateTime? now]) =>
      paidCount(now) + (downPayment > 0 ? 1 : 0);

  /// 0..1 — how far through the rates we are.
  double progress([DateTime? now]) =>
      rates.isEmpty ? 0 : paidCount(now) / rates.length;

  bool isActive([DateTime? now]) => remainingCount(now) > 0;

  /// Due date of the next unpaid rate, or null once the plan is settled.
  DateTime? nextDueDate([DateTime? now]) {
    final paid = paidCount(now);
    return paid < rates.length ? rates[paid].date : null;
  }

  /// Due date of the last rate — when the plan is done.
  DateTime get endDate => rates.isEmpty ? startDate : rates.last.date;

  static double _sum(Iterable<Rate> rates) =>
      rates.fold(0, (s, r) => s + r.amount);

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  static int _daysInMonth(int year, int month) =>
      DateTime(year, month + 1, 0).day;

  static int _clampDay(int year, int month, int day) {
    final max = _daysInMonth(year, month);
    return day > max ? max : day;
  }

  /// [start] shifted by [months], keeping the day-of-month where the target
  /// month is long enough (31 Jan + 1 month = 28/29 Feb, not 3 Mar).
  static DateTime addMonths(DateTime start, int months) {
    final total = start.month - 1 + months;
    final year = start.year + (total ~/ 12);
    final month = total % 12 + 1;
    return DateTime(year, month, _clampDay(year, month, start.day));
  }

  Installment copyWith({
    String? id,
    String? userId,
    String? description,
    double? totalAmount,
    int? installmentCount,
    DateTime? startDate,
    String? category,
    String? accountId,
    double? downPayment,
    List<Rate>? schedule,
  }) {
    return Installment(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      description: description ?? this.description,
      totalAmount: totalAmount ?? this.totalAmount,
      installmentCount: installmentCount ?? this.installmentCount,
      startDate: startDate ?? this.startDate,
      category: category ?? this.category,
      accountId: accountId ?? this.accountId,
      downPayment: downPayment ?? this.downPayment,
      schedule: schedule ?? this.schedule,
    );
  }

  factory Installment.fromJson(Map<String, dynamic> json) {
    return Installment(
      id: json['id']?.toString() ?? const Uuid().v4(),
      userId: json['user_id']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0.0,
      installmentCount: (json['installment_count'] as num?)?.toInt() ?? 1,
      startDate: json['start_date'] != null
          ? DateTime.parse(json['start_date'].toString())
          : DateTime.now(),
      category: json['category']?.toString(),
      accountId: json['account_id']?.toString(),
      downPayment: (json['down_payment'] as num?)?.toDouble() ?? 0.0,
      schedule: rateScheduleFromJson(json['schedule']) ?? const [],
    );
  }

  Map<String, dynamic> toJson() => {
        'description': description,
        'total_amount': totalAmount,
        'installment_count': installmentCount,
        'start_date': startDate.toIso8601String(),
        'category': category,
        'account_id': accountId,
        'down_payment': downPayment,
        'schedule': [for (final r in schedule) r.toJson()],
      };
}
