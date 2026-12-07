import 'package:flutter/material.dart';
import '../models/loan_model.dart';
import '../services/sqlite_service.dart';

class LoanProvider with ChangeNotifier {
  List<LoanModel> _loans = [];
  bool _isLoading = false;
  final SqliteService _sqlite = SqliteService();

  List<LoanModel> get loans => _loans;
  bool get isLoading => _isLoading;

  List<LoanModel> get activeLoans => _loans.where((l) => !l.isCompleted).toList();
  List<LoanModel> get completedLoans => _loans.where((l) => l.isCompleted).toList();

  double get totalOutstanding =>
      activeLoans.fold(0.0, (sum, l) => sum + l.remainingAmount);

  double get totalMonthlyEmi =>
      activeLoans.fold(0.0, (sum, l) => sum + l.emi);

  Future<void> loadLoans(String userId) async {
    _isLoading = true;
    notifyListeners();
    try {
      _loans = await _sqlite.getLoans(userId);
    } catch (e) {
      debugPrint('Error loading loans: $e');
      _loans = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addLoan(LoanModel loan, String userId) async {
    await _sqlite.insertLoan(loan, userId);
    await loadLoans(userId);
  }

  Future<void> updateLoan(LoanModel loan) async {
    await _sqlite.updateLoan(loan);
    final userId = await _sqlite.getLoanUserId(loan.id);
    if (userId != null) await loadLoans(userId);
    else {
      _loans = _loans.map((l) => l.id == loan.id ? loan : l).toList();
      notifyListeners();
    }
  }

  Future<void> deleteLoan(String id) async {
    await _sqlite.deleteLoan(id);
    _loans = _loans.where((l) => l.id != id).toList();
    notifyListeners();
  }

  Future<void> recordPayment(String loanId) async {
    final loan = _loans.firstWhere((l) => l.id == loanId);
    if (loan.isCompleted) return;

    // Advance by 1 month
    final newDueDate = DateTime(
        loan.nextDueDate.year,
        loan.nextDueDate.month + 1,
        loan.nextDueDate.day
    );

    await updateLoan(loan.copyWith(
      paidMonths: loan.paidMonths + 1,
      nextDueDate: newDueDate, // ⭐ NEW
    ));
  }

  void clear() {
    _loans = [];
    notifyListeners();
  }
}