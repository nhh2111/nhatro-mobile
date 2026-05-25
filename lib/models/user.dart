class User {
  final int id;
  final String fullName;
  final String email;
  final String phone;
  final String cccd;
  final String role; // STAFF, OWNER
  final bool status;
  final bool isFirstLogin;
  final String avatar;
  final DateTime createdAt;
  final int employerId;

  User({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.cccd,
    required this.role,
    required this.status,
    required this.isFirstLogin,
    required this.avatar,
    required this.createdAt,
    required this.employerId,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? 0,
      fullName: json['full_name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      cccd: json['cccd'] ?? '',
      role: json['role'] ?? '',
      status: json['status'] ?? false,
      isFirstLogin: json['is_first_login'] ?? false,
      avatar: json['avatar'] ?? '',
      createdAt: DateTime.parse(
        json['created_at'] ?? DateTime.now().toIso8601String(),
      ),
      employerId: json['employer_id'] ?? 0,
    );
  }
}
