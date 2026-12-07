class UserModel {
  final String id;
  final String name;
  final String email;
  final int xp;
  final int level;
  final int streak;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.xp = 0,
    this.level = 1,
    this.streak = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'xp': xp,
      'level': level,
      'streak': streak,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      xp: map['xp'] ?? 0,
      level: map['level'] ?? 1,
      streak: map['streak'] ?? 0,
    );
  }
}