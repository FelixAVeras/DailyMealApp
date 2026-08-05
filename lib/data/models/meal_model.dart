import 'package:intl/intl.dart';

class Meal {
  final int? id;
  final String? remoteId;
  final String name;
  final String description;
  final String date;
  final String type;
  final String? imagePath;
  final bool isSynced;
  final String? analysis;

  Meal({
    this.id,
    this.remoteId,
    required this.name,
    required this.description,
    required this.date,
    required this.type,
    this.imagePath,
    this.isSynced = false,
    this.analysis
  });
  
  // Recuerda actualizar tu toMap(), fromMap() y copyWith() para incluir remoteId y isSynced.

  DateTime get dateTime => DateTime.tryParse(date) ?? DateTime.now();

  String get formattedDate {
    try {
      final dt = dateTime;
      return DateFormat("EEE, d MMM yyyy · h:mm a", "es").format(dt);
    } catch (_) {
      return date;
    }
  }

  String get formattedTime {
    try {
      return DateFormat("h:mm a", "es").format(dateTime);
    } catch (_) {
      return '';
    }
  }

  String get formattedShortDate {
    try {
      return DateFormat("d MMM yyyy", "es").format(dateTime);
    } catch (_) {
      return '';
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'remoteId': remoteId,
      'name': name,
      'description': description,
      'date': date,
      'type': type,
      'imagePath': imagePath,
      'isSynced': isSynced ? 1 : 0
    };
  }

  factory Meal.fromMap(Map<String, dynamic> map) {
    return Meal(
      id: map['id'],
      remoteId: map['remoteId'],
      name: map['name'],
      description: map['description'],
      date: map['date'],
      type: map['type'],
      imagePath: map['imagePath'],
      isSynced: map['isSynced'] == 1,
    );
  }

  Meal copyWith({
    int?    id,
    String? remoteId,
    String? name,
    String? description,
    String? date,
    String? type,
    String? imagePath,
    bool? isSynced,
    String? analysis
  }) {
    return Meal(
      id: id ?? this.id,
      remoteId: remoteId ?? this.remoteId,
      name: name ?? this.name,
      description: description ?? this.description,
      date: date ?? this.date,
      type: type ?? this.type,
      imagePath: imagePath ?? this.imagePath,
      isSynced: isSynced ?? this.isSynced,
      analysis: analysis ?? this.analysis,
    );
  }
}