import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/loan_model.dart';
import '../../providers/loan_provider.dart';
import '../../l10n/app_localizations.dart';
import '../../utils/colors.dart';

class EditLoanScreen extends StatefulWidget {
  final LoanModel loan;
  const EditLoanScreen({super.key, required this.loan});

  @override
  State<EditLoanScreen> createState() => _EditLoanScreenState();
}

class _EditLoanScreenState extends State<EditLoanScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _lenderController;
  late TextEditingController _principalController;
  late TextEditingController _rateController;
  late TextEditingController _periodController;
  late TextEditingController _notesController;
  late DateTime _startDate;
  late DateTime _nextDueDate;
  late int _paidMonths;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final l = widget.loan;
    _lenderController = TextEditingController(text: l.lenderName);
    _principalController = TextEditingController(text: l.principal.toString());
    _rateController = TextEditingController(text: l.annualInterestRate.toString());
    _periodController = TextEditingController(text: l.periodMonths.toString());
    _notesController = TextEditingController(text: l.notes ?? '');
    _startDate = l.startDate;
    _nextDueDate = l.nextDueDate;
    _paidMonths = l.paidMonths;
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(localizations.editLoan)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _lenderController,
              decoration: InputDecoration(
                labelText: localizations.lenderName,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
              ),
              validator: (v) => (v == null || v.trim().isEmpty) ? localizations.pleaseEnterLenderName : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _principalController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: localizations.principalAmount,
                prefixText: 'Rs ',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
              ),
              validator: (v) {
                final d = double.tryParse(v ?? '');
                return (d == null || d <= 0) ? localizations.pleaseEnterPrincipal : null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _rateController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: localizations.interestRate,
                suffixText: '%',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
              ),
              validator: (v) {
                final d = double.tryParse(v ?? '');
                return (d == null || d < 0) ? localizations.pleaseEnterInterestRate : null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _periodController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: localizations.periodMonths,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
              ),
              validator: (v) {
                final i = int.tryParse(v ?? '');
                return (i == null || i <= 0) ? localizations.pleaseEnterPeriod : null;
              },
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _startDate,
                  firstDate: DateTime(2000),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );
                if (picked != null) setState(() => _startDate = picked);
              },
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: localizations.startDate,
                  prefixIcon: const Icon(Icons.event),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Text('${_startDate.day}/${_startDate.month}/${_startDate.year}'),
              ),
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _nextDueDate,
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
                );
                if (picked != null) setState(() => _nextDueDate = picked);
              },
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: localizations.nextPaymentDate,
                  prefixIcon: const Icon(Icons.event_repeat),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Text('${_nextDueDate.day}/${_nextDueDate.month}/${_nextDueDate.year}'),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesController,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: localizations.notes,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isLoading ? null : _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _isLoading
                  ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : Text(localizations.saveChanges),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    final localizations = AppLocalizations.of(context);
    try {
      final updated = widget.loan.copyWith(
        lenderName: _lenderController.text.trim(),
        principal: double.parse(_principalController.text),
        annualInterestRate: double.parse(_rateController.text),
        periodMonths: int.parse(_periodController.text),
        startDate: _startDate,
        nextDueDate: _nextDueDate,
        paidMonths: _paidMonths,
        notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      );
      await Provider.of<LoanProvider>(context, listen: false).updateLoan(updated);
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${localizations.error}: $e'), backgroundColor: AppColors.error),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _lenderController.dispose();
    _principalController.dispose();
    _rateController.dispose();
    _periodController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}