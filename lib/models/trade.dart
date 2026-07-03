class Trade {
  final String id;
  final String offerId;
  final int makerId;
  final int takerId;
  final double fiatAmount;
  final double cryptoAmount;
  final double price;
  final String status;
  final DateTime expiresAt;
  final DateTime createdAt;

  final double? platformFeeAmount;
  final double? platformFeePercentage;

  Trade({
    required this.id,
    required this.offerId,
    required this.makerId,
    required this.takerId,
    required this.fiatAmount,
    required this.cryptoAmount,
    required this.price,
    required this.status,
    required this.expiresAt,
    required this.createdAt,
    this.platformFeeAmount,
    this.platformFeePercentage,
  });

  factory Trade.fromJson(Map<String, dynamic> json) {
    return Trade(
      id: json['id'] as String,
      offerId: json['offer_id'] as String,
      makerId: json['maker_id'] as int,
      takerId: json['taker_id'] as int,
      fiatAmount: double.parse(json['fiat_amount'].toString()),
      cryptoAmount: double.parse(json['crypto_amount'].toString()),
      price: double.parse(json['price'].toString()),
      status: json['status'] as String,
      expiresAt: DateTime.parse(json['expires_at'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
      platformFeeAmount: json['platform_fee_amount'] != null
          ? double.parse(json['platform_fee_amount'].toString())
          : null,
      platformFeePercentage: json['platform_fee_percentage'] != null
          ? double.parse(json['platform_fee_percentage'].toString())
          : null,
    );
  }
}
