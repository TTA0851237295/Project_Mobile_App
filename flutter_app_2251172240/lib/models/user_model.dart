class User {
  final int id;
  final String email;
  final String fullName;
  final String? phoneNumber;
  final String? address;
  final int loyaltyPoints;
  final bool isActive;
  final String role;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  User({
    required this.id,
    required this.email,
    required this.fullName,
    this.phoneNumber,
    this.address,
    required this.loyaltyPoints,
    required this.isActive,
    required this.role,
    this.createdAt,
    this.updatedAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? 0,
      email: json['email'] ?? '',
      fullName: json['full_name'] ?? '',
      phoneNumber: json['phone_number'],
      address: json['address'],
      loyaltyPoints: json['loyalty_points'] ?? 0,
      isActive: json['is_active'] ?? false,
      role: json['role'] ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
    );
  }
}

class LoginResponse {
  final String token;
  final String tokenType;
  final User user;
  final String studentId;

  LoginResponse({
    required this.token,
    required this.tokenType,
    required this.user,
    required this.studentId,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      token: json['token'] ?? '',
      tokenType: json['token_type'] ?? 'Bearer',
      user: User.fromJson(json['user']),
      studentId: json['student_id'] ?? '',
    );
  }
}

