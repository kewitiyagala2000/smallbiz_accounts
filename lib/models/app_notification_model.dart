enum NotificationType { loan, creditSale }

class AppNotification {
  final String id;
  final String title;
  final String body;
  final NotificationType type;
  final String referenceId; // Loan ID or Transaction ID
  bool isRead;

  AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.referenceId,
    this.isRead = false,
  });
}