class User {
  final int id;
  final String email;
  final bool isKycVerified;
  final bool isSuperuser;
  final String? tatumDepositAddress;

  User({
    required this.id,
    required this.email,
    required this.isKycVerified,
    required this.isSuperuser,
    this.tatumDepositAddress,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int,
      email: json['email'] as String,
      isKycVerified: json['is_kyc_verified'] as bool? ?? false,
      isSuperuser: json['is_superuser'] as bool? ?? false,
      tatumDepositAddress: json['tatum_deposit_address'] as String?,
    );
  }
}
