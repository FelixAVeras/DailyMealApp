import 'dart:io';
import 'package:dailymeal/helpers/appColors.dart';
import 'package:dailymeal/models/recipeModel.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class AddRecipePage extends StatefulWidget {
  const AddRecipePage({super.key});

  @override
  State<AddRecipePage> createState() => _AddRecipePageState();
}

class _AddRecipePageState extends State<AddRecipePage> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  // Controladores
  final _nameController = TextEditingController();
  final _shortDescController = TextEditingController();
  final _largeDescController = TextEditingController();
  final _ingredientController = TextEditingController();
  final _instructionController = TextEditingController();

  File? _selectedImage;
  final List<String> _ingredients = [];
  final List<String> _instructions = [];

  @override
  void dispose() {
    _nameController.dispose();
    _shortDescController.dispose();
    _largeDescController.dispose();
    _ingredientController.dispose();
    _instructionController.dispose();
    super.dispose();
  }

  // ── Imagen ──────────────────────────────────────────────────────

  Future<void> _pickImage(ImageSource source) async {
    final picked = await _picker.pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 1000,
    );
    if (picked != null) {
      setState(() => _selectedImage = File(picked.path));
    }
  }

  void _showImageSourceSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.brown.withOpacity(0.1),
                  child: Icon(Icons.camera_alt, color: AppColors.brown),
                ),
                title: const Text('Tomar foto'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.brown.withOpacity(0.1),
                  child: Icon(Icons.photo_library, color: AppColors.brown),
                ),
                title: const Text('Elegir de galería'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Ingredientes ────────────────────────────────────────────────

  void _addIngredient() {
    final value = _ingredientController.text.trim();
    if (value.isEmpty) return;
    setState(() {
      _ingredients.add(value);
      _ingredientController.clear();
    });
  }

  void _removeIngredient(int index) {
    setState(() => _ingredients.removeAt(index));
  }

  // ── Instrucciones ───────────────────────────────────────────────

  void _addInstruction() {
    final value = _instructionController.text.trim();
    if (value.isEmpty) return;
    setState(() {
      _instructions.add(value);
      _instructionController.clear();
    });
  }

  void _removeInstruction(int index) {
    setState(() => _instructions.removeAt(index));
  }

  // ── Guardar ─────────────────────────────────────────────────────

  void _saveRecipe() {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedImage == null) {
      _showSnack('Agrega una imagen a la receta');
      return;
    }
    if (_ingredients.isEmpty) {
      _showSnack('Agrega al menos un ingrediente');
      return;
    }
    if (_instructions.isEmpty) {
      _showSnack('Agrega al menos un paso');
      return;
    }

    final recipe = Recipe(
      recipeName: _nameController.text.trim(),
      urlImage: _selectedImage!.path, // ruta local; ajusta según tu DBService
      shortDescription: _shortDescController.text.trim(),
      largeDescription: _largeDescController.text.trim(),
      ingredient: List.from(_ingredients),
      instructions: List.from(_instructions),
    );

    // TODO: _dbService.insertRecipe(recipe);
    Navigator.pop(context, recipe);
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  // ── UI ──────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.moss,
        surfaceTintColor: AppColors.background,
        title: const Text(
          'Nueva Receta',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton.filled(
            onPressed: _saveRecipe,
            icon: Icon(Icons.cloud_upload_rounded),
            color: AppColors.cream,
            tooltip: 'Guardar',
            // child: Text(
            //   'Guardar',
            //   style: TextStyle(
            //     color: AppColors.brown,
            //     fontWeight: FontWeight.bold,
            //     fontSize: 15,
            //   ),
            // ),
          ),
          // TextButton(
          //   onPressed: _saveRecipe,
          //   child: Text(
          //     'Guardar',
          //     style: TextStyle(
          //       color: AppColors.brown,
          //       fontWeight: FontWeight.bold,
          //       fontSize: 15,
          //     ),
          //   ),
          // ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
          children: [
            // ── Imagen ──────────────────────────────────────────
            _SectionLabel(label: 'Foto de la receta'),
            const SizedBox(height: 10),
            GestureDetector(
              onTap: _showImageSourceSheet,
              child: Container(
                height: 200,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.grey.shade200,
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: _selectedImage != null
                    ? Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.file(_selectedImage!, fit: BoxFit.cover),
                          Positioned(
                            bottom: 10,
                            right: 10,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.5),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.edit, size: 13, color: Colors.white),
                                  SizedBox(width: 4),
                                  Text('Cambiar',
                                      style: TextStyle(
                                          color: Colors.white, fontSize: 12)),
                                ],
                              ),
                            ),
                          ),
                        ],
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_photo_alternate_outlined,
                              size: 48, color: Colors.grey.shade400),
                          const SizedBox(height: 10),
                          Text(
                            'Toca para agregar una foto',
                            style: TextStyle(
                                color: Colors.grey.shade500, fontSize: 14),
                          ),
                        ],
                      ),
              ),
            ),

            const SizedBox(height: 24),

            // ── Info básica ──────────────────────────────────────
            _SectionLabel(label: 'Información general'),
            const SizedBox(height: 10),
            _RecipeTextField(
              controller: _nameController,
              label: 'Nombre de la receta',
              hint: 'Ej. Pasta Carbonara',
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Campo requerido' : null,
            ),
            const SizedBox(height: 12),
            _RecipeTextField(
              controller: _shortDescController,
              label: 'Descripción corta',
              hint: 'Ej. Clásica pasta italiana cremosa',
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Campo requerido' : null,
            ),
            const SizedBox(height: 12),
            _RecipeTextField(
              controller: _largeDescController,
              label: 'Descripción completa',
              hint: 'Cuenta la historia de esta receta...',
              maxLines: 4,
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Campo requerido' : null,
            ),

            const SizedBox(height: 24),

            // ── Ingredientes ─────────────────────────────────────
            _SectionLabel(label: 'Ingredientes'),
            const SizedBox(height: 10),
            _AddItemRow(
              controller: _ingredientController,
              hint: 'Ej. 200g de spaghetti',
              onAdd: _addIngredient,
              accentColor: AppColors.brown,
            ),
            const SizedBox(height: 8),
            ..._ingredients.asMap().entries.map(
                  (e) => _DismissibleItem(
                    key: ValueKey('ing_${e.key}'),
                    index: e.key,
                    label: e.value,
                    prefix: '•',
                    onRemove: _removeIngredient,
                  ),
                ),

            const SizedBox(height: 24),

            // ── Instrucciones ────────────────────────────────────
            _SectionLabel(label: 'Instrucciones'),
            const SizedBox(height: 10),
            _AddItemRow(
              controller: _instructionController,
              hint: 'Ej. Hervir agua con sal',
              onAdd: _addInstruction,
              accentColor: AppColors.brown,
              multiline: true,
            ),
            const SizedBox(height: 8),
            ..._instructions.asMap().entries.map(
                  (e) => _DismissibleItem(
                    key: ValueKey('inst_${e.key}'),
                    index: e.key,
                    label: e.value,
                    prefix: '${e.key + 1}.',
                    onRemove: _removeInstruction,
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

// ── Widgets auxiliares ─────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
    );
  }
}

