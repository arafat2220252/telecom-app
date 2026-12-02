class NotificationItem {
  const NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.timeText,
    required this.category,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String message;
  final String timeText;
  final String category;
  final bool isRead;

  NotificationItem copyWith({bool? isRead}) {
    return NotificationItem(
      id: id,
      title: title,
      message: message,
      timeText: timeText,
      category: category,
      isRead: isRead ?? this.isRead,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'message': message,
      'timeText': timeText,
      'category': category,
      'isRead': isRead,
    };
  }

  factory NotificationItem.fromMap(Map<String, dynamic> map) {
    return NotificationItem(
      id: map['id'] as String? ?? '',
      title: map['title'] as String? ?? '',
      message: map['message'] as String? ?? '',
      timeText: map['timeText'] as String? ?? 'Just now',
      category: map['category'] as String? ?? 'Account',
      isRead: map['isRead'] as bool? ?? false,
    );
  }
}
