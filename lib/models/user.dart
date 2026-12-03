
import 'json_parser.dart';

/// User yang dikembalikan Laravel pada `POST /api/login` (`data.user`).
class User {
  final int id;
  final String name;
  final String email;
  final String role;

  const User({
    required this.id,
    required this.name,
    required this.email,
    this.role = 'pelanggan',
  });

  bool get isAdmin => role == 'admin';
  bool get isPelanggan => role == 'pelanggan';

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: parseJsonInt(json['id']),
      name: (json['name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      role: (json['role'] ?? 'pelanggan').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'role': role,
  };
}
