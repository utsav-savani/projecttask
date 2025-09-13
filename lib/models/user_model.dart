class UserModel {
  final String uid;
  final String email;
  final String role;
  final String name;
  final DateTime createdAt;

  UserModel({
    required this.uid,
    required this.email,
    required this.role,
    required this.name,
    required this.createdAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      email: map['email'] ?? '',
      role: map['role'] ?? '',
      name: map['name'] ?? '',
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'role': role,
      'name': name,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  bool get isAdmin => role == 'admin';
  bool get isReviewer => role == 'reviewer' || role == 'admin';
  bool get isCandidate => role == 'candidate';
}

class UserRole {
  static const String admin = 'admin';
  static const String reviewer = 'reviewer';
  static const String candidate = 'candidate';
  
  static List<String> get all => [admin, reviewer, candidate];
}