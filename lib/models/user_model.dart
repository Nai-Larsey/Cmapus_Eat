class UserModel {
  final String uid;
  final String email;
  final bool isAdmin;
  final String name;
  final String cafeteria;

  UserModel({
    required this.uid,
    required this.email,
    required this.isAdmin,
    required this.name,
    required this.cafeteria,
  });

  factory UserModel.fromMap(Map<String, dynamic> data, String uid) {
    return UserModel(
      uid: uid,
      email: data['email'] ?? '',
      isAdmin: data['isAdmin'] ?? false,
      name: data['name'] ?? '',
      cafeteria: data['cafeteria'] ?? 'Oyibi',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'isAdmin': isAdmin,
      'name': name,
      'cafeteria': cafeteria,
      'createdAt': DateTime.now().toIso8601String(),
    };
  }
}
