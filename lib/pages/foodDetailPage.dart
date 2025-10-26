import 'dart:io';
import 'package:dailymeal/models/meal_model.dart';
import 'package:dailymeal/pages/add_meal_page.dart';
import 'package:flutter/material.dart';

class FoodDetailPage extends StatelessWidget {
  final Mealmodel food;

  const FoodDetailPage({super.key, required this.food});

  @override
  Widget build(BuildContext context) {
    final date = DateTime.tryParse(food.datetime);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle de la Comida'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => FoodFormPage(food: food)),
              );
              Navigator.pop(context, true); // Volver con “true” para refrescar lista
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 🔹 Imagen principal
            food.imagePath.isNotEmpty && File(food.imagePath).existsSync()
            ? Hero(
                tag: 'foodImage_${food.id}',
                child: Image.file(
                  File(food.imagePath),
                  height: 250,
                  fit: BoxFit.cover,
                ),
              )
            : Container(
                height: 250,
                color: Colors.grey[300],
                child: const Center(
                  child: Icon(Icons.fastfood, size: 80, color: Colors.grey),
                ),
              ),
            const SizedBox(height: 16),

            // 🔹 Información
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    food.name,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    date != null
                        ? 'Date: ${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}'
                        : 'Date: Unknown',
                    style: const TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    food.description.isNotEmpty
                        ? food.description
                        : 'No description available.',
                    style: const TextStyle(fontSize: 16, height: 1.4),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
