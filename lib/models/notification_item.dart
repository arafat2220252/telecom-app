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
}
