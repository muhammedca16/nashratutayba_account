class ProgramModel {
  final String id;
  final String name;
  final String description;

  final double income;
  final double expense;

  const ProgramModel({
    required this.id,
    required this.name,
    required this.description,
    required this.income,
    required this.expense,
  });

  double get balance => income - expense;

  factory ProgramModel.fromMap(
    String id,
    Map<String, dynamic> map,
  ) {
    return ProgramModel(
      id: id,
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      income: (map['income'] ?? 0).toDouble(),
      expense: (map['expense'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'income': income,
      'expense': expense,
    };
  }
}