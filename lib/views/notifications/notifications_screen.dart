import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/notification_provider.dart';
import '../../l10n/app_localizations.dart';
import '../../utils/colors.dart';
import '../../models/app_notification_model.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final provider = Provider.of<NotificationProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.notifications),
        actions: [
          if (provider.notifications.isNotEmpty)
            TextButton(
              onPressed: () => provider.clearAll(),
              child: Text(localizations.clearAll),
            ),
        ],
      ),
      body: provider.notifications.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.notifications_off_outlined, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              localizations.noNotifications,
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
          ],
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: provider.notifications.length,
        itemBuilder: (context, index) {
          final n = provider.notifications[index];
          final isLoan = n.type == NotificationType.loan;

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            color: n.isRead ? Colors.white : AppColors.primary.withOpacity(0.05),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: ListTile(
              onTap: () {
                provider.markAsRead(n.id);
              },
              leading: CircleAvatar(
                backgroundColor: (isLoan ? Colors.blue : Colors.orange).withOpacity(0.1),
                child: Icon(
                  isLoan ? Icons.account_balance : Icons.receipt_long,
                  color: isLoan ? Colors.blue : Colors.orange,
                ),
              ),
              title: Text(
                n.title,
                style: TextStyle(
                  fontWeight: n.isRead ? FontWeight.normal : FontWeight.bold,
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(n.body),
                ],
              ),
              trailing: IconButton(
                icon: const Icon(Icons.close, size: 18),
                onPressed: () => provider.dismissNotification(n.id),
              ),
            ),
          );
        },
      ),
    );
  }
}