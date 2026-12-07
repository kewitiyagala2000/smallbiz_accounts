import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../models/loan_model.dart';
import '../../providers/loan_provider.dart';
import '../../providers/user_provider.dart';
import '../../l10n/app_localizations.dart';
import '../../utils/colors.dart';
import '../../utils/currency_formatter.dart';

class AddLoanScreen extends StatefulWidget {
  const AddLoanScreen({super.key});

  @override
  State<AddLoanScreen> createState() => _AddLoanScreenState();
}

class _AddLoanScreenState extends State<AddLoanScreen> {
  final _formKey = GlobalKey<FormState>();
  final _lenderController = TextEditingController();
  final _principalController = TextEditingController();
  final _rateController = TextEditingController();
  final _periodController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime _startDate = DateTime.now();
  DateTime _nextDueDate = DateTime.now().add(const Duration(days: 30));
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _principalController.addListener(_recalc);
    _rateController.addListener(_recalc);
    _periodController.addListener(_recalc);
  }

  void _recalc() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(localizations.addLoan)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _lenderController,
              decoration: InputDecoration(
                labelText: '${localizations.lenderName} *',
                hintText: localizations.lenderNameHint,
                prefixIcon: const Icon(Icons.account_balance),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
              ),
              validator: (v) =>
              (v == null || v.trim().isEmpty) ? localizations.pleaseEnterLenderName : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _principalController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: '${localizations.principalAmount} *',
                prefixText: 'Rs ',
                prefixIcon: const Icon(Icons.attach_money),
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
                labelText: '${localizations.interestRate} *',
                hintText: 'e.g. 12.5',
                suffixText: '%',
                prefixIcon: const Icon(Icons.percent),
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
                labelText: '${localizations.periodMonths} *',
                suffixText: localizations.periodMonths,
                prefixIcon: const Icon(Icons.calendar_month),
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
            _buildPreview(localizations),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isLoading ? null : _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.secondary,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _isLoading
                  ? const SizedBox(
                height: 22, width: 22,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
              )
                  : Text(localizations.saveLoan),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreview(AppLocalizations localizations) {
    final p = double.tryParse(_principalController.text);
    final r = double.tryParse(_rateController.text);
    final n = int.tryParse(_periodController.text);
    if (p == null || r == null || n == null || p <= 0 || n <= 0 || r < 0) {
      return const SizedBox.shrink();
    }
    final preview = LoanModel(
      id: 'preview',
      lenderName: '',
      principal: p,
      annualInterestRate: r,
      periodMonths: n,
      startDate: _startDate,
      nextDueDate: _nextDueDate,
      createdAt: DateTime.now(),
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF1A4D8C), Color(0xFF1E3A8A)]),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            localizations.loanSummary.toUpperCase(),
            style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 1),
          ),
          const SizedBox(height: 12),
          _previewRow(localizations.monthlyEmi, CurrencyFormatter.formatLKR(preview.emi), big: true),
          const SizedBox(height: 8),
          _previewRow(localizations.totalInterest, CurrencyFormatter.formatLKR(preview.totalInterest)),
          const SizedBox(height: 6),
          _previewRow(localizations.totalPayable, CurrencyFormatter.formatLKR(preview.totalPayable)),
        ],
      ),
    );
  }

  Widget _previewRow(String label, String value, {bool big = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: Colors.white70, fontSize: big ? 13 : 12)),
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: big ? 18 : 13,
          ),
        ),
      ],
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    final localizations = AppLocalizations.of(context);
    try {
      final user = Provider.of<UserProvider>(context, listen: false).user!;
      final loan = LoanModel(
        id: const Uuid().v4(),
        lenderName: _lenderController.text.trim(),
        principal: double.parse(_principalController.text),
        annualInterestRate: double.parse(_rateController.text),
        periodMonths: int.parse(_periodController.text),
        startDate: _startDate,
        nextDueDate: _nextDueDate,
        notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
        createdAt: DateTime.now(),
      );
      await Provider.of<LoanProvider>(context, listen: false).addLoan(loan, user.id);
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