final _wonGroupingPattern = RegExp(r'\B(?=(\d{3})+(?!\d))');

class ScheduledExpense {
  const ScheduledExpense({
    required this.id,
    required this.title,
    required this.amount,
    required this.scheduledDate,
  });

  final String id;
  final String title;
  final int amount;
  final DateTime scheduledDate;

  factory ScheduledExpense.fromJson(Map<String, dynamic> json) {
    return ScheduledExpense(
      id: json['id'] as String,
      title: json['title'] as String,
      amount: json['amount'] as int,
      scheduledDate: DateTime.parse(json['scheduledDate'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'amount': amount,
    'scheduledDate': scheduledDate.toIso8601String(),
  };
}

String formatWon(int amount) {
  final digits = amount.abs().toString();
  final grouped = digits.replaceAllMapped(_wonGroupingPattern, (_) => ',');
  return '${amount < 0 ? '-' : ''}₩$grouped';
}

String formatDate(DateTime date) =>
    '${date.year}.${date.month.toString().padLeft(2, '0')}.${date.day.toString().padLeft(2, '0')}';