class _RecipeTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final int maxLines;
  final String? Function(String?)? validator;

  const _RecipeTextField({
    required this.controller,
    required this.label,
    required this.hint,
    this.maxLines = 1,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey.shade400),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.brown, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
      ),
    );
  }
}

class _AddItemRow extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final VoidCallback onAdd;
  final Color accentColor;
  final bool multiline;

  const _AddItemRow({
    required this.controller,
    required this.hint,
    required this.onAdd,
    required this.accentColor,
    this.multiline = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment:
          multiline ? CrossAxisAlignment.end : CrossAxisAlignment.center,
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            maxLines: multiline ? 2 : 1,
            textInputAction:
                multiline ? TextInputAction.newline : TextInputAction.done,
            onSubmitted: (_) => onAdd(),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: Colors.grey.shade400),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade200),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: accentColor, width: 1.5),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        GestureDetector(
          onTap: onAdd,
          child: Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: accentColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.add, color: Colors.white),
          ),
        ),
      ],
    );
  }
}

class _DismissibleItem extends StatelessWidget {
  final int index;
  final String label;
  final String prefix;
  final void Function(int) onRemove;

  const _DismissibleItem({
    super.key,
    required this.index,
    required this.label,
    required this.prefix,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: key!,
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onRemove(index),
      background: Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: Colors.redAccent,
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            Text(
              prefix,
              style: TextStyle(
                color: AppColors.brown,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontSize: 14, height: 1.4),
              ),
            ),
            Icon(Icons.drag_handle, color: Colors.grey.shade400, size: 18),
          ],
        ),
      ),
    );
  }
}