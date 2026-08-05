import 'dart:io';

import 'package:dailymeal/ui/pages/mealDetail_page.dart';
import 'package:flutter/material.dart';
import 'package:dailymeal/ui/pages/addMeal_page.dart';
import 'package:dailymeal/helpers/sql_helper.dart';
import 'package:dailymeal/data/models/meal_model.dart'; 

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final DBService _dbService = DBService();
  
  late Future<List<Meal>> _mealsFuture;
  
  bool isDark = false;

  @override
  void initState() {
    super.initState();
    _mealsFuture = _loadMeals();
  }

  Future<List<Meal>> _loadMeals() {
    return _dbService.getMeals();
  }

  void _refresh() {
    setState(() {
      _mealsFuture = _loadMeals();
    });
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData themeData = ThemeData(
      brightness: isDark ? Brightness.dark : Brightness.light,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('DailyMeal'),
        // actions: [
        //   IconButton(
        //     onPressed: () {}, 
        //     icon: const Icon(Icons.person_2_rounded),
        //     tooltip: 'Mi Perfil',
        //   ),
        // ],
      ),
      body: FutureBuilder<List<Meal>>(
        future: _mealsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No hay comidas guardadas aún.'));
          }

          final meals = snapshot.data!;

          return RefreshIndicator(
            onRefresh: () async => _refresh(),
            child: ListView.builder(
              padding: const EdgeInsets.all(8.0),
              itemCount: meals.length,
              itemBuilder: (context, index) {
                final meal = meals[index];
                
                return Card(
                  elevation: 2,
                  color: Colors.white,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      ListTile(
                        // Lógica para mostrar la imagen o el icono por defecto
                        leading: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                          child: (meal.imagePath == null || meal.imagePath!.isEmpty)
                              // Si no hay ruta guardada, muestra el icono
                              ? const Icon(Icons.image, color: Colors.grey)
                              // Si hay ruta, intenta cargar el archivo
                              : ClipRRect(
                                  borderRadius: BorderRadius.circular(8.0),
                                  child: Image.file(
                                    File(meal.imagePath!),
                                    fit: BoxFit.cover,
                                    // Si la imagen existe en BD pero no se puede cargar del disco, muestra el icono
                                    errorBuilder: (context, error, stackTrace) {
                                      return const Icon(Icons.broken_image, color: Colors.grey);
                                    },
                                  ),
                                ),
                        ),
                        title: Text(meal.name),
                        subtitle: Text(meal.date.split('T').first),
                        trailing: Icon(Icons.arrow_forward),
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => MealDetailPage(meal: meal)),
                          );
                        },
                      ),
                      // Row(
                      //   mainAxisAlignment: MainAxisAlignment.end,
                      //   children: <Widget>[
                      //     TextButton(
                      //       child: const Text('VER DETALLES'),
                      //       onPressed: () {
                      //         // Navegar a detalles
                      //       },
                      //     ),
                      //     const SizedBox(width: 8),
                      //   ],
                      // ),
                    ],      
                  )    
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AddMealPage(),
            ),
          );
          
          if (result == true) {
            _refresh();
          }
        },
        tooltip: 'Agregar Comida',
        child: const Icon(Icons.add_rounded),
      ),
    );
  }
}