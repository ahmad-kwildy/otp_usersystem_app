class User {
  final int? id;
  final String email;
  final String phone;
  final bool isVerified;
  final String? token;

  User({
    this.id,
    required this.email,
    required this.phone,
    this.isVerified = false,
    this.token,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? json['user_id'],
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      isVerified: json['is_verified'] ?? json['verified'] ?? false,
      token: json['token'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'phone': phone,
      'is_verified': isVerified,
      'token': token,
    };
  }

  User copyWith({
    int? id,
    String? email,
    String? phone,
    bool? isVerified,
    String? token,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      isVerified: isVerified ?? this.isVerified,
      token: token ?? this.token,
    );
  }
}
