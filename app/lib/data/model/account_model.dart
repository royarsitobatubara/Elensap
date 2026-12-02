class AccountModel {
  final String userId;
  final String username;
  final String password;
  final String gender;
  final bool isActive;

  const AccountModel({
    required this.userId,
    required this.username,
    this.password = '',
    this.gender = '',
    this.isActive = false,
  });

  factory AccountModel.fromFirebase({
    required String userId,
    required Map<dynamic, dynamic> json,
    bool isActive = false,
  }) {
    return AccountModel(
      userId: userId,
      username: (json['username'] ?? '').toString(),
      password: (json['password'] ?? '').toString(),
      gender: (json['gender'] ?? '').toString(),
      isActive: isActive,
    );
  }

  factory AccountModel.fromMap(Map<String, dynamic> map) {
    return AccountModel(
      userId: map['user_id'] as String,
      username: (map['username'] as String?) ?? '',
      password: (map['password'] as String?) ?? '',
      gender: (map['gender'] as String?) ?? '',
      isActive: (map['is_active'] as int?) == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'username': username,
      'password': password,
      'gender': gender,
      'is_active': isActive ? 1 : 0,
    };
  }
}