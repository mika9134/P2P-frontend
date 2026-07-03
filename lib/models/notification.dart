class AppNotification {
  final String id;
  final int userId;
  final String type;
  final String title;
  final String body;
  final bool isRead;
  final String? tradeId;
  final DateTime createdAt;

  AppNotification({
    required this.id,
    required this.userId,
    required this.type,
    required this.title,
    required this.body,
    required this.isRead,
    this.tradeId,
    required this.createdAt,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] as String,
      userId: json['user_id'] as int,
      type: json['type'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      isRead: json['is_read'] as bool,
      tradeId: json['trade_id'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}
