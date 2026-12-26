enum UserRole { user, admin }

// password hash end baihgui, UI-d hereggui
class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.phone,
    required this.role,
    this.uid,
  });

  factory AppUser.fromMap(Map<String, Object?> map) => AppUser(
    id: map['id'] as int,
    name: map['name'] as String,
    phone: map['phone'] as String,
    role: UserRole.values.byName(map['role'] as String),
    uid: map['uid'] as String?,
  );

  final int id;
  final String name;
  final String phone;
  final UserRole role;

  // Firebase dahi id, neg ch udaa internettei nevtreegui bol null
  final String? uid;

  bool get isAdmin => role == UserRole.admin;
}
