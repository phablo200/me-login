class UserModel {
  final String id;
  final String name;
  final String email;
  final String createdAt;
  final String updatedAt;
  final String token;
  final String oneWeekToken;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.createdAt,
    required this.updatedAt,
    required this.token,
    required this.oneWeekToken,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? json['_id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
      token: json['token'] ?? '',
      oneWeekToken: json['oneWeekToken'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'token': token,
      'oneWeekToken': oneWeekToken,
    };
  }
}
