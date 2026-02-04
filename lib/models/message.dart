class Message {
  const Message({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.itemId,
    required this.message,
    required this.createdAt,
  });

  final String id;
  final String senderId;
  final String receiverId;
  final String itemId;
  final String message;
  final DateTime createdAt;

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'] as String,
      senderId: json['sender_id'] as String,
      receiverId: json['receiver_id'] as String,
      itemId: json['item_id'] as String,
      message: json['message'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sender_id': senderId,
      'receiver_id': receiverId,
      'item_id': itemId,
      'message': message,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
