// ignore_for_file: avoid_print

import 'package:dailymeal/helpers/appColors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:dailymeal/data/models/meal_model.dart';
import 'package:dailymeal/helpers/sql_helper.dart';
import 'package:dailymeal/ui/pages/journal/add_meal_page.dart';
import 'package:dailymeal/ui/pages/login_page.dart';
import 'package:dailymeal/ui/pages/journal/meal_detail_page.dart';

import 'package:sqflite_common_ffi/sqflite_ffi.dart';

// ─── Helper: envuelve un widget en MaterialApp con locale español ─────────────
Widget _wrap(Widget child) {
  return MaterialApp(
    locale: const Locale('es'),
    supportedLocales: const [Locale('es'), Locale('en')],
    localizationsDelegates: const [
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: child,
  );
}

// ─── Helper: crea una Meal de prueba ─────────────────────────────────────────
Meal _fakeMeal({
  int id          = 1,
  String name     = 'Arroz con pollo',
  String desc     = 'Arroz blanco, pollo a la plancha',
  String type     = 'Almuerzo',
  String? imgPath,
}) {
  return Meal(
    id          : id,
    name        : name,
    description : desc,
    date        : DateTime(2025, 3, 9, 13, 30).toIso8601String(),
    type        : type,
    imagePath   : imgPath,
  );
}

// ═════════════════════════════════════════════════════════════════════════════
void main() async {
  // Inicializar sqflite para tests en desktop/CI (sin Android/iOS)
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  // Inicializar locale español (requerido por meal_model.formattedDate)
  await initializeDateFormatting('es', null);

  // ── 1. Meal Model ──────────────────────────────────────────────────────────
  group('Meal Model', () {
    test('toMap() incluye todos los campos', () {
      final meal = _fakeMeal();
      final map  = meal.toMap();

      expect(map['id'],          1);
      expect(map['name'],        'Arroz con pollo');
      expect(map['description'], 'Arroz blanco, pollo a la plancha');
      expect(map['type'],        'Almuerzo');
      expect(map['imagePath'],   isNull);
    });

    test('fromMap() reconstruye el objeto correctamente', () {
      final original = _fakeMeal(imgPath: '/fake/path.jpg');
      final restored = Meal.fromMap(original.toMap());

      expect(restored.id,          original.id);
      expect(restored.name,        original.name);
      expect(restored.description, original.description);
      expect(restored.type,        original.type);
      expect(restored.date,        original.date);
      expect(restored.imagePath,   original.imagePath);
    });

    test('copyWith() solo modifica los campos indicados', () {
      final original = _fakeMeal();
      final copy     = original.copyWith(name: 'Pasta', type: 'Cena');

      expect(copy.name,        'Pasta');
      expect(copy.type,        'Cena');
      expect(copy.description, original.description); // sin cambio
      expect(copy.id,          original.id);          // sin cambio
    });

    test('formattedDate devuelve un string no vacío', () {
      final meal = _fakeMeal();
      expect(meal.formattedDate.isNotEmpty, isTrue);
    });

    test('formattedTime devuelve un string no vacío', () {
      final meal = _fakeMeal();
      expect(meal.formattedTime.isNotEmpty, isTrue);
    });

    test('formattedShortDate devuelve un string no vacío', () {
      final meal = _fakeMeal();
      expect(meal.formattedShortDate.isNotEmpty, isTrue);
    });

    test('dateTime parsea la fecha ISO correctamente', () {
      final meal = _fakeMeal();
      expect(meal.dateTime.year,  2025);
      expect(meal.dateTime.month, 3);
      expect(meal.dateTime.day,   9);
    });

    test('imagePath puede ser null', () {
      final meal = _fakeMeal();
      expect(meal.imagePath, isNull);
    });

    test('imagePath se guarda cuando se provee', () {
      final meal = _fakeMeal(imgPath: '/storage/img.jpg');
      expect(meal.imagePath, '/storage/img.jpg');
    });
  });

  // ── 2. DBService (SQLite en memoria vía FFI) ───────────────────────────────
  group('DBService (SQLite FFI)', () {
    late DBService db;

    setUp(() async {
      // Forzamos una nueva instancia de BD en memoria para cada test
      db = DBService.testInstance();
    });

    tearDown(() async {
      await db.closeForTest();
    });

    test('insertMeal() devuelve un ID mayor que 0', () async {
      final id = await db.insertMeal(_fakeMeal(id: 0)); // 0 = auto
      expect(id, greaterThan(0));
    });

    test('getMeals() retorna la comida recién insertada', () async {
      await db.insertMeal(_fakeMeal(id: 0, name: 'Tostadas'));
      final meals = await db.getMeals();

      expect(meals, isNotEmpty);
      expect(meals.first.name, 'Tostadas');
    });

    test('getMeals() ordena por fecha descendente', () async {
      await db.insertMeal(Meal(
        name: 'Desayuno', description: '', type: 'Desayuno',
        date: DateTime(2025, 3, 8).toIso8601String(),
      ));
      await db.insertMeal(Meal(
        name: 'Cena', description: '', type: 'Cena',
        date: DateTime(2025, 3, 9).toIso8601String(),
      ));

      final meals = await db.getMeals();
      expect(meals.first.name, 'Cena');   // más reciente primero
      expect(meals.last.name,  'Desayuno');
    });

    test('getMealsByType() filtra correctamente', () async {
      await db.insertMeal(_fakeMeal(id: 0, name: 'Huevos',  type: 'Desayuno'));
      await db.insertMeal(_fakeMeal(id: 0, name: 'Ensalada', type: 'Almuerzo'));

      final desayunos = await db.getMealsByType('Desayuno');
      expect(desayunos.length, 1);
      expect(desayunos.first.name, 'Huevos');
    });

    test('getMealsByDate() filtra por fecha correctamente', () async {
      await db.insertMeal(Meal(
        name: 'Hoy',   description: '', type: 'Almuerzo',
        date: DateTime(2025, 3, 9, 12).toIso8601String(),
      ));
      await db.insertMeal(Meal(
        name: 'Ayer',  description: '', type: 'Cena',
        date: DateTime(2025, 3, 8, 20).toIso8601String(),
      ));

      final hoy = await db.getMealsByDate('2025-03-09');
      expect(hoy.length, 1);
      expect(hoy.first.name, 'Hoy');
    });

    test('getRecentMeals() respeta el límite', () async {
      for (int i = 0; i < 5; i++) {
        await db.insertMeal(Meal(
          name: 'Comida $i', description: '', type: 'Almuerzo',
          date: DateTime(2025, 3, i + 1).toIso8601String(),
        ));
      }
      final recent = await db.getRecentMeals(limit: 3);
      expect(recent.length, 3);
    });

    test('updateMeal() modifica el nombre correctamente', () async {
      final id = await db.insertMeal(_fakeMeal(id: 0, name: 'Original'));
      final meals = await db.getMeals();
      final inserted = meals.firstWhere((m) => m.id == id);

      await db.updateMeal(inserted.copyWith(name: 'Actualizado'));

      final updated = await db.getMeals();
      expect(updated.firstWhere((m) => m.id == id).name, 'Actualizado');
    });

    test('deleteMeal() elimina la comida de la BD', () async {
      final id = await db.insertMeal(_fakeMeal(id: 0));
      await db.deleteMeal(id);

      final meals = await db.getMeals();
      expect(meals.where((m) => m.id == id), isEmpty);
    });

    test('getMealCountByType() cuenta correctamente', () async {
      final today = DateTime.now();
      await db.insertMeal(Meal(
        name: 'A', description: '', type: 'Desayuno', date: today.toIso8601String()));
      await db.insertMeal(Meal(
        name: 'B', description: '', type: 'Desayuno', date: today.toIso8601String()));
      await db.insertMeal(Meal(
        name: 'C', description: '', type: 'Cena',     date: today.toIso8601String()));

      final counts = await db.getMealCountByType(days: 7);
      expect(counts['Desayuno'], 2);
      expect(counts['Cena'],     1);
    });
  });

  // ── 3. AppColors ──────────────────────────────────────────────────────────
  group('AppColors', () {
    test('mealTypeColors cubre los 5 tipos', () {
      const types = ['Desayuno', 'Almuerzo', 'Cena', 'Merienda', 'Snack'];
      for (final t in types) {
        expect(AppColors.mealTypeColors.containsKey(t), isTrue,
            reason: 'Falta color para $t');
        expect(AppColors.mealTypeTextColors.containsKey(t), isTrue,
            reason: 'Falta textColor para $t');
      }
    });
  });

  // ── 4. Widget: LoginPage ──────────────────────────────────────────────────
  group('LoginPage Widget', () {
    testWidgets('muestra el título DailyMeal', (tester) async {
      await tester.pumpWidget(_wrap(const LoginPage()));
      expect(find.text('DailyMeal'), findsOneWidget);
    });

    testWidgets('muestra el tagline', (tester) async {
      await tester.pumpWidget(_wrap(const LoginPage()));
      expect(find.text('Eat well, eat smarter.'), findsOneWidget);
    });

    testWidgets('muestra campo de correo y contraseña', (tester) async {
      await tester.pumpWidget(_wrap(const LoginPage()));
      expect(find.text('Correo electrónico'), findsOneWidget);
      expect(find.text('Contraseña'),         findsOneWidget);
    });

    testWidgets('muestra botones de Entrar y Crear cuenta', (tester) async {
      await tester.pumpWidget(_wrap(const LoginPage()));
      expect(find.text('Entrar'),       findsOneWidget);
      expect(find.text('Crear cuenta'), findsOneWidget);
    });

    testWidgets('muestra opción de continuar sin registro', (tester) async {
      await tester.pumpWidget(_wrap(const LoginPage()));
      expect(find.text('Continuar sin registro'), findsOneWidget);
    });

    testWidgets('validación muestra error si campos vacíos', (tester) async {
      await tester.pumpWidget(_wrap(const LoginPage()));
      await tester.tap(find.text('Entrar'));
      await tester.pump();

      expect(find.text('Introduce tu correo electrónico'), findsOneWidget);
      expect(find.text('Introduce tu contraseña'),         findsOneWidget);
    });

    testWidgets('toggle de contraseña cambia visibilidad', (tester) async {
      await tester.pumpWidget(_wrap(const LoginPage()));

      // Al principio el ícono es visibility_outlined (contraseña oculta)
      expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);

      await tester.tap(find.byIcon(Icons.visibility_outlined));
      await tester.pump();

      // Ahora debe mostrar visibility_off_outlined
      expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
    });
  });

  // ── 5. Widget: AddMealPage ─────────────────────────────────────────────────
  group('AddMealPage Widget', () {
    testWidgets('muestra AppBar con título "Nueva Comida"', (tester) async {
      await tester.pumpWidget(_wrap(const AddMealPage()));
      expect(find.text('Nueva Comida'), findsOneWidget);
    });

    testWidgets('muestra todos los campos del formulario', (tester) async {
      await tester.pumpWidget(_wrap(const AddMealPage()));
      expect(find.text('Nombre del plato *'),         findsOneWidget);
      expect(find.text('Tipo de comida *'),           findsOneWidget);
      expect(find.text('Descripción / ingredientes'), findsOneWidget);
    });

    testWidgets('muestra los 5 tipos de comida', (tester) async {
      await tester.pumpWidget(_wrap(const AddMealPage()));
      await tester.pump();

      for (final type in ['Desayuno', 'Almuerzo', 'Cena', 'Merienda', 'Snack']) {
        expect(find.text(type), findsOneWidget, reason: 'No se encontró el tipo $type');
      }
    });

    testWidgets('validación muestra error si nombre está vacío', (tester) async {
      await tester.pumpWidget(_wrap(const AddMealPage()));
      await tester.tap(find.text('Guardar Comida'));
      await tester.pump();

      expect(find.text('El nombre es obligatorio'), findsOneWidget);
    });

    testWidgets('en modo edición el AppBar dice "Editar Comida"', (tester) async {
      await tester.pumpWidget(_wrap(AddMealPage(meal: _fakeMeal())));
      expect(find.text('Editar Comida'), findsOneWidget);
    });

    testWidgets('en modo edición el botón dice "Actualizar Comida"', (tester) async {
      await tester.pumpWidget(_wrap(AddMealPage(meal: _fakeMeal())));
      expect(find.text('Actualizar Comida'), findsOneWidget);
    });

    testWidgets('en modo edición los campos están pre-llenados', (tester) async {
      await tester.pumpWidget(_wrap(AddMealPage(meal: _fakeMeal())));
      await tester.pump();

      expect(find.text('Arroz con pollo'),           findsOneWidget);
      expect(find.text('Arroz blanco, pollo a la plancha'), findsOneWidget);
    });
  });

  // ── 6. Widget: MealDetailPage ─────────────────────────────────────────────
  group('MealDetailPage Widget', () {
    testWidgets('muestra el nombre de la comida', (tester) async {
      await tester.pumpWidget(_wrap(MealDetailPage(meal: _fakeMeal())));
      await tester.pump();
      expect(find.text('Arroz con pollo'), findsOneWidget);
    });

    testWidgets('muestra el tipo de comida', (tester) async {
      await tester.pumpWidget(_wrap(MealDetailPage(meal: _fakeMeal())));
      await tester.pump();
      expect(find.text('Almuerzo'), findsOneWidget);
    });

    testWidgets('muestra la descripción', (tester) async {
      await tester.pumpWidget(_wrap(MealDetailPage(meal: _fakeMeal())));
      await tester.pump();
      expect(find.text('Arroz blanco, pollo a la plancha'), findsOneWidget);
    });

    testWidgets('muestra el placeholder de análisis nutricional', (tester) async {
      await tester.pumpWidget(_wrap(MealDetailPage(meal: _fakeMeal())));
      await tester.pump();
      expect(find.text('Análisis Nutricional'), findsOneWidget);
    });

    testWidgets('muestra botones de editar y eliminar', (tester) async {
      await tester.pumpWidget(_wrap(MealDetailPage(meal: _fakeMeal())));
      await tester.pump();
      expect(find.byIcon(Icons.edit_outlined),   findsOneWidget);
      expect(find.byIcon(Icons.delete_outline),  findsOneWidget);
    });

    testWidgets('al pulsar eliminar aparece el diálogo de confirmación',
        (tester) async {
      await tester.pumpWidget(_wrap(MealDetailPage(meal: _fakeMeal())));
      await tester.pump();

      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pumpAndSettle();

      expect(find.text('¿Eliminar comida?'), findsOneWidget);
      expect(find.text('Cancelar'),          findsOneWidget);
      expect(find.text('Eliminar'),          findsOneWidget);
    });

    testWidgets('al pulsar Cancelar en el diálogo este desaparece',
        (tester) async {
      await tester.pumpWidget(_wrap(MealDetailPage(meal: _fakeMeal())));
      await tester.pump();

      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      expect(find.text('¿Eliminar comida?'), findsNothing);
    });
  });
}