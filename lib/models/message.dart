class Message {
  final String id;
  final String tradeId;
  final int senderId;
  final String content;
  final DateTime createdAt;

  Message({
    required this.id,
    required this.tradeId,
    required this.senderId,
    required this.content,
    required this.createdAt,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'] as String,
      tradeId: json['trade_id'] as String,
      senderId: json['sender_id'] as int,
      content: json['content'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}
