class UserModel {
  final String id;
  final String name;
  final String email;
  final bool biometricEnabled;
  final String currency;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.biometricEnabled = true,
    this.currency = '৳',
  });

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    bool? biometricEnabled,
    String? currency,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      currency: currency ?? this.currency,
    );
  }
}

