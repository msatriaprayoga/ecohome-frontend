enum UserRole { pembeli, penjual }

extension UserRoleX on UserRole {
  String get label => switch (this) {
        UserRole.pembeli => 'Pembeli',
        UserRole.penjual => 'Penjual / Mitra',
      };
}

class UserAccount {
  const UserAccount({
    required this.name,
    required this.email,
    required this.role,
    this.phone = '',
    this.address = '',
  });

  final String name;
  final String email;
  final UserRole role;
  final String phone;
  final String address;

  /// Peran `admin` dari server dipetakan ke pembeli (app ini tidak punya layar admin).
  factory UserAccount.fromJson(Map<String, dynamic> j) => UserAccount(
        name: j['name'] as String,
        email: j['email'] as String,
        role: j['role'] == 'penjual' ? UserRole.penjual : UserRole.pembeli,
        phone: (j['phone'] as String?) ?? '',
        address: (j['address'] as String?) ?? '',
      );

  UserAccount copyWith({
    String? name,
    String? phone,
    String? address,
    UserRole? role,
  }) {
    return UserAccount(
      name: name ?? this.name,
      email: email,
      role: role ?? this.role,
      phone: phone ?? this.phone,
      address: address ?? this.address,
    );
  }
}