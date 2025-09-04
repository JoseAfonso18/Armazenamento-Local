class Expense {
  final int? id;
  final String description;
  final double value;
  final DateTime date;

  Expense({
    this.id,
    required this.description,
    required this.value,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'description': description,
      'value': value,
      'date': date.toIso8601String(),
    };
  }

  factory Expense.fromMap(Map<String, dynamic> map) {
    return Expense(
      id: map['id'],
      description: map['description'],
      value: map['value'],
      date: DateTime.parse(map['date']),
    );
  }

  Expense copyWith({
    int? id,
    String? description,
    double? value,
    DateTime? date,
  }) {
    return Expense(
      id: id ?? this.id,
      description: description ?? this.description,
      value: value ?? this.value,
      date: date ?? this.date,
    );
  }
}
