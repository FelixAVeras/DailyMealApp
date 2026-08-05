import 'package:dailymeal/data/repositories/mealRepository.dart';
import 'package:flutter/material.dart';
import '../../../data/models/meal_model.dart';

class JournalViewModel extends ChangeNotifier {
  final MealRepository _repository;

  JournalViewModel(this._repository);

  // ─── Estado de la pantalla ───
  List<Meal> _meals = [];
  bool _isLoading = false;
  String? _activeFilter;
  String? _errorMessage;

  // ─── Getters para que la Vista los lea ───
  List<Meal> get meals => _meals;
  bool get isLoading => _isLoading;
  String? get activeFilter => _activeFilter;
  String? get errorMessage => _errorMessage;

  // ─── Acciones (Eventos que dispara el usuario) ───

  /// Carga inicial o recarga de la lista
  Future<void> loadMeals() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners(); // Avisamos a la vista que ponga el "Cargando..."

    try {
      if (_activeFilter != null) {
        _meals = await _repository.getMealsByType(_activeFilter!);
      } else {
        _meals = await _repository.getAllMeals();
      }
    } catch (e) {
      _errorMessage = "Ocurrió un error al cargar tus comidas.";
    } finally {
      _isLoading = false;
      notifyListeners(); // Avisamos a la vista que ya tenemos los datos
    }
  }

  /// Cambia el filtro actual y recarga los datos
  void setFilter(String? filter) {
    _activeFilter = filter;
    loadMeals(); 
  }

  /// Elimina una comida y actualiza la lista
  Future<void> deleteMeal(Meal meal) async {
    await _repository.deleteMeal(meal);
    await loadMeals();
  }
}