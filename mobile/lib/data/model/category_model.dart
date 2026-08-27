class CategoryModel {
  final int id;
  final String name;
  final String iconName;
  final bool isExpense;

  CategoryModel({
    required this.id,
    required this.name,
    required this.iconName,
    required this.isExpense,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      name: json['name']?.toString() ?? 'Other',
      iconName: json['iconName']?.toString() ?? 'category',
      isExpense: json['isExpense'] == 1 || json['isExpense'] == true,
    );
  }
}
