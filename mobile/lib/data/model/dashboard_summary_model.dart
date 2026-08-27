class DashboardSummaryModel {
  final double totalIncome;
  final double totalExpense;
  final double balance;

  DashboardSummaryModel({
    required this.totalIncome,
    required this.totalExpense,
    required this.balance,
  });

  factory DashboardSummaryModel.fromJson(Map<String, dynamic> json) {
    return DashboardSummaryModel(
      totalIncome: double.tryParse(json['totalIncome'].toString()) ?? 0.0,
      totalExpense: double.tryParse(json['totalExpense'].toString()) ?? 0.0,
      balance: double.tryParse(json['balance'].toString()) ?? 0.0,
    );
  }

  factory DashboardSummaryModel.empty() => DashboardSummaryModel(
        totalIncome: 0,
        totalExpense: 0,
        balance: 0,
      );
}
