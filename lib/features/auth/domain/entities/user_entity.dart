class UserEntity {
  final String id;
  final String email;
  final String? name;
  final String? photoUrl;
  final DateTime createdAt;

  const UserEntity({
    required this.id,
    required this.email,
    this.name,
    this.photoUrl,
    required this.createdAt,
  });

  String get displayName => name ?? email.split('@').first;
}
