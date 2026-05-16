
import 'package:dailymeal/helpers/appColors.dart';
import 'package:dailymeal/helpers/expandableFAB.dart';
import 'package:dailymeal/helpers/sql_helper.dart';
import 'package:dailymeal/models/meal_model.dart';
import 'package:dailymeal/pages/journal/journal_page.dart';
import 'package:dailymeal/pages/recipe/recipePage.dart';
import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final DBService _dbService = DBService();
  // late Future<List<Meal>> _mealsFuture;

  String? _activeFilter;
  int currentPageIndex = 0;

  // static const List<String> _filters = [
  //   'Desayuno', 'Almuerzo', 'Cena', 'Merienda', 'Snack',
  // ];

  @override
  void initState() {
    super.initState();

    // _mealsFuture = _loadMeals();
  }

  Future<List<Meal>> _loadMeals() {
    if (_activeFilter != null) {
      return _dbService.getMealsByType(_activeFilter!);
    }
    return _dbService.getMeals();
  }

  // void _refresh() {
  //   setState(() {
  //     _mealsFuture = _loadMeals();
  //   });
  // }

  static const List<Widget> _pages = <Widget>[
    Text('Index 1: Business'),
    RecipePage(),
    JournalPage(),
    Text('Index 2: School'),
  ];

  // void _onItemTapped(int index) {
  //   setState(() {
  //     currentPageIndex = index;
  //   });
  // }
  bool isDark = false;

  @override
  Widget build(BuildContext context) {
    final ThemeData themeData = ThemeData(
      brightness: isDark ? Brightness.dark : Brightness.light,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('DailyMeal'),
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: AppColors.accent),
              child: Text('Drawer Header'),
            ),
            ListTile(
              leading: Icon(Icons.menu_book_rounded),
              title: const Text('Recetas'),
              onTap: () async {
                Navigator.pop(context);
                      
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => RecipePage()),
                );
              },
              trailing: Icon(Icons.arrow_forward_ios),
            ),
            const Divider(),
            ListTile(
              leading: Icon(Icons.notes_rounded),
              title: const Text('Diario'),
              onTap: () async {
                Navigator.pop(context);
                      
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => JournalPage()),
                );
              },
              trailing: Icon(Icons.arrow_forward_ios),
            ),
            const Divider(),
            ListTile(
              leading: Icon(Icons.person),
              title: const Text('Mi Perfil'),
              onTap: () {},
              trailing: Icon(Icons.arrow_forward_ios),
            ),
            const Divider(),
            ListTile(
              leading: Icon(Icons.category),
              title: const Text('Categorias'),
              onTap: () {},
              trailing: Icon(Icons.arrow_forward_ios),
            ),
            const Divider(),
            ListTile(
              leading: Icon(Icons.settings),
              title: const Text('Ajustes'),
              onTap: () {},
              trailing: Icon(Icons.arrow_forward_ios),
            ),
            const Divider(),
            ListTile(
              leading: Icon(Icons.logout),
              title: const Text('Salir'),
              onTap: () {},
              trailing: Icon(Icons.arrow_forward_ios),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(8.0),
        child: Column(
          children: [
            SizedBox(height: 10.0),
            SearchAnchor(builder: (BuildContext context, SearchController controller) {
              return SearchBar(
                controller: controller,
                elevation: const WidgetStatePropertyAll<double>(2.0),
                hintText: 'Buscar Receta...',
                padding: const WidgetStatePropertyAll<EdgeInsets>(
                  EdgeInsets.symmetric(horizontal: 16.0),
                ),
                onTap: () {
                  controller.openView();
                },
                onChanged: (_) {
                  controller.openView();
                },
                leading: const Icon(Icons.search),
              );
            }, 
            suggestionsBuilder: (BuildContext context, SearchController controller) {
              return List<ListTile>.generate(5, (int index) {
                final String item = 'item $index';
                
                return ListTile(
                  title: Text(item),
                  onTap: () {
                    setState(() {
                      controller.closeView(item);
                    });
                  },
                );
              });  
            }),
          ],
        ),
      ),
      // floatingActionButton: ExpandableFab(
      //   distance: 60.0, 
      //   children: [
      //     ActionButton(
      //       onPressed: () {},
      //       tooltip: 'Agregar Receta',
      //       icon: const Icon(Icons.restaurant_menu),
      //     ),
      //     ActionButton(
      //       onPressed: () {},
      //       tooltip: 'Entrada a Diario',
      //       icon: const Icon(Icons.book),
      //     ),
      //   ]
      // )
    );
  }
}
