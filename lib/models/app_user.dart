enum UserRole { admin, dosen, mahasiswa }

extension UserRoleLabel on UserRole {
  String get label => switch (this) {
    UserRole.admin => 'Admin',
    UserRole.dosen => 'Dosen',
    UserRole.mahasiswa => 'Mahasiswa',
  };
}

class AppUser {
  final String id;
  final String name;
  final String username;
  final String password;
  final UserRole role;
  final String? nim;
  final String? prodi;

  const AppUser({
    required this.id,
    required this.name,
    required this.username,
    required this.password,
    required this.role,
    this.nim,
    this.prodi,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'username': username,
    'password': password,
    'role': role.name,
    'nim': nim,
    'prodi': prodi,
  };

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
    id: json['id'] as String,
    name: json['name'] as String,
    username: json['username'] as String,
    password: json['password'] as String,
    role: UserRole.values.firstWhere((e) => e.name == json['role']),
    nim: json['nim'] as String?,
    prodi: json['prodi'] as String?,
  );
}
