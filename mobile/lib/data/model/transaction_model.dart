class TransactionModel{
  final int id;
  final String iconName;
  final String title;
  final DateTime date;
  final double amount;
  final bool isExpense;
  final int categoryId;

  TransactionModel({
    required this.id,
    required this.iconName,
    required this.title,
    required this.date,
    required this.amount,
    required this.isExpense,
    this.categoryId = 1,
});

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
        id: int.tryParse(json['id'].toString()) ?? 0 ,
        iconName: 'cart',
        title: json['title'],
        date: DateTime.parse(json['date']),
        isExpense: json['expense'] == 1 ? true : false,
        amount: double.tryParse(json['amount'].toString()) ?? 0.00,
        categoryId: int.tryParse(json['category_id']?.toString() ?? '1') ?? 1
    );
  }

  Map<String , dynamic> toJson() {
    return {
      'id': id,
      'iconName': 'cart',
      'title': title,
      'date': date.toIso8601String(),
      'expense': isExpense ? 1 : 0,
      'amount': amount,
      'category_id': categoryId
    };
  }
}
