class UserModel {
  final String id;
  final String name;
  final String email;
  final String? photoUrl;
  final int xp;
  final int level;
  final int streak;
  final double? heightCm;
  final double? weightKg;
  final int calorieGoal;
  final int weeklyGoal;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.photoUrl,
    this.xp = 0,
    this.level = 1,
    this.streak = 0,
    this.heightCm,
    this.weightKg,
    this.calorieGoal = 2200,
    this.weeklyGoal = 5,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'email': email,
    'photoUrl': photoUrl,
    'xp': xp,
    'level': level,
    'streak': streak,
    'heightCm': heightCm,
    'weightKg': weightKg,
    'calorieGoal': calorieGoal,
    'weeklyGoal': weeklyGoal,
  };

  factory UserModel.fromMap(Map<String, dynamic> map) => UserModel(
    id: map['id'] ?? '',
    name: map['name'] ?? '',
    email: map['email'] ?? '',
    photoUrl: map['photoUrl'],
    xp: map['xp'] ?? 0,
    level: map['level'] ?? 1,
    streak: map['streak'] ?? 0,
    heightCm: (map['heightCm'] as num?)?.toDouble(),
    weightKg: (map['weightKg'] as num?)?.toDouble(),
    calorieGoal: map['calorieGoal'] ?? 2200,
    weeklyGoal: map['weeklyGoal'] ?? 5,
  );
}