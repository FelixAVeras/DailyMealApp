import 'dart:io';
import 'package:dailymeal/data/repositories/mealRepository.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../data/models/meal_model.dart';

class AddMealViewModel extends ChangeNotifier {
  final MealRepository _repository;
  final ImagePicker _picker = ImagePicker();

  AddMealViewModel(this._repository);

  // ─── Estado ───
  File? _image;
  bool _isSaving = false;
  String _selectedType = 'Almuerzo'; // Valor por defecto

  // ─── Getters ───
  File? get image => _image;
  bool get isSaving => _isSaving;
  String get selectedType => _selectedType;

  // ─── Inicialización (Para modo edición) ───
  void initForEditing(Meal meal) {
    _selectedType = meal.type;
    if (meal.imagePath != null) {
      _image = File(meal.imagePath!);
    }
    // No llamamos a notifyListeners() aquí porque esto se hace antes de que la vista se dibuje
  }

  // ─── Acciones de UI ───
  void setMealType(String type) {
    _selectedType = type;
    notifyListeners();
  }

  void removeImage() {
    _image = null;
    notifyListeners();
  }

  Future<void> pickImage(ImageSource source) async {
    final XFile? picked = await _picker.pickImage(
      source: source,
      imageQuality: 85, // Mantenemos tu compresión
      maxWidth: 1200,
    );

    if (picked != null) {
      _image = File(picked.path);
      notifyListeners();
    }
  }

  // ─── Lógica de Guardado ───
  /// Retorna true si guardó con éxito, lanza un error si falla.
  Future<bool> saveMeal({
    Meal? existingMeal,
    required String name,
    required String description,
  }) async {
    _isSaving = true;
    notifyListeners();

    try {
      final mealToSave = Meal(
        id: existingMeal?.id,
        remoteId: existingMeal?.remoteId, // Importante para no perder el ID de Supabase si estamos editando
        name: name,
        description: description,
        date: existingMeal?.date ?? DateTime.now().toIso8601String(),
        type: _selectedType,
        imagePath: _image?.path,
        isSynced: existingMeal?.isSynced ?? false,
      );

      // El repositorio se encarga de saber si es un insert o un update
      await _repository.saveMeal(mealToSave);
      return true;

    } catch (e) {
      throw Exception('Error al guardar la comida: $e');
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}