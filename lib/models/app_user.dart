class AppUser {
  final int id;
  final String name, email, role;
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });
  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
    id: j['id'] as int,
    name: j['name'] ?? '',
    email: j['email'] ?? '',
    role: j['role'] ?? 'staff',
  );
}
