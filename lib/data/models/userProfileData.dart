class UserProfileData {
  final double weight;
  final double height;
  final int age;
  
  UserProfileData({required this.weight, required this.height, required this.age});

  double get imc {
    final heightInMeters = height / 100;
    
    return weight / (heightInMeters * heightInMeters);
  }
}