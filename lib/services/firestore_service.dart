import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../models/expense_model.dart';
import '../models/debt_model.dart';
import '../models/goal_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // User
  Future<void> createUser(UserModel user) async {
    await _db.collection('users').doc(user.uid).set(user.toMap());
  }

  Future<UserModel?> getUser(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (doc.exists) return UserModel.fromMap(doc.data()!);
    return null;
  }

  Future<void> updateUser(UserModel user) async {
    await _db.collection('users').doc(user.uid).update(user.toMap());
  }

  Future<void> updateUserFields(
    String uid,
    Map<String, dynamic> fields,
  ) async {
    await _db.collection('users').doc(uid).set(fields, SetOptions(merge: true));
  }

  // Expenses
  Future<void> addExpense(ExpenseModel expense) async {
    await _db.collection('expenses').doc(expense.id).set(expense.toMap());
  }

  Stream<List<ExpenseModel>> getExpenses(String userId) {
    return _db
        .collection('expenses')
        .where('userId', isEqualTo: userId)
        .orderBy('date', descending: true)
        .snapshots()
        .map((s) => s.docs.map((d) => ExpenseModel.fromMap(d.data())).toList());
  }

  Future<void> deleteExpense(String expenseId) async {
    await _db.collection('expenses').doc(expenseId).delete();
  }

  // Debts
  Future<void> addDebt(DebtModel debt) async {
    await _db.collection('debts').doc(debt.id).set(debt.toMap());
  }

  Future<void> updateDebt(DebtModel debt) async {
    await _db.collection('debts').doc(debt.id).update(debt.toMap());
  }

  Stream<List<DebtModel>> getDebts(String userId) {
    return _db
        .collection('debts')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map((d) => DebtModel.fromMap(d.data())).toList());
  }

  Future<void> deleteDebt(String debtId) async {
    await _db.collection('debts').doc(debtId).delete();
  }

  // Goals
  Future<void> addGoal(GoalModel goal) async {
    await _db.collection('goals').doc(goal.id).set(goal.toMap());
  }

  Future<void> updateGoal(GoalModel goal) async {
    await _db.collection('goals').doc(goal.id).update(goal.toMap());
  }

  Stream<List<GoalModel>> getGoals(String userId) {
    return _db
        .collection('goals')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map((d) => GoalModel.fromMap(d.data())).toList());
  }

  Future<void> deleteGoal(String goalId) async {
    await _db.collection('goals').doc(goalId).delete();
  }

  // Achievements
  Future<void> unlockAchievement(String userId, String achievement) async {
    await _db.collection('users').doc(userId).update({
      'achievements': FieldValue.arrayUnion([achievement]),
    });

    try {
      await _db.collection('achievements').doc('${userId}_$achievement').set({
        'userId': userId,
        'achievement': achievement,
        'unlockedAt': FieldValue.serverTimestamp(),
      });
    } catch (error) {
      debugPrint('Could not mirror achievement unlock: $error');
    }
  }

  Future<void> recordSkinEvent({
    required String userId,
    required String skinId,
    required String action,
  }) async {
    try {
      await _db.collection('skins').doc('${userId}_$skinId').set({
        'userId': userId,
        'skinId': skinId,
        'action': action,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (error) {
      debugPrint('Could not mirror skin event: $error');
    }
  }

  Future<void> recordMissionClaim({
    required String userId,
    required String missionKey,
    required int xp,
    required int coins,
  }) async {
    try {
      await _db.collection('missions').doc('${userId}_$missionKey').set({
        'userId': userId,
        'missionKey': missionKey,
        'xp': xp,
        'coins': coins,
        'claimedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (error) {
      debugPrint('Could not mirror mission claim: $error');
    }
  }
}
