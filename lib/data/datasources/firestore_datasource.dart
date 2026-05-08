import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:finance_demo/core/constants/app_constants.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../domain/models/transaction_model.dart';
import '../../domain/models/goal_model.dart';
import '../../domain/models/user_model.dart';

class FirestoreDatasource {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Reference to a user's document
  DocumentReference _userDoc(String uid) =>
      _db.collection(AppConstants.usersCollection).doc(uid);

  // ── USER ────────────────────────────────────────────

  // Create user document after registration
  Future<void> createUser(UserModel user) async {
    await _userDoc(user.uid).set(user.toMap());
  }

  // Get user data once
  Future<UserModel?> getUser(String uid) async {
    final doc = await _userDoc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromMap(doc.data() as Map<String, dynamic>);
  }

  // ── TRANSACTIONS ────────────────────────────────────

  // Real-time stream of all transactions (newest first)
  Stream<List<TransactionModel>> transactionsStream(String uid) {
    return _userDoc(uid)
        .collection(AppConstants.transactionsCollection)
        .orderBy('date', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => TransactionModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  // Add a new transaction
  Future<void> addTransaction(String uid, TransactionModel txn) async {
    final ref = _userDoc(
      uid,
    ).collection(AppConstants.transactionsCollection).doc(txn.id);
    await ref.set(txn.toMap());
  }

  // Update existing transaction
  Future<void> updateTransaction(String uid, TransactionModel txn) async {
    await _userDoc(uid)
        .collection(AppConstants.transactionsCollection)
        .doc(txn.id)
        .update(txn.toMap());
  }

  // Delete a transaction
  Future<void> deleteTransaction(String uid, String txnId) async {
    await _userDoc(
      uid,
    ).collection(AppConstants.transactionsCollection).doc(txnId).delete();
  }

  // ── GOALS ───────────────────────────────────────────

  // Real-time stream of all goals
  Stream<List<GoalModel>> goalsStream(String uid) {
    return _userDoc(uid)
        .collection(AppConstants.goalsCollection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => GoalModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  // Add a goal
  Future<void> addGoal(String uid, GoalModel goal) async {
    await _userDoc(
      uid,
    ).collection(AppConstants.goalsCollection).doc(goal.id).set(goal.toMap());
  }

  // Update a goal
  Future<void> updateGoal(String uid, GoalModel goal) async {
    await _userDoc(uid)
        .collection(AppConstants.goalsCollection)
        .doc(goal.id)
        .update(goal.toMap());
  }

  // Delete a goal
  Future<void> deleteGoal(String uid, String goalId) async {
    await _userDoc(
      uid,
    ).collection(AppConstants.goalsCollection).doc(goalId).delete();
  }
}

// Provider
final firestoreProvider = Provider<FirestoreDatasource>((ref) {
  return FirestoreDatasource();
});
