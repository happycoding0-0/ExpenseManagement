import 'package:flutter/material.dart';

import 'scheduled_expense.dart';

class ScheduledExpenseCard extends StatefulWidget {
  const ScheduledExpenseCard({super.key, required this.expenses});

  final List<ScheduledExpense> expenses;

  @override
  State<ScheduledExpenseCard> createState() => _ScheduledExpenseCardState();
}

class _ScheduledExpenseCardState extends State<ScheduledExpenseCard> {
  static const _visibleItemLimit = 5;
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final total = widget.expenses.fold<int>(
      0,
      (sum, item) => sum + item.amount,
    );
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => setState(() => _expanded = !_expanded),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('예정된 지출', style: TextStyle(fontSize: 16)),
              const SizedBox(height: 8),
              Text(
                formatWon(total),
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (_expanded) ...[
                const SizedBox(height: 16),
                const Divider(height: 1),
                const SizedBox(height: 12),
                if (widget.expenses.isEmpty)
                  const Text('등록된 예정 지출이 없습니다.')
                else
                  ...widget.expenses
                      .take(_visibleItemLimit)
                      .map(
                        (item) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              Expanded(child: Text(item.title)),
                              Text(formatWon(item.amount)),
                            ],
                          ),
                        ),
                      ),
                if (widget.expenses.length > _visibleItemLimit) ...[
                  const SizedBox(height: 8),
                  Text('외 ${widget.expenses.length - _visibleItemLimit}건'),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
