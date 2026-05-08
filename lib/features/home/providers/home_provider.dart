import 'package:finance_demo/core/extensions/date_extensions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../data/datasources/firestore_datasource.dart';
import '../../../domain/models/transaction_model.dart';

// Provides current logged in user's ID
// We use this everywhere to fetch correct user's data
final currentUserIdProvider = Provider<String?>((ref) {
  return FirebaseAuth.instance.currentUser?.uid;
});

// Real-time stream of all transactions from Firestore
// Automatically updates UI when data changes
final transactionsStreamProvider = StreamProvider<List<TransactionModel>>((
  ref,
) {
  final uid = ref.watch(currentUserIdProvider);
  if (uid == null) return const Stream.empty();
  return ref.read(firestoreProvider).transactionsStream(uid);
});

// Calculates total income from all transactions
final totalIncomeProvider = Provider<double>((ref) {
  final transactions = ref.watch(transactionsStreamProvider).value ?? [];
  return transactions
      .where((t) => t.isIncome && t.date.isThisMonth())
      .fold(0.0, (sum, t) => sum + t.amount);
});

// Calculates total expenses from all transactions
final totalExpenseProvider = Provider<double>((ref) {
  final transactions = ref.watch(transactionsStreamProvider).value ?? [];
  return transactions
      .where((t) => t.isExpense && t.date.isThisMonth())
      .fold(0.0, (sum, t) => sum + t.amount);
});

// Current balance = total income - total expenses
final balanceProvider = Provider<double>((ref) {
  final income = ref.watch(totalIncomeProvider);
  final expense = ref.watch(totalExpenseProvider);
  return income - expense;
});

// Only last 5 transactions for home screen
final recentTransactionsProvider = Provider<List<TransactionModel>>((ref) {
  final transactions = ref.watch(transactionsStreamProvider).value ?? [];
  return transactions.take(5).toList();
});

// Weekly spending data for bar chart
// Returns a map of weekday name → total spent
final weeklySpendingProvider = Provider<Map<String, double>>((ref) {
  final transactions = ref.watch(transactionsStreamProvider).value ?? [];
  final now = DateTime.now();

  // Initialize all 7 days with 0
  final Map<String, double> weekly = {
    'Mon': 0,
    'Tue': 0,
    'Wed': 0,
    'Thu': 0,
    'Fri': 0,
    'Sat': 0,
    'Sun': 0,
  };

  final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  // Go through all expense transactions this week
  for (final txn in transactions) {
    if (!txn.isExpense) continue;
    final diff = now.difference(txn.date).inDays;
    if (diff < 0 || diff > 6) continue;
    // weekday: 1=Mon, 7=Sun
    final dayName = days[txn.date.weekday - 1];
    weekly[dayName] = (weekly[dayName] ?? 0) + txn.amount;
  }

  return weekly;
});

// Category breakdown for pie chart on home
final categoryBreakdownProvider = Provider<Map<String, double>>((ref) {
  final transactions = ref.watch(transactionsStreamProvider).value ?? [];
  final Map<String, double> breakdown = {};

  for (final txn in transactions) {
    if (!txn.isExpense) continue;
    if (!txn.date.isThisMonth()) continue;
    breakdown[txn.category] = (breakdown[txn.category] ?? 0) + txn.amount;
  }

  return breakdown;
});
