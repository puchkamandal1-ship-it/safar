import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/trip.dart';

class Expense {
  final String id;
  final String label;
  final double amount;
  final DateTime at;

  const Expense({
    required this.id,
    required this.label,
    required this.amount,
    required this.at,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'label': label,
    'amount': amount,
    'at': at.toIso8601String(),
  };

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['id'] as String? ?? '',
      label: json['label'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      at: DateTime.tryParse('${json['at']}') ?? DateTime.now(),
    );
  }
}

class ExpenseStore {
  static String keyFor(TripPlan plan) {
    final slug = plan.routeLabel
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');
    return 'expenses_${slug}_${plan.request.days}d';
  }

  static Future<List<Expense>> load(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(key);
      if (raw == null || raw.isEmpty) return [];
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => Expense.fromJson((e as Map).cast<String, dynamic>()))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> save(String key, List<Expense> expenses) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      key,
      jsonEncode(expenses.map((e) => e.toJson()).toList()),
    );
  }
}
