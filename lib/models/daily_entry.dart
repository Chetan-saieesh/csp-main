import 'package:hive/hive.dart';

part 'daily_entry.g.dart';

@HiveType(typeId: 1)
class DailyEntry extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  DateTime date;

  @HiveField(2)
  Map<String, double> quantities; // groceryItemId -> quantity

  @HiveField(3)
  DateTime createdAt;

  @HiveField(4)
  DateTime updatedAt;

  @HiveField(5)
  String? notes;

  DailyEntry({
    required this.id,
    required this.date,
    required this.quantities,
    required this.createdAt,
    required this.updatedAt,
    this.notes,
  });

  factory DailyEntry.create({
    required DateTime date,
    Map<String, double>? quantities,
    String? notes,
  }) {
    final now = DateTime.now();
    return DailyEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      date: date,
      quantities: quantities ?? {},
      createdAt: now,
      updatedAt: now,
      notes: notes,
    );
  }

  DailyEntry copyWith({
    String? id,
    DateTime? date,
    Map<String, double>? quantities,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? notes,
  }) {
    return DailyEntry(
      id: id ?? this.id,
      date: date ?? this.date,
      quantities: quantities ?? this.quantities,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      notes: notes ?? this.notes,
    );
  }

  double getQuantityForItem(String groceryItemId) {
    return quantities[groceryItemId] ?? 0.0;
  }

  void setQuantityForItem(String groceryItemId, double quantity) {
    quantities[groceryItemId] = quantity;
    updatedAt = DateTime.now();
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'quantities': quantities,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'notes': notes,
    };
  }

  factory DailyEntry.fromJson(Map<String, dynamic> json) {
    return DailyEntry(
      id: json['id'],
      date: DateTime.parse(json['date']),
      quantities: Map<String, double>.from(json['quantities'] ?? {}),
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      notes: json['notes'],
    );
  }

  @override
  String toString() {
    return 'DailyEntry(id: $id, date: $date, quantities: $quantities)';
  }
}
