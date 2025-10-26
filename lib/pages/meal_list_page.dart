import 'dart:io';

import 'package:dailymeal/helpers/sql_helper.dart';
import 'package:dailymeal/models/meal_model.dart';
import 'package:dailymeal/pages/add_meal_page.dart';
import 'package:dailymeal/pages/foodDetailPage.dart';
import 'package:flutter/material.dart';

class MealListPage extends StatefulWidget {
  const MealListPage({super.key});

  @override
  State<MealListPage> createState() => _MealListPageState();
}

class _MealListPageState extends State<MealListPage> {
  final dbHelper = DatabaseHelper();
  List<Mealmodel> meals = [];
  
  @override
  void initState() {
    super.initState();
    _loadMeals();
  }

  Future<void> _loadMeals() async {
    final data = await dbHelper.getFoods();
    
    setState(() => meals = data);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(  
      body: meals.isEmpty
          ? const Center(child: Text('No foods yet. Add one!'))
          : ListView.builder(
              itemCount: meals.length,
              itemBuilder: (context, index) {
                final food = meals[index];
                return Card(
                  margin: const EdgeInsets.all(8),
                  child: ListTile(
                    leading: food.imagePath.isNotEmpty
                    ? Hero(
                        tag: 'foodImage_${food.id}',
                        child: Image.file(
                          File(food.imagePath),
                          width: 50,
                          height: 50,
                          fit: BoxFit.cover,
                        ),
                      )
                    : const Icon(Icons.fastfood),
                    title: Text(food.name),
                    subtitle: Text(food.description),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete),
                      // onPressed: () => _deleteFood(food.id!),
                      onPressed: () {},
                    ),
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => FoodDetailPage(food: food),
                        ),
                      );

                      _loadMeals();
                    },
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const FoodFormPage()),
          );

          await _loadMeals();
        },
        backgroundColor: Colors.green,
        tooltip: 'Agregar Comida',
        child: Icon(Icons.add),
      ),
    );
  }
}