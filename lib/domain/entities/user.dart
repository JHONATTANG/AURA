class AuraUser {
  final String id;
  final String email;
  final String fullName;
  final String role; // owner | viewer | support
  final bool emailVerified;

  const AuraUser({
    required this.id,
    required this.email,
    required this.fullName,
    this.role = 'owner',
    this.emailVerified = true,
  });

  factory AuraUser.fromJson(Map<String, dynamic> j) => AuraUser(
        id: j['id'] as String,
        email: j['email'] as String,
        fullName: (j['full_name'] ?? j['fullName'] ?? '') as String,
        role: (j['role'] ?? 'owner') as String,
        emailVerified: (j['email_verified'] ?? j['emailVerified'] ?? true) as bool,
      );
}
