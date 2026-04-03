import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../game/game_content.dart';
import '../models/debt_model.dart';
import '../models/expense_model.dart';
import '../models/goal_model.dart';
import '../models/user_model.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';

class GameProvider extends ChangeNotifier {
  final FirestoreService _fs = FirestoreService();
  final StorageService _storage = StorageService();
  final ImagePicker _picker = ImagePicker();

  UserModel? _user;
  List<ExpenseModel> _expenses = [];
  List<DebtModel> _debts = [];
  List<GoalModel> _goals = [];
  bool _showLevelUp = false;
  RewardPacket? _activeReward;
  bool _isInitializing = false;
  bool _isUploadingPortrait = false;
  String? _initializationError;
  String? _activeUid;

  StreamSubscription<List<ExpenseModel>>? _expensesSubscription;
  StreamSubscription<List<DebtModel>>? _debtsSubscription;
  StreamSubscription<List<GoalModel>>? _goalsSubscription;

  UserModel? get user => _user;
  List<ExpenseModel> get expenses => _expenses;
  List<DebtModel> get debts => _debts;
  List<GoalModel> get goals => _goals;
  bool get showLevelUp => _showLevelUp;
  bool get showReward => _activeReward != null;
  RewardPacket? get activeReward => _activeReward;
  String get rewardMessage => _activeReward?.message ?? '';
  bool get isInitializing => _isInitializing;
  bool get isUploadingPortrait => _isUploadingPortrait;
  String? get initializationError => _initializationError;

  AvatarDefinition get currentAvatar {
    return avatarById(_user?.selectedAvatar ?? avatarCatalog.first.id);
  }

  SkinDefinition get currentSkin {
    return skinById(_user?.equippedSkin ?? skinCatalog.first.id);
  }

  List<ExpenseModel> get todayExpenses {
    return _expenses.where((expense) => _isSameDay(expense.date, DateTime.now())).toList();
  }

  List<DebtModel> get unpaidDebts => _debts.where((debt) => !debt.isPaid).toList();
  List<GoalModel> get activeGoals => _goals.where((goal) => !goal.isCompleted).toList();

  double get totalDebtOutstanding => unpaidDebts.fold<double>(
        0,
        (total, debt) =>
            total + (debt.amount - debt.paidAmount).clamp(0, debt.amount),
      );

  double get totalGoalTarget =>
      _goals.fold<double>(0, (total, goal) => total + goal.targetAmount);

  double get totalGoalSaved =>
      _goals.fold<double>(0, (total, goal) => total + goal.savedAmount);

  double get averageDailySpend {
    if (_expenses.isEmpty) return _user?.todaySpent ?? 0;
    final recent = _expenses.take(7).toList();
    final total =
        recent.fold<double>(0, (runningTotal, expense) => runningTotal + expense.amount);
    return total / recent.length;
  }

  List<MissionProgress> get missions => _buildMissionProgress();

