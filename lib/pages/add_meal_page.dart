import 'package:dailymeal/helpers/sql_helper.dart';
import 'package:dailymeal/models/meal_model.dart';
import 'package:flutter/material.dart';

class FoodFormPage extends StatefulWidget {
  final Mealmodel? food;
  const FoodFormPage({this.food});

  @override
  State<FoodFormPage> createState() => _FoodFormPageState();
}

class _FoodFormPageState extends State<FoodFormPage> {
  final _formKey = GlobalKey<FormState>();
  final dbHelper = DatabaseHelper();

  late TextEditingController _nameController;
  late TextEditingController _descController;
  late TextEditingController _imageController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.food?.name ?? '');
    _descController = TextEditingController(text: widget.food?.description ?? '');
    _imageController = TextEditingController(text: widget.food?.imagePath ?? '');
  }

  void _saveFood() async {
    if (_formKey.currentState!.validate()) {
      final entry = Mealmodel(
        id: widget.food?.id,
        name: _nameController.text,
        description: _descController.text,
        datetime: DateTime.now().toIso8601String(),
        imagePath: _imageController.text,
      );

      if (widget.food == null) {
        await dbHelper.insertFood(entry);
      } else {
        await dbHelper.updateFood(entry);
      }

      Navigator.pop(context);
      await dbHelper.getFoods();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.food == null ? 'Agregar Comida' : 'Editar Comida'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Nombre'),
                validator: (v) => v!.isEmpty ? 'Enter a name' : null,
              ),
              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(labelText: 'Descripcion'),
              ),
              TextFormField(
                controller: _imageController,
                decoration: const InputDecoration(labelText: 'Imagen'),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _saveFood,
                child: const Text('Guardar Cambios'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
