import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';
import '../../../data/datasources/firestore_datasource.dart';
import '../../../domain/models/goal_model.dart';

// Operation state
enum GoalStatus { initial, loading, success, error }

class GoalState {
  final GoalStatus status;
  final String? errorMessage;

  const GoalState({this.status = GoalStatus.initial, this.errorMessage});

  GoalState copyWithLoading() => const GoalState(status: GoalStatus.loading);

  GoalState copyWithSuccess() => const GoalState(status: GoalStatus.success);

  GoalState copyWithError(String msg) =>
      GoalState(status: GoalStatus.error, errorMessage: msg);
}

class GoalNotifier extends StateNotifier<GoalState> {
  final FirestoreDatasource _firestore;
  final String uid;

  GoalNotifier(this._firestore, this.uid) : super(const GoalState());

  // ADD new goal
  Future<void> addGoal({
    required String title,
    required String type,
    required double targetAmount,
    required DateTime deadline,
  }) async {
    state = state.copyWithLoading();
    try {
      final id = const Uuid().v4();
      final goal = GoalModel(
        id: id,
        title: title,
        type: type,
        targetAmount: targetAmount,
        currentAmount: 0,
        deadline: deadline,
        isCompleted: false,
        streakDays: 0,
        createdAt: DateTime.now(),
      );
      await _firestore.addGoal(uid, goal);
      state = state.copyWithSuccess();
    } catch (e) {
      state = state.copyWithError('Failed to add goal. Try again.');
    }
  }

  // ADD money to a goal (deposit)
  Future<void> depositToGoal({
    required GoalModel goal,
    required double amount,
  }) async {
    state = state.copyWithLoading();
    try {
      final newAmount = goal.currentAmount + amount;
      final isCompleted = newAmount >= goal.targetAmount;

      // Update streak — adds 1 day to streak
      final updated = goal.copyWith(
        currentAmount: newAmount,
        isCompleted: isCompleted,
        streakDays: goal.streakDays + 1,
      );
      await _firestore.updateGoal(uid, updated);
      state = state.copyWithSuccess();
    } catch (e) {
      state = state.copyWithError('Failed to update goal.');
    }
  }

  // DELETE goal
  Future<void> deleteGoal(String goalId) async {
    state = state.copyWithLoading();
    try {
      await _firestore.deleteGoal(uid, goalId);
      state = state.copyWithSuccess();
    } catch (e) {
      state = state.copyWithError('Failed to delete goal.');
    }
  }

  void reset() => state = const GoalState();
}

// Provider
final goalNotifierProvider = StateNotifierProvider<GoalNotifier, GoalState>((
  ref,
) {
  final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
  return GoalNotifier(ref.read(firestoreProvider), uid);
});

// Real-time goals stream
final goalsStreamProvider = StreamProvider<List<GoalModel>>((ref) {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) return const Stream.empty();
  return ref.read(firestoreProvider).goalsStream(uid);
});
