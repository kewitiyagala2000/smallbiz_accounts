import 'dart:math' as math;

class LoanModel {
  final String id;
  final String lenderName;
  final double principal;
  final double annualInterestRate;
  final int periodMonths;
  final DateTime startDate;
  final DateTime nextDueDate; // ⭐ NEW
  final int paidMonths;
  final String? loanType;
  final String? notes;
  final DateTime createdAt;

  LoanModel({
    required this.id,
    required this.lenderName,
    required this.principal,
    required this.annualInterestRate,
    required this.periodMonths,
    required this.startDate,
    required this.nextDueDate, // ⭐ NEW
    this.paidMonths = 0,
    this.loanType,
    this.notes,
    required this.createdAt,
  });

  double get monthlyInterestRate => annualInterestRate / 100 / 12;

  double get emi {
    final r = monthlyInterestRate;
    if (r == 0) return principal / periodMonths;
    final factor = math.pow(1 + r, periodMonths).toDouble();
    return principal * r * factor / (factor - 1);
  }

  double get totalPayable => emi * periodMonths;
  double get totalInterest => totalPayable - principal;
  int get remainingMonths => (periodMonths - paidMonths).clamp(0, periodMonths);
  bool get isCompleted => paidMonths >= periodMonths;
  double get remainingAmount => isCompleted ? 0 : emi * remainingMonths;
  double get progress => periodMonths == 0 ? 0 : (paidMonths / periodMonths).clamp(0.0, 1.0);

  List<Map<String, dynamic>> get schedule {
    final rows = <Map<String, dynamic>>[];
    double balance = principal;
    final r = monthlyInterestRate;
    final emiValue = emi;

    for (int m = 1; m <= periodMonths; m++) {
      final interest = balance * r;
      double principalPortion = emiValue - interest;
      if (principalPortion > balance) principalPortion = balance;
      balance = (balance - principalPortion).clamp(0, double.infinity);
      rows.add({
        'month': m,
        'emi': emiValue,
        'interest': interest,
        'principal': principalPortion,
        'balance': balance,
        'isPaid': m <= paidMonths,
      });
    }
    return rows;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'lenderName': lenderName,
    'principal': principal,
    'annualInterestRate': annualInterestRate,
    'periodMonths': periodMonths,
    'startDate': startDate.toIso8601String(),
    'nextDueDate': nextDueDate.toIso8601String(), // ⭐ NEW
    'paidMonths': paidMonths,
    'loanType': loanType,
    'notes': notes,
    'createdAt': createdAt.toIso8601String(),
  };

  factory LoanModel.fromJson(Map<String, dynamic> json) => LoanModel(
    id: json['id'],
    lenderName: json['lenderName'],
    principal: (json['principal'] as num).toDouble(),
    annualInterestRate: (json['annualInterestRate'] as num).toDouble(),
    periodMonths: (json['periodMonths'] as num).toInt(),
    startDate: DateTime.parse(json['startDate']),
    nextDueDate: json['nextDueDate'] != null
        ? DateTime.parse(json['nextDueDate'])
        : DateTime.parse(json['startDate']).add(const Duration(days: 30)), // Fallback
    paidMonths: (json['paidMonths'] as num?)?.toInt() ?? 0,
    loanType: json['loanType'],
    notes: json['notes'],
    createdAt: DateTime.parse(json['createdAt']),
  );

  LoanModel copyWith({
    String? lenderName,
    double? principal,
    double? annualInterestRate,
    int? periodMonths,
    DateTime? startDate,
    DateTime? nextDueDate, // ⭐ NEW
    int? paidMonths,
    String? loanType,
    String? notes,
  }) => LoanModel(
    id: id,
    lenderName: lenderName ?? this.lenderName,
    principal: principal ?? this.principal,
    annualInterestRate: annualInterestRate ?? this.annualInterestRate,
    periodMonths: periodMonths ?? this.periodMonths,
    startDate: startDate ?? this.startDate,
    nextDueDate: nextDueDate ?? this.nextDueDate, // ⭐ NEW
    paidMonths: paidMonths ?? this.paidMonths,
    loanType: loanType ?? this.loanType,
    notes: notes ?? this.notes,
    createdAt: createdAt,
  );
}