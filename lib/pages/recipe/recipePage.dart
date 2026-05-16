import 'package:dailymeal/helpers/appColors.dart';
import 'package:dailymeal/helpers/sql_helper.dart';
import 'package:dailymeal/models/recipeModel.dart';
import 'package:dailymeal/pages/recipe/addRecipePage.dart';
import 'package:dailymeal/pages/recipe/mockRecipe.dart';
import 'package:dailymeal/pages/recipe/recipeCard.dart';
import 'package:dailymeal/pages/recipe/recipeDetails_page.dart';
import 'package:flutter/material.dart';

class RecipePage extends StatefulWidget {
  const RecipePage({super.key});

  @override
  State<RecipePage> createState() => _RecipePageState();
}

class _RecipePageState extends State<RecipePage> {
  final DBService _dbService = DBService();
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  final List<Recipe> _recipes = mockRecipes;

  @override
  void initState() {
    super.initState();
    
    _searchController.addListener(() {
      setState(() => _searchQuery = _searchController.text);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            pinned: true,
            backgroundColor: AppColors.moss,
            surfaceTintColor: AppColors.background,
            title: const Text(
              'Recetas',
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
            actions: [
              IconButton(
                onPressed: () {},
                icon: Icon(Icons.search_rounded),
                tooltip: 'Buscar Receta',
              ),
              IconButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddRecipePage())),
                icon: Icon(Icons.add_rounded),
                tooltip: 'Agregar Receta',
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                  hintText: 'Buscar recetas...',
                  hintStyle: TextStyle(color: Colors.grey.shade500),
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () => _searchController.clear(),
                        )
                      : null,
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: AppColors.brown,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            // sliver: SliverList(
            //   delegate: SliverChildBuilderDelegate(
            //     (context, index) => const SizedBox.shrink(),
            //     childCount: 0,
            //   ),
            // ),
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.68, // ajusta según tu contenido
              ),
              itemCount: _recipes.length,
              itemBuilder: (context, index) => RecipeCard(
                recipe: _recipes[index],
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => RecipeDetailPage(recipe: _recipes[index]),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),

      // floatingActionButton: FloatingActionButton(
      //   heroTag: 'fab_recipe_page',
      //   backgroundColor: AppColors.brown,
      //   foregroundColor: Colors.white,
      //   elevation: 2,
      //   tooltip: 'Nueva Receta',
      //   child: const Icon(Icons.add),
      //   onPressed: () {},
      // ),
    );
  }
}