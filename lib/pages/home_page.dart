import 'dart:io';
import 'package:dailymeal/helpers/appColors.dart';
import 'package:dailymeal/helpers/sql_helper.dart';
import 'package:dailymeal/models/meal_model.dart';
import 'package:dailymeal/pages/add_meal_page.dart';
import 'package:dailymeal/pages/meal_detail_page.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final DBService _dbService = DBService();

  // Future almacenado correctamente — se reemplaza en _refresh()
  late Future<List<Meal>> _mealsFuture;

  // Filtro activo (null = todos)
  String? _activeFilter;

  static const List<String> _filters = [
    'Desayuno', 'Almuerzo', 'Cena', 'Merienda', 'Snack',
  ];

  @override
  void initState() {
    super.initState();
    _mealsFuture = _loadMeals();
  }

  Future<List<Meal>> _loadMeals() {
    if (_activeFilter != null) {
      return _dbService.getMealsByType(_activeFilter!);
    }
    return _dbService.getMeals();
  }

  void _refresh() {
    setState(() {
      _mealsFuture = _loadMeals();
    });
  }

  void _setFilter(String? filter) {
    setState(() {
      _activeFilter  = filter;
      _mealsFuture   = _loadMeals();
    });
  }

  // ─── Navegación ───────────────────────────────────────────────────────────

  Future<void> _goToAdd() async {
    final bool? changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const AddMealPage()),
    );
    if (changed == true) _refresh();
  }

  Future<void> _goToDetail(Meal meal) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => MealDetailPage(meal: meal)),
    );
    _refresh();
  }

  // ─── UI ───────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title           : const Text('DailyMeal',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
        backgroundColor : AppColors.moss,
        foregroundColor : Colors.white,
        elevation       : 0,
        bottom          : PreferredSize(
          preferredSize : const Size.fromHeight(56),
          child         : _FilterBar(
            filters      : _filters,
            activeFilter : _activeFilter,
            onFilter     : _setFilter,
          ),
        ),
      ),
      body: FutureBuilder<List<Meal>>(
        future : _mealsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.brown),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 64, color: AppColors.error),
                    const SizedBox(height: 16),
                    Text('Algo salió mal:\n${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.error)),
                  ],
                ),
              ),
            );
          }

          final meals = snapshot.data ?? [];

          if (meals.isEmpty) return _EmptyState(onAdd: _goToAdd);

          return _MealList(meals: meals, onTap: _goToDetail);
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor : AppColors.brown,
        foregroundColor : Colors.white,
        icon            : const Icon(Icons.add),
        label           : const Text('Registrar', style: TextStyle(fontWeight: FontWeight.bold)),
        onPressed       : _goToAdd,
      ),
    );
  }
}

// ─── Filter Bar ───────────────────────────────────────────────────────────────

class _FilterBar extends StatelessWidget {
  final List<String>     filters;
  final String?          activeFilter;
  final ValueChanged<String?> onFilter;

  const _FilterBar({
    required this.filters,
    required this.activeFilter,
    required this.onFilter,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color  : AppColors.moss,
      height : 56,
      child  : ListView(
        scrollDirection : Axis.horizontal,
        padding         : const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        children        : [
          // Chip "Todos"
          _FilterChip(
            label    : 'Todos',
            selected : activeFilter == null,
            onTap    : () => onFilter(null),
          ),
          const SizedBox(width: 8),
          ...filters.map((f) => Padding(
            padding: const EdgeInsets.only(right: 8),
            child: _FilterChip(
              label    : f,
              selected : activeFilter == f,
              onTap    : () => onFilter(activeFilter == f ? null : f),
            ),
          )),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String       label;
  final bool         selected;
  final VoidCallback onTap;

  const _FilterChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration   : const Duration(milliseconds: 180),
        padding    : const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration : BoxDecoration(
          color       : selected ? Colors.white : Colors.white24,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color      : selected ? AppColors.moss : Colors.white,
            fontWeight : FontWeight.w600,
            fontSize   : 13,
          ),
        ),
      ),
    );
  }
}

// ─── Meal List ────────────────────────────────────────────────────────────────

class _MealList extends StatelessWidget {
  final List<Meal>                      meals;
  final Future<void> Function(Meal meal) onTap;

  const _MealList({required this.meals, required this.onTap});

