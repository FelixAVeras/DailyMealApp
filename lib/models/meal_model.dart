class Mealmodel {
  final int? id;
  final String name;
  final String description;
  final String datetime;
  final String imagePath;

  Mealmodel({
    this.id,
    required this.name,
    required this.description,
    required this.datetime,
    required this.imagePath,
  });

  factory Mealmodel.fromMap(Map<String, dynamic> map) {
    return Mealmodel(
      id: map['id'],
      name: map['name'],
      description: map['description'],
      datetime: map['datetime'],
      imagePath: map['imagePath'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'datetime': datetime,
      'imagePath': imagePath,
    };
  }
}
