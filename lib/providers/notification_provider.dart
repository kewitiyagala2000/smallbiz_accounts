import 'package:flutter/material.dart';
import '../models/app_notification_model.dart';
import '../models/transaction_model.dart';
import '../models/loan_model.dart';
import '../utils/currency_formatter.dart';

class NotificationProvider with ChangeNotifier {
  List<AppNotification> _notifications = [];
  List<String> _dismissedIds = [];

  List<AppNotification> get notifications => _notifications;
  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  void generateNotifications(List<TransactionModel> transactions, List<LoanModel> loans) {
    final newList = <AppNotification>[];
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));

    // 1. Check Loans
    for (var loan in loans) {
      if (loan.isCompleted) continue;

      final dueDate = DateTime(loan.nextDueDate.year, loan.nextDueDate.month, loan.nextDueDate.day);
      final isOverdue = dueDate.isBefore(today);
      final isDueTomorrow = dueDate == tomorrow;
      final isToday = dueDate == today;

      if (isOverdue || isDueTomorrow || isToday) {
        final id = 'loan_${loan.id}_${loan.paidMonths}';
        if (!_dismissedIds.contains(id)) {
          newList.add(AppNotification(
            id: id,
            title: isOverdue ? 'Overdue Loan Payment!' : 'Loan Payment Due',
            body: '${loan.lenderName} - ${CurrencyFormatter.formatLKR(loan.emi)} is due ${isOverdue ? "overdue" : (isToday ? "today" : "tomorrow")}.',
            type: NotificationType.loan,
            referenceId: loan.id,
          ));
        }
      }
    }

    // 2. Check Credit Sales
    for (var t in transactions) {
      if (t.type == TransactionType.creditSale && !t.isPaid && t.dueDate != null) {
        final dueDate = DateTime(t.dueDate!.year, t.dueDate!.month, t.dueDate!.day);
        final isOverdue = dueDate.isBefore(today);
        final isDueTomorrow = dueDate == tomorrow;

        if (isOverdue || isDueTomorrow) {
          final id = 'credit_${t.id}';
          if (!_dismissedIds.contains(id)) {
            newList.add(AppNotification(
              id: id,
              title: isOverdue ? 'Overdue Credit Payment!' : 'Credit Payment Due Tomorrow',
              body: '${t.customerName ?? "Customer"} - ${CurrencyFormatter.formatLKR(t.amount)}',
              type: NotificationType.creditSale,
              referenceId: t.id,
            ));
          }
        }
      }
    }

    _notifications = newList;
    notifyListeners();
  }

  void markAsRead(String id) {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index != -1) {
      _notifications[index].isRead = true;
      notifyListeners();
    }
  }

  void markAllAsRead() {
    for (var n in _notifications) {
      n.isRead = true;
    }
    notifyListeners();
  }

  void dismissNotification(String id) {
    _dismissedIds.add(id);
    _notifications.removeWhere((n) => n.id == id);
    notifyListeners();
  }

  void clearAll() {
    for (var n in _notifications) {
      _dismissedIds.add(n.id);
    }
    _notifications.clear();
    notifyListeners();
  }
}