  Future<void> initializeSession(String uid, String email) async {
    if (_activeUid == uid && _user != null && !_isInitializing) return;

    if (_activeUid != uid) {
      await clearSession(notify: false);
    }

    _activeUid = uid;
    _isInitializing = true;
    _initializationError = null;
    notifyListeners();

    try {
      _user = await _fs.getUser(uid);
      if (_user == null) {
        _user = UserModel(uid: uid, email: email);
        await _fs.createUser(_user!);
      }

      _repairPlayerLoadout();
      await _checkDailyReset();
      _listenExpenses(uid);
      _listenDebts(uid);
      _listenGoals(uid);
      await _syncDerivedUnlocks();
    } on FirebaseException catch (error, stackTrace) {
      _user = null;
      _initializationError = _friendlyFirebaseMessage(error);
      debugPrint(
        'GameProvider initialization failed: ${error.code} ${error.message}',
      );
      debugPrintStack(stackTrace: stackTrace);
    } catch (error, stackTrace) {
      _user = null;
      _initializationError =
          'Could not load your command deck. Please try again.';
      debugPrint('GameProvider initialization failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      _isInitializing = false;
      notifyListeners();
    }
  }

  Future<void> clearSession({bool notify = true}) async {
    await _expensesSubscription?.cancel();
    await _debtsSubscription?.cancel();
    await _goalsSubscription?.cancel();
    _expensesSubscription = null;
    _debtsSubscription = null;
    _goalsSubscription = null;

    _user = null;
    _expenses = [];
    _debts = [];
    _goals = [];
    _showLevelUp = false;
    _activeReward = null;
    _isInitializing = false;
    _initializationError = null;
    _activeUid = null;

    if (notify) {
      notifyListeners();
    }
  }

  void dismissLevelUp() {
    _showLevelUp = false;
    notifyListeners();
  }

  void dismissReward() {
    _activeReward = null;
    notifyListeners();
  }

  Future<void> addExpense(
    double amount,
    String category,
    String type, {
    String? note,
  }) async {
    if (_user == null) return;

    final expense = ExpenseModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: _user!.uid,
      amount: amount,
      category: category,
      type: type,
      date: DateTime.now(),
      note: note,
    );
    await _fs.addExpense(expense);

    _user!.todaySpent += amount;
    final overLimit = _user!.todaySpent > _user!.dailyLimit;
    final oldLevel = _user!.level;

    int xpDelta = 0;
    int coinDelta = 0;
    int healthDelta = 0;
    int energyDelta = 0;
    RewardPacket reward;

    if (type == 'necessary') {
      xpDelta = 8;
      coinDelta = 4;
      energyDelta = 3;
      reward = const RewardPacket(
        title: 'Honest Move',
        message: 'You logged a necessary expense and kept your run transparent.',
        icon: Icons.verified_rounded,
        xp: 8,
        coins: 4,
      );
    } else if (overLimit) {
      xpDelta = -5;
      healthDelta = -10;
      energyDelta = -12;
      reward = const RewardPacket(
        title: 'Overspend Hit',
        message: 'Impulse spending crossed the daily shield. Avatar vitals dropped.',
        icon: Icons.warning_amber_rounded,
        tone: RewardTone.danger,
      );
    } else {
      xpDelta = 4;
      coinDelta = 2;
      energyDelta = -4;
      reward = const RewardPacket(
        title: 'Temptation Logged',
        message: 'You spent on a want, but stayed inside the budget barrier.',
        icon: Icons.bolt_rounded,
        tone: RewardTone.warning,
        xp: 4,
        coins: 2,
      );
    }

    _applyStatChanges(
      xpDelta: xpDelta,
      coinDelta: coinDelta,
      healthDelta: healthDelta,
      energyDelta: energyDelta,
    );
    _queueReward(reward);

    if (!_user!.achievements.contains('first_log')) {
      _unlockAchievement('first_log');
      _user!.coins += 20;
    }

    _handleLevelUp(oldLevel);
    await _syncDerivedUnlocks();
    await _persistUser();
  }

  Future<void> addDebt(String title, double amount) async {
    if (_user == null) return;

    final debt = DebtModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: _user!.uid,
      title: title,
      amount: amount,
      createdAt: DateTime.now(),
    );
    await _fs.addDebt(debt);

