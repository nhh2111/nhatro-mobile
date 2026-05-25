class Otp {
  final int id;
  final String email;
  final String code;
  final DateTime expiresAt;
  final bool isUsed;

  Otp({
    required this.id,
    required this.email,
    required this.code,
    required this.expiresAt,
    required this.isUsed,
  });

  factory Otp.fromJson(Map<String, dynamic> json) {
    return Otp(
      id: json['id'] ?? 0,
      email: json['email'] ?? '',
      code: json['code'] ?? '',
      expiresAt: DateTime.parse(
        json['expires_at'] ?? DateTime.now().toIso8601String(),
      ),
      isUsed: json['is_used'] ?? false,
    );
  }
}
