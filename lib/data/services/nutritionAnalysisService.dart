import 'package:dailymeal/data/models/meal_model.dart';
import 'package:dailymeal/data/models/userProfileData.dart';

class NutritionAnalysisService {
  Future<String> analyzeMeal(Meal meal, UserProfileData profile) async {
    final prompt = '''
      Analiza si esta comida es saludable para un usuario con un IMC de ${profile.imc.toStringAsFixed(1)}.
      Comida: ${meal.name}
      Descripción: ${meal.description}
      Tipo: ${meal.type}
      Hora: ${meal.formattedTime}
      
      Responde brevemente: ¿Es saludable? ¿Por qué? ¿Alguna sugerencia?
    ''';

    await Future.delayed(const Duration(seconds: 2));
    
    return "Esta comida parece balanceada para tu IMC, pero intenta reducir la porción de carbohidratos en la cena.";
  }
}