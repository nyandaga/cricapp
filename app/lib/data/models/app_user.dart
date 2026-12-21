enum UserRole { player, owner }

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.phone,
    required this.role,
  });

  final String id;
  final String name;
  final String phone;
  final UserRole role;

  String get firstName => name.split(' ').first;

  AppUser copyWith({String? name, String? phone, UserRole? role}) => AppUser(
        id: id,
        name: name ?? this.name,
        phone: phone ?? this.phone,
        role: role ?? this.role,
      );

  @override
  bool operator ==(Object other) =>
      other is AppUser &&
      other.id == id &&
      other.name == name &&
      other.phone == phone &&
      other.role == role;

  @override
  int get hashCode => Object.hash(id, name, phone, role);
}
