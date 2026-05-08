import 'package:finance_demo/services/fcm_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';
import '../../../data/datasources/firestore_datasource.dart';
import '../../../domain/models/transaction_model.dart';
import '../../../core/constants/app_constants.dart';
import '../../home/providers/home_provider.dart';

// Tracks add/edit/delete operation state
enum TransactionStatus { initial, loading, success, error }

class TransactionState {
  final TransactionStatus status;
  final String? errorMessage;

  const TransactionState({
    this.status = TransactionStatus.initial,
    this.errorMessage,
  });

  TransactionState copyWithLoading() =>
      const TransactionState(status: TransactionStatus.loading);

  TransactionState copyWithSuccess() =>
      const TransactionState(status: TransactionStatus.success);

  TransactionState copyWithError(String msg) =>
      TransactionState(status: TransactionStatus.error, errorMessage: msg);
}

class TransactionNotifier extends StateNotifier<TransactionState> {
  final FirestoreDatasource _firestore;
  final String uid;

  TransactionNotifier(this._firestore, this.uid)
    : super(const TransactionState());

  // ADD new transaction
  Future<void> addTransaction({
    required double amount,
    required String type,
    required String category,
    required DateTime date,
    required String note,
  }) async {
    state = state.copyWithLoading();
    try {
      // Generate unique ID for this transaction
      final id = const Uuid().v4();

      final txn = TransactionModel(
        id: id,
        amount: amount,
        type: type,
        category: category,
        date: date,
        note: note,
        createdAt: DateTime.now(),
      );

      await _firestore.addTransaction(uid, txn);
      // After await _firestore.addTransaction(uid, txn);
      // Check if expense is large — show alert
      if (txn.isExpense && txn.amount > 5000) {
        await fcmService.showLocalNotification(
          title: 'Large expense recorded',
          body: '₹${txn.amount} spent on ${txn.category}',
        );
      }
      state = state.copyWithSuccess();
    } catch (e) {
      state = state.copyWithError('Failed to add transaction. Try again.');
    }
  }

  // UPDATE existing transaction
  Future<void> updateTransaction(TransactionModel txn) async {
    state = state.copyWithLoading();
    try {
      await _firestore.updateTransaction(uid, txn);
      state = state.copyWithSuccess();
    } catch (e) {
      state = state.copyWithError('Failed to update transaction.');
    }
  }

  // DELETE transaction
  Future<void> deleteTransaction(String txnId) async {
    state = state.copyWithLoading();
    try {
      await _firestore.deleteTransaction(uid, txnId);
      state = state.copyWithSuccess();
    } catch (e) {
      state = state.copyWithError('Failed to delete transaction.');
    }
  }

  // Reset state back to initial
  void reset() => state = const TransactionState();
}

// Provider
final transactionNotifierProvider =
    StateNotifierProvider<TransactionNotifier, TransactionState>((ref) {
      final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
      return TransactionNotifier(ref.read(firestoreProvider), uid);
    });

// Filter provider — tracks selected category and date filters
final selectedCategoryFilterProvider = StateProvider<String?>((ref) => null);
final selectedTypeFilterProvider = StateProvider<String?>((ref) => null);

// Filtered transactions list
final filteredTransactionsProvider = Provider<List<TransactionModel>>((ref) {
  final all = ref.watch(transactionsStreamProvider).value ?? [];
  final category = ref.watch(selectedCategoryFilterProvider);
  final type = ref.watch(selectedTypeFilterProvider);

  return all.where((txn) {
    final matchCategory = category == null || txn.category == category;
    final matchType = type == null || txn.type == type;
    return matchCategory && matchType;
  }).toList();
});
