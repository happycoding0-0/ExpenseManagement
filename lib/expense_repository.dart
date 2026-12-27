import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'scheduled_expense.dart';

abstract class ExpenseStore {
  Future<List<ScheduledExpense>> load();
  Future<void> save(List<ScheduledExpense> expenses);
}

class ExpenseRepository implements ExpenseStore {
  ExpenseRepository({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  static const _key = 'scheduled_expenses_v1';
  final SharedPreferencesAsync _preferences;

  @override
  Future<List<ScheduledExpense>> load() async {
    final raw = await _preferences.getString(_key);
    if (raw == null) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => ScheduledExpense.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> save(List<ScheduledExpense> expenses) async {
    final raw = jsonEncode(
      expenses.map((expense) => expense.toJson()).toList(),
    );
    await _preferences.setString(_key, raw);
  }
}