  @override
  Widget build(BuildContext context) {
    // Agrupa por fecha corta para mostrar separadores de día
    final Map<String, List<Meal>> grouped = {};
    for (final meal in meals) {
      final key = meal.formattedShortDate;
      grouped.putIfAbsent(key, () => []).add(meal);
    }

    final keys = grouped.keys.toList();

    return ListView.builder(
      padding    : const EdgeInsets.fromLTRB(16, 16, 16, 100),
      itemCount  : keys.length,
      itemBuilder: (ctx, i) {
        final dateKey = keys[i];
        final dayMeals = grouped[dateKey]!;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Separador de día ─────────────────────────────────────────
            Padding(
              padding: EdgeInsets.only(bottom: 8, top: i == 0 ? 0 : 16),
              child  : Row(
                children: [
                  Container(
                    width: 4, height: 16,
                    decoration: BoxDecoration(
                      color        : AppColors.brown,
                      borderRadius : BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _friendlyDate(dateKey),
                    style: const TextStyle(
                      fontWeight : FontWeight.bold,
                      fontSize   : 14,
                      color      : AppColors.grey700,
                    ),
                  ),
                ],
              ),
            ),
            // ── Cards del día ─────────────────────────────────────────────
            ...dayMeals.map((meal) => _MealCard(meal: meal, onTap: () => onTap(meal))),
          ],
        );
      },
    );
  }

  String _friendlyDate(String dateStr) {
    try {
      final dt    = DateFormat("d MMM yyyy", "es").parse(dateStr);
      final today = DateTime.now();
      final yesterday = today.subtract(const Duration(days: 1));

      if (_sameDay(dt, today))     return 'Hoy';
      if (_sameDay(dt, yesterday)) return 'Ayer';
      return dateStr;
    } catch (_) {
      return dateStr;
    }
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

// ─── Meal Card ────────────────────────────────────────────────────────────────

class _MealCard extends StatelessWidget {
  final Meal         meal;
  final VoidCallback onTap;

  const _MealCard({required this.meal, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final Color typeColor = AppColors.mealTypeColors[meal.type]     ?? AppColors.grey100;
    final Color textColor = AppColors.mealTypeTextColors[meal.type] ?? AppColors.grey700;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color        : Colors.white,
        borderRadius : BorderRadius.circular(14),
        elevation    : 1,
        shadowColor  : Colors.black12,
        child: InkWell(
          borderRadius : BorderRadius.circular(14),
          onTap        : onTap,
          child        : Padding(
            padding: const EdgeInsets.all(12),
            child  : Row(
              children: [
                // Foto o placeholder
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: meal.imagePath != null
                      ? Image.file(
                          File(meal.imagePath!),
                          width: 68, height: 68,
                          fit  : BoxFit.cover,
                        )
                      : Container(
                          width : 68, height: 68,
                          color : AppColors.tan.withOpacity(0.3),
                          child : const Icon(Icons.restaurant,
                              color: AppColors.tan, size: 30),
                        ),
                ),
                const SizedBox(width: 14),
                // Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        meal.name,
                        style: const TextStyle(
                          fontWeight : FontWeight.bold,
                          fontSize   : 16,
                          color      : AppColors.dark,
                        ),
                        maxLines  : 1,
                        overflow  : TextOverflow.ellipsis,
                      ),
                      if (meal.description.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          meal.description,
                          style   : const TextStyle(
                              fontSize: 13, color: AppColors.grey500),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          // Chip tipo comida
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color        : typeColor,
                              borderRadius : BorderRadius.circular(20),
                            ),
                            child: Text(meal.type,
                              style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: textColor)),
                          ),
                          const SizedBox(width: 8),
                          // Hora
                          Icon(Icons.access_time,
                              size: 12, color: AppColors.grey500),
                          const SizedBox(width: 3),
                          Text(meal.formattedTime,
                            style: const TextStyle(
                                fontSize: 12, color: AppColors.grey500)),
                        ],
                      )
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppColors.grey300),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Empty State ──────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyState({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child  : Column(
          mainAxisSize: MainAxisSize.min,
          children    : [
            const Icon(Icons.no_food, size: 80, color: AppColors.tan),
            const SizedBox(height: 20),
            const Text(
              'Tu diario está vacío',
              style: TextStyle(
                  fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.dark),
            ),
            const SizedBox(height: 10),
            const Text(
              '¡Registra tu primera comida\ny empieza a llevar tu diario!',
              textAlign: TextAlign.center,
              style    : TextStyle(fontSize: 15, color: AppColors.grey500),
            ),
            const SizedBox(height: 28),
            ElevatedButton.icon(
              style  : ElevatedButton.styleFrom(
                backgroundColor : AppColors.brown,
                foregroundColor : Colors.white,
                padding         : const EdgeInsets.symmetric(
                    horizontal: 24, vertical: 14),
                shape           : RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30)),
              ),
              icon   : const Icon(Icons.add),
              label  : const Text('Añadir primera comida',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              onPressed: onAdd,
            ),
          ],
        ),
      ),
    );
  }
}