class User {
  final int? id;
  final String username;
  final String role;
  final String nama;
  final String? email;

  User({
    this.id,
    required this.username,
    required this.role,
    required this.nama,
    this.email,
  });

  factory User.fromMap(Map<String, dynamic> map) => User(
    id: map['id'] as int?,
    username: map['username'] as String,
    role: map['role'] as String,
    nama: map['nama'] as String,
    email: map['email'] as String?,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'username': username,
    'role': role,
    'nama': nama,
    'email': email,
  };
}
