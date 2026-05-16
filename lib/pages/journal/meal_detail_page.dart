import 'dart:io';
import 'package:dailymeal/helpers/appColors.dart';
import 'package:dailymeal/helpers/sql_helper.dart';
import 'package:dailymeal/models/meal_model.dart';
import 'package:dailymeal/pages/journal/add_meal_page.dart';
import 'package:flutter/material.dart';

class MealDetailPage extends StatelessWidget {
  final Meal meal;

  const MealDetailPage({super.key, required this.meal});

  // ─── Acciones ─────────────────────────────────────────────────────────────

  Future<void> _edit(BuildContext context) async {
    final bool? changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => AddMealPage(meal: meal)),
    );
    if ((changed == true) && context.mounted) {
      Navigator.pop(context); // Volvemos al Home para que se refresque
    }
  }

  Future<void> _delete(BuildContext context) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title  : const Text('¿Eliminar comida?'),
        content: Text('Se eliminará "${meal.name}" permanentemente.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child    : const Text('Cancelar'),
          ),
          TextButton(
            style    : TextButton.styleFrom(foregroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child    : const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirm == true && meal.id != null) {
      await DBService().deleteMeal(meal.id!);
      if (context.mounted) Navigator.pop(context);
    }
  }

  // ─── UI ───────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final Color typeColor = AppColors.mealTypeColors[meal.type]     ?? AppColors.grey100;
    final Color textColor = AppColors.mealTypeTextColors[meal.type] ?? AppColors.grey700;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // ── SliverAppBar con imagen hero ──────────────────────────────
          SliverAppBar(
            expandedHeight  : 320,
            pinned          : true,
            backgroundColor : AppColors.moss,
            foregroundColor : Colors.white,
            actions         : [
              IconButton(
                icon     : const Icon(Icons.edit_outlined),
                tooltip  : 'Editar',
                onPressed: () => _edit(context),
              ),
              IconButton(
                icon     : const Icon(Icons.delete_outline),
                tooltip  : 'Eliminar',
                onPressed: () => _delete(context),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: meal.imagePath != null
                  ? Image.file(
                      File(meal.imagePath!),
                      fit: BoxFit.cover,
                    )
                  : Container(
                      color: AppColors.tan.withOpacity(0.4),
                      child: const Icon(Icons.restaurant,
                          size: 100, color: Colors.white54),
                    ),
            ),
          ),

          // ── Contenido ─────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child  : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // Nombre
                  Text(
                    meal.name,
                    style: const TextStyle(
                      fontSize   : 28,
                      fontWeight : FontWeight.bold,
                      color      : AppColors.dark,
                      height     : 1.2,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Chip de tipo + fecha
                  Row(
                    children: [
                      Container(
                        padding   : const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color       : typeColor,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Text(
                          meal.type,
                          style: TextStyle(
                            color      : textColor,
                            fontWeight : FontWeight.bold,
                            fontSize   : 13,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Icon(Icons.calendar_today_outlined,
                          size: 15, color: AppColors.grey500),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          meal.formattedDate,
                          style: const TextStyle(
                              fontSize: 13, color: AppColors.grey500),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),

                  // Descripción
                  if (meal.description.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    const Text(
                      'Descripción / Ingredientes',
                      style: TextStyle(
                        fontWeight : FontWeight.bold,
                        fontSize   : 13,
                        color      : AppColors.grey700,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width      : double.infinity,
                      padding    : const EdgeInsets.all(16),
                      decoration : BoxDecoration(
                        color       : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border      : Border.all(color: AppColors.grey300),
                      ),
                      child: Text(
                        meal.description,
                        style: const TextStyle(
                          fontSize  : 16,
                          color     : AppColors.dark,
                          height    : 1.5,
                        ),
                      ),
                    ),
                  ],

                  // Espacio para próxima sección de análisis IA
                  const SizedBox(height: 24),
                  _AnalysisPlaceholder(),

                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Placeholder visual para cuando integremos el análisis con Claude
class _AnalysisPlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width      : double.infinity,
      padding    : const EdgeInsets.all(20),
      decoration : BoxDecoration(
        color       : AppColors.moss.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border      : Border.all(color: AppColors.moss.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Row(
            children: [
              Icon(Icons.auto_awesome, color: AppColors.moss, size: 20),
              SizedBox(width: 8),
              Text(
                'Análisis Nutricional',
                style: TextStyle(
                  fontWeight : FontWeight.bold,
                  color      : AppColors.moss,
                  fontSize   : 15,
                ),
              ),
            ],
          ),
          SizedBox(height: 10),
          Text(
            'Próximamente podrás ver qué nutrientes aporta este plato, si encaja con tus objetivos y qué podrías mejorar.',
            style: TextStyle(color: AppColors.grey700, fontSize: 13, height: 1.5),
          ),
        ],
      ),
    );
  }
}