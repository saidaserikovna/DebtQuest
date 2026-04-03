class UserModel {
  final String uid;
  final String email;
  final String name;
  String? profileImageUrl;
  String selectedAvatar;
  List<String> unlockedAvatars;
  String equippedSkin;
  List<String> unlockedSkins;
  int level;
  int xp;
  int coins;
  int health;
  int energy;
  int streak;
  int bestStreak;
  double dailyLimit;
  double todaySpent;
  double totalDebtPaid;
  double totalSaved;
  DateTime lastActiveDate;
  List<String> achievements;
  List<String> claimedMissionKeys;
  List<String> notificationTokens;

  UserModel({
    required this.uid,
    required this.email,
    this.name = 'Player',
    this.profileImageUrl,
    this.selectedAvatar = 'nova',
    List<String>? unlockedAvatars,
    this.equippedSkin = 'starter_uniform',
    List<String>? unlockedSkins,
    this.level = 1,
    this.xp = 0,
    this.coins = 60,
    this.health = 100,
    this.energy = 100,
    this.streak = 0,
    this.bestStreak = 0,
    this.dailyLimit = 50.0,
    this.todaySpent = 0.0,
    this.totalDebtPaid = 0.0,
    this.totalSaved = 0.0,
    DateTime? lastActiveDate,
    List<String>? achievements,
    List<String>? claimedMissionKeys,
    List<String>? notificationTokens,
  })  : unlockedAvatars = unlockedAvatars ?? ['atlas', 'nova'],
        unlockedSkins = unlockedSkins ?? ['starter_uniform'],
        lastActiveDate = lastActiveDate ?? DateTime.now(),
        achievements = achievements ?? [],
        claimedMissionKeys = claimedMissionKeys ?? [],
        notificationTokens = notificationTokens ?? [];

  int get xpForNextLevel => 120 + ((level - 1) * 55);
  double get xpProgress => xpForNextLevel == 0 ? 0 : xp / xpForNextLevel;
  double get budgetProgress => dailyLimit == 0 ? 0 : todaySpent / dailyLimit;

  String get avatarState {
    if (health <= 25 || energy <= 20) return 'sad';
    if (budgetProgress > 1.15) return 'stressed';
    if (health <= 50 || energy <= 45) return 'tired';
    if (budgetProgress > 0.85) return 'neutral';
    return 'happy';
  }

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'email': email,
        'name': name,
        'profileImageUrl': profileImageUrl,
        'selectedAvatar': selectedAvatar,
        'unlockedAvatars': unlockedAvatars,
        'equippedSkin': equippedSkin,
        'unlockedSkins': unlockedSkins,
        'level': level,
        'xp': xp,
        'coins': coins,
        'health': health,
        'energy': energy,
        'streak': streak,
        'bestStreak': bestStreak,
        'dailyLimit': dailyLimit,
        'todaySpent': todaySpent,
        'totalDebtPaid': totalDebtPaid,
        'totalSaved': totalSaved,
        'lastActiveDate': lastActiveDate.toIso8601String(),
        'achievements': achievements,
        'claimedMissionKeys': claimedMissionKeys,
        'notificationTokens': notificationTokens,
      };

  factory UserModel.fromMap(Map<String, dynamic> map) => UserModel(
        uid: map['uid'] ?? '',
        email: map['email'] ?? '',
        name: map['name'] ?? 'Player',
        profileImageUrl: map['profileImageUrl'],
        selectedAvatar: map['selectedAvatar'] ?? 'nova',
        unlockedAvatars: List<String>.from(
          map['unlockedAvatars'] ?? const ['atlas', 'nova'],
        ),
        equippedSkin: map['equippedSkin'] ?? 'starter_uniform',
        unlockedSkins: List<String>.from(
          map['unlockedSkins'] ?? const ['starter_uniform'],
        ),
        level: map['level'] ?? 1,
        xp: map['xp'] ?? 0,
        coins: map['coins'] ?? 60,
        health: map['health'] ?? 100,
        energy: map['energy'] ?? 100,
        streak: map['streak'] ?? 0,
        bestStreak: map['bestStreak'] ?? map['streak'] ?? 0,
        dailyLimit: (map['dailyLimit'] ?? 50.0).toDouble(),
        todaySpent: (map['todaySpent'] ?? 0.0).toDouble(),
        totalDebtPaid: (map['totalDebtPaid'] ?? 0.0).toDouble(),
        totalSaved: (map['totalSaved'] ?? 0.0).toDouble(),
        lastActiveDate: map['lastActiveDate'] != null
            ? DateTime.parse(map['lastActiveDate'])
            : DateTime.now(),
        achievements: List<String>.from(map['achievements'] ?? []),
        claimedMissionKeys: List<String>.from(map['claimedMissionKeys'] ?? []),
        notificationTokens: List<String>.from(map['notificationTokens'] ?? []),
      );

  void checkLevelUp() {
    while (xp >= xpForNextLevel) {
      xp -= xpForNextLevel;
      level++;
      coins += 25;
      health = (health + 10).clamp(0, 100);
      energy = (energy + 12).clamp(0, 100);
    }
  }
}
