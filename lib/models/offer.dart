class Offer {
  final String id;
  final int userId;
  final String type; // SELL or BUY
  final String fiatCurrency;
  final double price;
  final double minAmount;
  final double maxAmount;
  final List<String> paymentMethods;
  final String status;
  final DateTime createdAt;

  Offer({
    required this.id,
    required this.userId,
    required this.type,
    required this.fiatCurrency,
    required this.price,
    required this.minAmount,
    required this.maxAmount,
    required this.paymentMethods,
    required this.status,
    required this.createdAt,
  });

  factory Offer.fromJson(Map<String, dynamic> json) {
    return Offer(
      id: json['id'] as String,
      userId: json['user_id'] as int,
      type: json['type'] as String,
      fiatCurrency: json['fiat_currency'] as String,
      price: double.parse(json['price'].toString()),
      minAmount: double.parse(json['min_amount'].toString()),
      maxAmount: double.parse(json['max_amount'].toString()),
      paymentMethods: List<String>.from(json['payment_methods'] ?? []),
      status: json['status'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}