    _queueReward(
      const RewardPacket(
        title: 'Debt Quest Added',
        message: 'New debt tracked. Paying it down will restore your avatar.',
        icon: Icons.gavel_rounded,
        tone: RewardTone.info,
      ),
    );
    notifyListeners();
  }

  Future<void> payDebt(DebtModel debt, double payment) async {
    if (_user == null || payment <= 0) return;

    final remaining = (debt.amount - debt.paidAmount).clamp(0, debt.amount);
    final applied = payment.clamp(0, remaining);
    final newPaid = debt.paidAmount + applied;
    final isPaid = newPaid >= debt.amount;

    final updated = DebtModel(
      id: debt.id,
      userId: debt.userId,
      title: debt.title,
      amount: debt.amount,
      paidAmount: newPaid.clamp(0, debt.amount),
      createdAt: debt.createdAt,
      isPaid: isPaid,
    );
    await _fs.updateDebt(updated);

    _user!.totalDebtPaid += applied;
    final oldLevel = _user!.level;
    _applyStatChanges(
      xpDelta: isPaid ? 25 : 10,
      coinDelta: isPaid ? 20 : 8,
      healthDelta: isPaid ? 8 : 4,
      energyDelta: isPaid ? 10 : 5,
    );

    if (isPaid) {
      _unlockAchievement('first_debt_paid');
      _unlockSkin('scholar_blazer');
    }

    _queueReward(
      RewardPacket(
        title: isPaid ? 'Debt Chain Broken' : 'Debt Damaged',
        message: isPaid
            ? 'One debt is gone. Your avatar recovered and got richer.'
            : 'You pushed the debt bar down and restored some morale.',
        icon: isPaid ? Icons.workspace_premium_rounded : Icons.gavel_rounded,
        tone: isPaid ? RewardTone.epic : RewardTone.success,
        xp: isPaid ? 25 : 10,
        coins: isPaid ? 20 : 8,
      ),
    );

    _handleLevelUp(oldLevel);
    await _syncDerivedUnlocks();
    await _persistUser();
  }

  Future<void> addGoal(String title, double target) async {
    if (_user == null) return;

    final goal = GoalModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: _user!.uid,
      title: title,
      targetAmount: target,
      createdAt: DateTime.now(),
    );
    await _fs.addGoal(goal);

    _queueReward(
      const RewardPacket(
        title: 'Dream Target Locked',
        message: 'A new savings quest is live. Feed it to gain momentum.',
        icon: Icons.flag_circle_rounded,
        tone: RewardTone.info,
      ),
    );
    notifyListeners();
  }

  Future<void> addToGoal(GoalModel goal, double amount) async {
    if (_user == null || amount <= 0) return;

    final remaining = (goal.targetAmount - goal.savedAmount).clamp(0, goal.targetAmount);
    final applied = amount.clamp(0, remaining);
    final newSaved = goal.savedAmount + applied;
    final completed = newSaved >= goal.targetAmount;

    final updated = GoalModel(
      id: goal.id,
      userId: goal.userId,
      title: goal.title,
      targetAmount: goal.targetAmount,
      savedAmount: newSaved.clamp(0, goal.targetAmount),
      createdAt: goal.createdAt,
      isCompleted: completed,
    );
    await _fs.updateGoal(updated);

    _user!.totalSaved += applied;
    final oldLevel = _user!.level;
    _applyStatChanges(
      xpDelta: completed ? 40 : 14,
      coinDelta: completed ? 25 : 8,
      healthDelta: completed ? 6 : 2,
      energyDelta: completed ? 8 : 4,
    );

    if (completed) {
      _unlockAchievement('first_goal');
      _unlockSkin('neon_royal');
    }

    _queueReward(
      RewardPacket(
        title: completed ? 'Goal Cleared' : 'Future Funded',
        message: completed
            ? 'Savings mission complete. Your progression jumped forward.'
            : 'You added real progress to a savings dream.',
        icon: completed ? Icons.emoji_events_rounded : Icons.savings_rounded,
        tone: completed ? RewardTone.epic : RewardTone.success,
        xp: completed ? 40 : 14,
        coins: completed ? 25 : 8,
      ),
    );

    _handleLevelUp(oldLevel);
    await _syncDerivedUnlocks();
    await _persistUser();
  }

  Future<void> claimMission(String key) async {
    if (_user == null) return;
    final mission = missions.firstWhere(
      (item) => item.definition.key == key,
      orElse: () => throw StateError('Mission $key not found'),
    );

    if (!mission.isCompleted || mission.isClaimed) return;

    _user!.claimedMissionKeys.add(key);
    final oldLevel = _user!.level;
    _applyStatChanges(
      xpDelta: mission.definition.xpReward,
      coinDelta: mission.definition.coinReward,
    );

    if (key == 'stay_budget') {
      _unlockAchievement('budget_guard');
    }

    _queueReward(
      RewardPacket(
        title: mission.definition.title,
        message: 'Mission reward claimed. Keep the combo alive.',
        icon: mission.definition.icon,
        tone: RewardTone.success,
        xp: mission.definition.xpReward,
        coins: mission.definition.coinReward,
      ),
    );

    _handleLevelUp(oldLevel);
    unawaited(
      _fs.recordMissionClaim(
        userId: _user!.uid,
        missionKey: key,
        xp: mission.definition.xpReward,
        coins: mission.definition.coinReward,
      ),
    );
    await _persistUser();
  }

  Future<void> purchaseAvatar(String avatarId) async {
    if (_user == null) return;
    final avatar = avatarById(avatarId);
    if (_user!.unlockedAvatars.contains(avatarId)) {
      await equipAvatar(avatarId);
      return;
    }
    if (_user!.coins < avatar.price) return;

    _user!.coins -= avatar.price;
    _user!.unlockedAvatars.add(avatarId);
    _user!.selectedAvatar = avatarId;
    _queueReward(
      RewardPacket(
        title: 'Avatar Unlocked',
        message: 'A new hero joined your roster.',
        icon: avatar.crest,
        tone: RewardTone.epic,
        unlockLabel: avatar.className,
      ),
    );
    await _persistUser();
  }

  Future<void> equipAvatar(String avatarId) async {
    if (_user == null || !_user!.unlockedAvatars.contains(avatarId)) return;
    _user!.selectedAvatar = avatarId;
    await _persistUser();
  }

  Future<void> purchaseSkin(String skinId) async {
    if (_user == null) return;
    final skin = skinById(skinId);
    if (_user!.unlockedSkins.contains(skinId)) {
      await equipSkin(skinId);
      return;
    }
    if (_user!.coins < skin.price) return;

    _user!.coins -= skin.price;
    _user!.unlockedSkins.add(skinId);
    _user!.equippedSkin = skinId;
    _unlockAchievement('wardrobe_upgrade');
    _queueReward(
      RewardPacket(
        title: 'Skin Forged',
        message: 'A new skin is now equipped on your avatar.',
        icon: skin.icon,
        tone: RewardTone.epic,
        unlockLabel: skin.subtitle,
      ),
    );
    unawaited(
      _fs.recordSkinEvent(
        userId: _user!.uid,
        skinId: skinId,
        action: 'purchased',
      ),
    );
    await _persistUser();
  }

  Future<void> equipSkin(String skinId) async {
    if (_user == null || !_user!.unlockedSkins.contains(skinId)) return;
    _user!.equippedSkin = skinId;
    unawaited(
      _fs.recordSkinEvent(
        userId: _user!.uid,
        skinId: skinId,
        action: 'equipped',
      ),
    );
    await _persistUser();
  }

  Future<void> updateDailyLimit(double limit) async {
    if (_user == null) return;
    _user!.dailyLimit = limit;
    await _persistUser();
  }

  Future<void> uploadHeroPortrait(ImageSource source) async {
    if (_user == null || _isUploadingPortrait) return;

    _isUploadingPortrait = true;
    notifyListeners();

    try {
      final file = await _picker.pickImage(
        source: source,
        imageQuality: 90,
        maxWidth: 1400,
      );
      if (file == null) return;

      final url = await _storage.uploadHeroPortrait(
        uid: _user!.uid,
        file: file,
      );
      _user!.profileImageUrl = url;
      _queueReward(
        const RewardPacket(
          title: 'Hero Portrait Linked',
          message: 'Your real portrait is now powering the character view.',
          icon: Icons.face_retouching_natural_rounded,
          tone: RewardTone.success,
          coins: 8,
        ),
      );
      _applyStatChanges(coinDelta: 8, xpDelta: 12);
      await _persistUser();
    } catch (error, stackTrace) {
      debugPrint('Portrait upload failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      _initializationError =
          'Could not upload the portrait right now. Please try again.';
      notifyListeners();
    } finally {
      _isUploadingPortrait = false;
      notifyListeners();
    }
  }

  Future<void> clearHeroPortrait() async {
    if (_user == null) return;
    _user!.profileImageUrl = null;
    await _persistUser();
  }

  Future<void> deleteDebt(DebtModel debt) async {
    await _fs.deleteDebt(debt.id);
  }

  Future<void> deleteGoal(GoalModel goal) async {
    await _fs.deleteGoal(goal.id);
  }

  Future<void> deleteExpense(ExpenseModel expense) async {
    await _fs.deleteExpense(expense.id);
  }

  bool isAchievementUnlocked(String key) {
    return _user?.achievements.contains(key) ?? false;
  }

  double achievementProgress(String key) {
    final user = _user;
    if (user == null) return 0;

    switch (key) {
      case 'first_log':
        return _expenses.isNotEmpty ? 1 : 0;
      case 'budget_guard':
        return user.todaySpent <= user.dailyLimit && _expenses.isNotEmpty ? 1 : 0;
      case 'streak_3':
        return (user.streak / 3).clamp(0, 1);
      case 'streak_7':
        return (user.streak / 7).clamp(0, 1);
      case 'first_debt_paid':
        return _debts.any((debt) => debt.isPaid) ? 1 : 0;
      case 'first_goal':
        return _goals.any((goal) => goal.isCompleted) ? 1 : 0;
      case 'wardrobe_upgrade':
        return user.unlockedSkins.length > 1 ? 1 : 0;
      default:
        return 0;
    }
  }

  String achievementProgressLabel(String key) {
    final user = _user;
    if (user == null) return '0%';

    switch (key) {
      case 'first_log':
        return '${_expenses.length > 1 ? 1 : _expenses.length}/1';
      case 'budget_guard':
        return user.todaySpent <= user.dailyLimit
            ? 'Budget safe'
            : '\$${(user.todaySpent - user.dailyLimit).toStringAsFixed(0)} over';
      case 'streak_3':
        return '${user.streak}/3';
      case 'streak_7':
        return '${user.streak}/7';
      case 'first_debt_paid':
        return _debts.any((debt) => debt.isPaid) ? 'Done' : 'Not yet';
      case 'first_goal':
        return _goals.any((goal) => goal.isCompleted) ? 'Done' : 'Not yet';
      case 'wardrobe_upgrade':
        return '${user.unlockedSkins.length}/2';
      default:
        return '';
    }
  }

  Future<void> _syncDerivedUnlocks() async {
    if (_user == null) return;

    if (_user!.streak >= 3) {
      _unlockAchievement('streak_3');
      _unlockSkin('sprint_kit');
    }
    if (_user!.streak >= 7) {
      _unlockAchievement('streak_7');
    }
    if (_user!.level >= 4) {
      _unlockAvatar('rush');
    }
    if (_user!.level >= 6) {
      _unlockAvatar('sage');
    }
    if (_user!.level >= 8) {
      _unlockAvatar('luxe');
    }
  }

  void _listenExpenses(String uid) {
    _expensesSubscription?.cancel();
    _expensesSubscription = _fs.getExpenses(uid).listen(
      (list) {
        _expenses = list;
        notifyListeners();
      },
      onError: _handleStreamError,
    );
  }

  void _listenDebts(String uid) {
    _debtsSubscription?.cancel();
    _debtsSubscription = _fs.getDebts(uid).listen(
      (list) {
        _debts = list;
        notifyListeners();
      },
      onError: _handleStreamError,
    );
  }

  void _listenGoals(String uid) {
    _goalsSubscription?.cancel();
    _goalsSubscription = _fs.getGoals(uid).listen(
      (list) {
        _goals = list;
        notifyListeners();
      },
      onError: _handleStreamError,
    );
  }

  void _handleStreamError(Object error, StackTrace stackTrace) {
    debugPrint('Firestore stream failed: $error');
    debugPrintStack(stackTrace: stackTrace);

    if (error is FirebaseException) {
      _initializationError ??= _friendlyFirebaseMessage(error);
      notifyListeners();
    }
  }

  String _friendlyFirebaseMessage(FirebaseException error) {
    switch (error.code) {
      case 'permission-denied':
        return 'Firestore access is blocked by Firebase rules. Open Firestore in Firebase Console and allow this signed-in user to read and write data.';
      case 'unavailable':
        return 'Firebase is temporarily unavailable. Check the emulator internet connection and try again.';
      default:
        return error.message ?? 'Could not sync account data with Firebase.';
    }
  }

  Future<void> _checkDailyReset() async {
    if (_user == null) return;

    final now = DateTime.now();
    final last = _user!.lastActiveDate;

    if (_isSameDay(now, last)) return;

    if (_user!.todaySpent <= _user!.dailyLimit) {
      _user!.streak += 1;
      _user!.bestStreak = _user!.streak > _user!.bestStreak ? _user!.streak : _user!.bestStreak;
      _applyStatChanges(
        xpDelta: 15,
        coinDelta: 10,
        healthDelta: 5,
        energyDelta: 8,
      );
      _queueReward(
        const RewardPacket(
          title: 'Day Cleared',
          message: 'You finished the day under budget and kept the streak alive.',
          icon: Icons.shield_rounded,
          tone: RewardTone.success,
          xp: 15,
          coins: 10,
        ),
      );
    } else {
      _user!.streak = 0;
      _applyStatChanges(healthDelta: -4, energyDelta: -4);
    }

    _user!.claimedMissionKeys = [];
    _user!.todaySpent = 0;
    _user!.lastActiveDate = now;
    await _syncDerivedUnlocks();
    await _persistUser();
  }

  void _repairPlayerLoadout() {
    if (_user == null) return;
    if (_user!.unlockedAvatars.isEmpty) {
      _user!.unlockedAvatars = ['atlas', 'nova'];
    }
    if (_user!.unlockedSkins.isEmpty) {
      _user!.unlockedSkins = ['starter_uniform'];
    }
    if (!_user!.unlockedAvatars.contains(_user!.selectedAvatar)) {
      _user!.selectedAvatar = _user!.unlockedAvatars.first;
    }
    if (!_user!.unlockedSkins.contains(_user!.equippedSkin)) {
      _user!.equippedSkin = _user!.unlockedSkins.first;
    }
    if (_user!.bestStreak < _user!.streak) {
      _user!.bestStreak = _user!.streak;
    }
  }

  void _applyStatChanges({
    int xpDelta = 0,
    int coinDelta = 0,
    int healthDelta = 0,
    int energyDelta = 0,
  }) {
    if (_user == null) return;
    _user!.xp = (_user!.xp + xpDelta).clamp(0, 999999);
    _user!.coins = (_user!.coins + coinDelta).clamp(0, 999999);
    _user!.health = (_user!.health + healthDelta).clamp(0, 100);
    _user!.energy = (_user!.energy + energyDelta).clamp(0, 100);
  }

  void _handleLevelUp(int oldLevel) {
    if (_user == null) return;
    _user!.checkLevelUp();
    if (_user!.level > oldLevel) {
      _showLevelUp = true;
    }
  }

  Future<void> _persistUser() async {
    if (_user == null) return;
    await _fs.updateUser(_user!);
    notifyListeners();
  }

  void _queueReward(RewardPacket reward) {
    _activeReward = reward;
  }

  void _unlockAchievement(String key) {
    if (_user == null || _user!.achievements.contains(key)) return;
    _user!.achievements.add(key);
    unawaited(_fs.unlockAchievement(_user!.uid, key));
  }

  void _unlockSkin(String skinId) {
    if (_user == null || _user!.unlockedSkins.contains(skinId)) return;
    _user!.unlockedSkins.add(skinId);
    unawaited(
      _fs.recordSkinEvent(
        userId: _user!.uid,
        skinId: skinId,
        action: 'unlocked',
      ),
    );
  }

  void _unlockAvatar(String avatarId) {
    if (_user == null || _user!.unlockedAvatars.contains(avatarId)) return;
    _user!.unlockedAvatars.add(avatarId);
  }

  List<MissionProgress> _buildMissionProgress() {
    final user = _user;
    if (user == null) return const [];

    final hasLoggedExpense = todayExpenses.isNotEmpty;
    final hasDebtPayment = _debts.any((debt) => debt.paidAmount > 0);
    final hasGoalSaving = _goals.any((goal) => goal.savedAmount > 0);
    final underBudget = user.todaySpent <= user.dailyLimit && hasLoggedExpense;

    return missionCatalog.map((mission) {
      late final double progress;
      late final String progressLabel;
      late final bool isCompleted;

      switch (mission.key) {
        case 'log_expense':
          progress = hasLoggedExpense ? 1 : 0;
          progressLabel = hasLoggedExpense ? 'Done' : '0/1';
          isCompleted = hasLoggedExpense;
          break;
        case 'stay_budget':
          progress = underBudget ? 1 : (1 - user.budgetProgress).clamp(0, 1);
          progressLabel = underBudget
              ? 'Shield up'
              : '\$${user.todaySpent.toStringAsFixed(0)} / \$${user.dailyLimit.toStringAsFixed(0)}';
          isCompleted = underBudget;
          break;
        case 'repay_debt':
          progress = hasDebtPayment ? 1 : 0;
          progressLabel = hasDebtPayment ? 'Done' : '0/1';
          isCompleted = hasDebtPayment;
          break;
        case 'save_goal':
          progress = hasGoalSaving ? 1 : 0;
          progressLabel = hasGoalSaving ? 'Done' : '0/1';
          isCompleted = hasGoalSaving;
          break;
        case 'streak_push':
          progress = (user.streak / 3).clamp(0, 1);
          progressLabel = '${user.streak}/3';
          isCompleted = user.streak >= 3;
          break;
        default:
          progress = 0;
          progressLabel = '';
          isCompleted = false;
      }

      return MissionProgress(
        definition: mission,
        progress: progress,
        progressLabel: progressLabel,
        isCompleted: isCompleted,
        isClaimed: user.claimedMissionKeys.contains(mission.key),
      );
    }).toList();
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  @override
  Future<void> dispose() async {
    await clearSession(notify: false);
    super.dispose();
  }
}
