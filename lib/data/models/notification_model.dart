class NotificationModel {
  final String id;
  final String title;
  final String message;
  final String ticketId;
  bool isRead;
  final DateTime createdAt;

  NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.ticketId,
    required this.isRead,
    required this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id:        json['id'],
      title:     json['title'],
      message:   json['message'],
      ticketId:  json['ticket_id'],
      isRead:    json['is_read'] ?? false,
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id':         id,
    'title':      title,
    'message':    message,
    'ticket_id':  ticketId,
    'is_read':    isRead,
    'created_at': createdAt.toIso8601String(),
  };
}