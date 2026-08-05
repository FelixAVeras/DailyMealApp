import 'package:dailymeal/data/models/meal_model.dart';
import 'package:dailymeal/data/services/localMealService.dart';
import 'package:dailymeal/data/services/remoteMealService.dart';

class MealRepository {
  final LocalMealService _localService;
  final RemoteMealService _remoteService;

  MealRepository(
    this._localService, 
    this._remoteService,
  );

  Future<List<Meal>> getAllMeals() async {
    return await _localService.getMeals();
  }

  Future<List<Meal>> getMealsByType(String type) async {
    return await _localService.getMealsByType(type);
  }

  Future<void> saveMeal(Meal meal) async {
    Meal mealToSave = meal.copyWith(isSynced: false);
    
    if (mealToSave.id == null) {
      final localId = await _localService.insertMeal(mealToSave);
      mealToSave = mealToSave.copyWith(id: localId);
    } else {
      await _localService.updateMeal(mealToSave);
    }

    _trySyncSingleMeal(mealToSave);
  }

  Future<void> deleteMeal(Meal meal) async {
    if (meal.id != null) {
      await _localService.deleteMeal(meal.id!);
    }
    
    if (meal.remoteId != null) {
      try {
        await _remoteService.deleteMeal(meal.remoteId!);
      } catch (e) {}
    }
  }

  Future<void> _trySyncSingleMeal(Meal meal) async {
    try {
      final remoteId = await _remoteService.upsertMeal(meal);
      
      final syncedMeal = meal.copyWith(
        remoteId: remoteId,
        isSynced: true,
      );
      await _localService.updateMeal(syncedMeal);
    } catch (e) {}
  }

  Future<void> syncPendingMeals() async {
    final unsyncedMeals = await _localService.getUnsyncedMeals();

    for (var meal in unsyncedMeals) {
      await _trySyncSingleMeal(meal);
    }
  }
}