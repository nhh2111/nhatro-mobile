class UserRequest {
  final String fullName;
  final String email;
  final String phone;
  final String cccd;
  final String role;
  final bool status;
  final String avatar;
  final String? password;

  UserRequest({
    required this.fullName,
    required this.email,
    required this.phone,
    required this.cccd,
    this.role = 'STAFF',
    required this.status,
    this.avatar = '',
    this.password,
  });

  Map<String, dynamic> toJson() => {
    "full_name": fullName,
    "email": email,
    "phone": phone,
    "cccd": cccd,
    "role": role,
    "status": status,
    "avatar": avatar,
    if (password != null) "password": password,
  };
}
