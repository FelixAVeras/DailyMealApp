import 'package:intl/intl.dart';

class Meal {
  final int? id;
  final String name;
  final String description;
  final String date;      // Guardado en ISO 8601: '2025-03-09T14:32:00'
  final String type;
  final String? imagePath;

  Meal({
    this.id,
    required this.name,
    required this.description,
    required this.date,
    required this.type,
    this.imagePath,
  });

  // ─── Helpers de fecha ─────────────────────────────────────────────────────

  /// Fecha parseada como DateTime
  DateTime get dateTime => DateTime.tryParse(date) ?? DateTime.now();

  /// Formato legible para mostrar en UI: "Lun, 9 Mar 2025 · 2:32 PM"
  String get formattedDate {
    try {
      final dt = dateTime;
      return DateFormat("EEE, d MMM yyyy · h:mm a", "es").format(dt);
    } catch (_) {
      return date;
    }
  }

  /// Solo la hora: "2:32 PM"
  String get formattedTime {
    try {
      return DateFormat("h:mm a", "es").format(dateTime);
    } catch (_) {
      return '';
    }
  }

  /// Solo la fecha corta: "9 Mar 2025"
  String get formattedShortDate {
    try {
      return DateFormat("d MMM yyyy", "es").format(dateTime);
    } catch (_) {
      return '';
    }
  }

  // ─── Serialización ────────────────────────────────────────────────────────

  Map<String, dynamic> toMap() {
    return {
      'id'          : id,
      'name'        : name,
      'description' : description,
      'date'        : date,
      'type'        : type,
      'imagePath'   : imagePath,
    };
  }

  factory Meal.fromMap(Map<String, dynamic> map) {
    return Meal(
      id          : map['id'],
      name        : map['name'],
      description : map['description'],
      date        : map['date'],
      type        : map['type'],
      imagePath   : map['imagePath'],
    );
  }

  /// Crea una copia con campos modificados
  Meal copyWith({
    int?    id,
    String? name,
    String? description,
    String? date,
    String? type,
    String? imagePath,
  }) {
    return Meal(
      id          : id          ?? this.id,
      name        : name        ?? this.name,
      description : description ?? this.description,
      date        : date        ?? this.date,
      type        : type        ?? this.type,
      imagePath   : imagePath   ?? this.imagePath,
    );
  }
}