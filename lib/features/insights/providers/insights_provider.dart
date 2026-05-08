import 'package:finance_demo/core/extensions/date_extensions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../domain/models/transaction_model.dart';
import '../../home/providers/home_provider.dart';

// Monthly spending data for line chart
// Returns list of daily totals for current month
final monthlyTrendProvider = Provider<List<double>>((ref) {
  final transactions = ref.watch(transactionsStreamProvider).value ?? [];
  final now = DateTime.now();

  // Create a list with one entry per day of current month
  final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
  final daily = List<double>.filled(daysInMonth, 0);

  for (final txn in transactions) {
    if (!txn.isExpense) continue;
    if (!txn.date.isThisMonth()) continue;
    // day is 1-indexed so subtract 1 for list index
    final dayIndex = txn.date.day - 1;
    daily[dayIndex] += txn.amount;
  }

  return daily;
});

// This week vs last week comparison
final weekComparisonProvider = Provider<Map<String, double>>((ref) {
  final transactions = ref.watch(transactionsStreamProvider).value ?? [];
  final now = DateTime.now();

  double thisWeek = 0;
  double lastWeek = 0;

  for (final txn in transactions) {
    if (!txn.isExpense) continue;
    final daysAgo = now.difference(txn.date).inDays;

    if (daysAgo >= 0 && daysAgo <= 6) {
      thisWeek += txn.amount;
    } else if (daysAgo >= 7 && daysAgo <= 13) {
      lastWeek += txn.amount;
    }
  }

  return {'thisWeek': thisWeek, 'lastWeek': lastWeek};
});

// Category breakdown with percentages
final categoryInsightsProvider = Provider<List<CategoryInsight>>((ref) {
  final transactions = ref.watch(transactionsStreamProvider).value ?? [];

  final Map<String, double> breakdown = {};
  double total = 0;

  for (final txn in transactions) {
    if (!txn.isExpense) continue;
    if (!txn.date.isThisMonth()) continue;
    breakdown[txn.category] = (breakdown[txn.category] ?? 0) + txn.amount;
    total += txn.amount;
  }

  if (total == 0) return [];

  // Convert to list and sort by amount descending
  final list = breakdown.entries.map((e) {
    return CategoryInsight(
      category: e.key,
      amount: e.value,
      percentage: (e.value / total * 100),
    );
  }).toList();

  list.sort((a, b) => b.amount.compareTo(a.amount));
  return list;
});

// Highest spending category this month
final topCategoryProvider = Provider<CategoryInsight?>((ref) {
  final insights = ref.watch(categoryInsightsProvider);
  return insights.isEmpty ? null : insights.first;
});

// Simple data class for category insight
class CategoryInsight {
  final String category;
  final double amount;
  final double percentage;

  const CategoryInsight({
    required this.category,
    required this.amount,
    required this.percentage,
  });
}
