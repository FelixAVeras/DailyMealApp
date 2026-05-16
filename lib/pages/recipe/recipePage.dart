import 'package:dailymeal/helpers/appColors.dart';
import 'package:dailymeal/helpers/sql_helper.dart';
import 'package:flutter/material.dart';

class RecipePage extends StatefulWidget {
  const RecipePage({super.key});

  @override
  State<RecipePage> createState() => _RecipePageState();
}

class _RecipePageState extends State<RecipePage> {
  final DBService _dbService = DBService();

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      // Usamos NestedScrollView para unir el scroll del AppBar con la lista de tarjetas
      body: NestedScrollView(
        headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
          return <Widget>[
            SliverAppBar(
              expandedHeight: 150.0, // Altura del AppBar cuando está estirado
              floating: false,
              pinned: true,          // Mantiene la barra superior fija al hacer scroll
              backgroundColor: AppColors.brown, // Tu color personalizado
              foregroundColor: Colors.white,
              
              // Título "Recetas" que se desvanece/encoge al subir
              flexibleSpace: const FlexibleSpaceBar(
                titlePadding: EdgeInsetsDirectional.only(start: 56.0, bottom: 66.0),
                title: Text(
                  'Recetas',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 22,
                    color: Colors.white,
                  ),
                ),
              ),

              // El SearchBar se ancla en el 'bottom'. Al hacer scroll total, ocupa el lugar del título.
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(60.0),
                child: Padding(
                  padding: const EdgeInsets.only(left: 16.0, right: 16.0, bottom: 12.0),
                  child: Container(
                    height: 45,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const TextField(
                      style: TextStyle(color: Colors.black87),
                      decoration: InputDecoration(
                        hintText: 'Buscar receta...',
                        hintStyle: TextStyle(color: Colors.grey),
                        prefixIcon: Icon(Icons.search, color: Colors.grey),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ];
        },
        
        // El contenido original de tus tarjetas va aquí en el body
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(8),
          child: Column(
            children: [
              Card(
                elevation: 2,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const ListTile(
                      title: Text('Pan Tostado con Piña'),
                      subtitle: Text(''),
                      isThreeLine: false,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: <Widget>[
                        TextButton(
                          child: const Text('DETALLES'),
                          onPressed: () {},
                        ),
                        const SizedBox(width: 8),
                      ],
                    ),
                  ],
                ),
              ),
              Card(
                elevation: 2,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const ListTile(
                      title: Text('Batata Con Pollo'),
                      subtitle: Text('Saludable almuerzo de batatas con pechuga de pollo'),
                      isThreeLine: true,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: <Widget>[
                        TextButton(
                          child: const Text('DETALLES'),
                          onPressed: () {},
                        ),
                        const SizedBox(width: 8),
                      ],
                    ),
                  ],
                ),
              ),
              Card(
                elevation: 2,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const ListTile(
                      title: Text('Batata Con Pollo'),
                      subtitle: Text('Saludable almuerzo de batatas con pechuga de pollo'),
                      isThreeLine: true,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: <Widget>[
                        TextButton(
                          child: const Text('DETALLES'),
                          onPressed: () {},
                        ),
                        const SizedBox(width: 8),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      
      // Mantenemos tu FAB con el heroTag para que no choque con el de la HomePage
      floatingActionButton: FloatingActionButton(
        heroTag: 'fab_recipe_page', 
        backgroundColor: AppColors.brown,
        foregroundColor: Colors.white,
        elevation: 2,
        tooltip: 'Nueva Receta',
        child: const Icon(Icons.add),
        onPressed: () {},
      ),
    );
  }
}