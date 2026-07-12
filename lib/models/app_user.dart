import 'package:catalyst/models/enums.dart';

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.photoUrl,
    this.headline,
    this.createdAt,
  });

  final String id;
  final String name;
  final String email;
  final UserRole role;
  final String? photoUrl;
  final String? headline;
  final DateTime? createdAt;

  bool get isStudent => role == UserRole.student;
  bool get isStartup => role == UserRole.startup;

  String get initials {
    final List<String> parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) {
      return '?';
    }
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    final String first = parts.first.substring(0, 1);
    final String last = parts.last.substring(0, 1);
    return '$first$last'.toUpperCase();
  }

  AppUser copyWith({
    String? name,
    String? email,
    UserRole? role,
    String? photoUrl,
    String? headline,
  }) {
    return AppUser(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      photoUrl: photoUrl ?? this.photoUrl,
      headline: headline ?? this.headline,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'email': email,
      'role': role.name,
      'photoUrl': photoUrl,
      'headline': headline,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  static AppUser fromMap(Map<String, dynamic> map) {
    return AppUser(
      id: map['id'] as String,
      name: map['name'] as String,
      email: map['email'] as String,
      role: UserRole.fromName(map['role'] as String? ?? 'student'),
      photoUrl: map['photoUrl'] as String?,
      headline: map['headline'] as String?,
      createdAt: _parseDate(map['createdAt']),
    );
  }

  static DateTime? _parseDate(Object? value) {
    if (value is String) {
      return DateTime.tryParse(value);
    }
    return null;
  }
}
