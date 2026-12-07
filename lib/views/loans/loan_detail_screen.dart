import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/loan_model.dart';
import '../../providers/loan_provider.dart';
import '../../l10n/app_localizations.dart';
import '../../utils/colors.dart';
import '../../utils/currency_formatter.dart';
import 'edit_loan_screen.dart';

class LoanDetailScreen extends StatelessWidget {
  final LoanModel loan;
  const LoanDetailScreen({super.key, required this.loan});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final provider = Provider.of<LoanProvider>(context);
    // Always use fresh copy from provider if available
    final current = provider.loans.firstWhere(
          (l) => l.id == loan.id,
      orElse: () => loan,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(current.lenderName),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              final changed = await Navigator.push<bool>(
                context,
                MaterialPageRoute(builder: (_) => EditLoanScreen(loan: current)),
              );
              if (changed == true && context.mounted) Navigator.pop(context, true);
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: () => _confirmDelete(context, localizations, current),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _summaryCard(current, localizations),
          const SizedBox(height: 16),
          _progressCard(current, localizations),
          if (!current.isCompleted) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  await provider.recordPayment(current.id);
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(localizations.paymentRecorded),
                      backgroundColor: AppColors.success,
                    ),
                  );
                },
                icon: const Icon(Icons.check_circle),
                label: Text(localizations.recordPayment),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.secondary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ] else ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.success.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.success.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.verified, color: AppColors.success),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      localizations.loanCompleted,
                      style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.success),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (current.notes != null && current.notes!.isNotEmpty) ...[
            const SizedBox(height: 16),
            _notesCard(current.notes!),
          ],
          const SizedBox(height: 24),
          Text(
            localizations.amortizationSchedule,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ..._buildScheduleRows(context, current, localizations),
        ],
      ),
    );
  }

  Widget _summaryCard(LoanModel l, AppLocalizations localizations) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF1A4D8C), Color(0xFF1E3A8A)]),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(localizations.monthlyEmi, style: const TextStyle(color: Colors.white70, fontSize: 12)),
          const SizedBox(height: 4),
          Text(
            CurrencyFormatter.formatLKR(l.emi),
            style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _infoTile(localizations.principalAmount, CurrencyFormatter.formatLKR(l.principal))),
              Expanded(child: _infoTile(localizations.interestRate, '${l.annualInterestRate.toStringAsFixed(2)}%')),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _infoTile(localizations.totalInterest, CurrencyFormatter.formatLKR(l.totalInterest))),
              Expanded(child: _infoTile(localizations.totalPayable, CurrencyFormatter.formatLKR(l.totalPayable))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoTile(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _progressCard(LoanModel l, AppLocalizations localizations) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${localizations.paidMonths}: ${l.paidMonths} / ${l.periodMonths}',
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
                Text(
                  '${(l.progress * 100).toStringAsFixed(0)}%',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 13),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: l.progress,
                backgroundColor: Colors.grey[200],
                color: l.isCompleted ? AppColors.success : AppColors.primary,
                minHeight: 8,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _infoTile2(
                    localizations.remainingBalance,
                    CurrencyFormatter.formatLKR(l.remainingAmount),
                    AppColors.credit,
                  ),
                ),
                Expanded(
                  child: _infoTile2(
                    localizations.remainingMonths,
                    '${l.remainingMonths}',
                    Colors.grey[800]!,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoTile2(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 11, color: Colors.grey[600])),
        const SizedBox(height: 2),
        Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }

  Widget _notesCard(String notes) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.notes, size: 16, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Expanded(child: Text(notes, style: TextStyle(fontSize: 13, color: Colors.grey[800]))),
        ],
      ),
    );
  }

  List<Widget> _buildScheduleRows(BuildContext context, LoanModel l, AppLocalizations localizations) {
    final schedule = l.schedule;
    final rows = <Widget>[];
    for (final row in schedule) {
      final isPaid = row['isPaid'] as bool;
      final isNext = !isPaid && row['month'] == (l.paidMonths + 1);
      rows.add(
        Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isNext
                ? AppColors.primary.withOpacity(0.05)
                : (isPaid ? AppColors.success.withOpacity(0.05) : Colors.white),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isNext
                  ? AppColors.primary.withOpacity(0.4)
                  : (isPaid ? AppColors.success.withOpacity(0.3) : Colors.grey.shade200),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: isPaid ? AppColors.success : AppColors.primary,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${localizations.month} ${row['month']}',
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    CurrencyFormatter.formatLKR(row['emi'] as double),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  if (isPaid) ...[
                    const SizedBox(width: 6),
                    const Icon(Icons.check_circle, color: AppColors.success, size: 16),
                  ],
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(child: _smallRow(localizations.interestPortion, CurrencyFormatter.formatCompact(row['interest'] as double), AppColors.expense)),
                  Expanded(child: _smallRow(localizations.principalPortion, CurrencyFormatter.formatCompact(row['principal'] as double), AppColors.income)),
                  Expanded(child: _smallRow(localizations.balance, CurrencyFormatter.formatCompact(row['balance'] as double), Colors.grey[700]!)),
                ],
              ),
            ],
          ),
        ),
      );
    }
    return rows;
  }

  Widget _smallRow(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 9, color: Colors.grey[600])),
        Text(value, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
      ],
    );
  }

  Future<void> _confirmDelete(BuildContext context, AppLocalizations localizations, LoanModel loan) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(localizations.deleteLoan),
        content: Text(localizations.deleteLoanWarning),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(localizations.cancel)),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(localizations.delete, style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    await Provider.of<LoanProvider>(context, listen: false).deleteLoan(loan.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(localizations.loanDeleted), backgroundColor: AppColors.success),
    );
    Navigator.pop(context, true);
  }
}