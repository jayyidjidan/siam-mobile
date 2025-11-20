class AppUser {
  final String id;
  final String email;
  final String role;
  final String? refId;

  AppUser({
    required this.id,
    required this.email,
    required this.role,
    this.refId,
  });

  factory AppUser.fromMap(String id, Map<String, dynamic> data) {
    return AppUser(
      id: id,
      email: data['email'] ?? '',
      role: data['role'] ?? 'siswa',
      refId: data['refId'],
    );
  }

  Map<String, dynamic> toMap() {
    return {'email': email, 'role': role, 'refId': refId};
  }
}
