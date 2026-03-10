import 'dart:io';
import 'package:dailymeal/helpers/appColors.dart';
import 'package:dailymeal/helpers/sql_helper.dart';
import 'package:dailymeal/models/meal_model.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class AddMealPage extends StatefulWidget {
  /// Si se pasa una [meal] existente, el formulario entra en modo edición
  final Meal? meal;

  const AddMealPage({super.key, this.meal});

  @override
  State<AddMealPage> createState() => _AddMealPageState();
}

class _AddMealPageState extends State<AddMealPage> {
  // ─── Estado ───────────────────────────────────────────────────────────────
  File?   _image;
  bool    _isSaving   = false;
  bool    get _isEditing => widget.meal != null;

  final _formKey              = GlobalKey<FormState>();
  final _nameController       = TextEditingController();
  final _descriptionController = TextEditingController();
  final _picker               = ImagePicker();

  String _selectedType = 'Almuerzo';

  static const List<String> _mealTypes = [
    'Desayuno', 'Almuerzo', 'Cena', 'Merienda', 'Snack',
  ];

  // ─── Lifecycle ────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    // Pre-llenar si estamos editando
    if (_isEditing) {
      _nameController.text        = widget.meal!.name;
      _descriptionController.text = widget.meal!.description;
      _selectedType               = widget.meal!.type;
      if (widget.meal!.imagePath != null) {
        _image = File(widget.meal!.imagePath!);
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  // ─── Imagen ───────────────────────────────────────────────────────────────

  void _showImageSourceSheet() {
    showModalBottomSheet(
      context : context,
      shape   : const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder : (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
              width : 40, height: 4,
              decoration: BoxDecoration(
                color        : AppColors.grey300,
                borderRadius : BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading : const Icon(Icons.camera_alt_outlined, color: AppColors.moss),
              title   : const Text('Tomar foto'),
              onTap   : () { Navigator.pop(ctx); _pickImage(ImageSource.camera); },
            ),
            ListTile(
              leading : const Icon(Icons.photo_library_outlined, color: AppColors.moss),
              title   : const Text('Elegir de galería'),
              onTap   : () { Navigator.pop(ctx); _pickImage(ImageSource.gallery); },
            ),
            if (_image != null)
              ListTile(
                leading : const Icon(Icons.delete_outline, color: AppColors.error),
                title   : const Text('Quitar foto', style: TextStyle(color: AppColors.error)),
                onTap   : () { Navigator.pop(ctx); setState(() => _image = null); },
              ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    final XFile? picked = await _picker.pickImage(
      source      : source,
      imageQuality: 85,   // Comprime un poco para no saturar almacenamiento
      maxWidth    : 1200,
    );
    if (picked != null) {
      setState(() => _image = File(picked.path));
    }
  }

  // ─── Guardar ──────────────────────────────────────────────────────────────

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final meal = Meal(
        id          : widget.meal?.id,
        name        : _nameController.text.trim(),
        description : _descriptionController.text.trim(),
        date        : widget.meal?.date ?? DateTime.now().toIso8601String(),
        type        : _selectedType,
        imagePath   : _image?.path,
      );

      if (_isEditing) {
        await DBService().updateMeal(meal);
      } else {
        await DBService().insertMeal(meal);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content         : Text(_isEditing ? 'Comida actualizada ✓' : 'Comida guardada ✓'),
            backgroundColor : AppColors.success,
            behavior        : SnackBarBehavior.floating,
          ),
        );
        Navigator.pop(context, true); // true = hubo cambios
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content         : Text('Error al guardar: $e'),
            backgroundColor : AppColors.error,
            behavior        : SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  // ─── UI ───────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title           : Text(_isEditing ? 'Editar Comida' : 'Nueva Comida'),
        backgroundColor : AppColors.moss,
        foregroundColor : Colors.white,
        elevation       : 0,
      ),
      body: Form(
        key  : _formKey,
        child: ListView(
          padding : const EdgeInsets.all(20),
          children: [

            // ── Foto ──────────────────────────────────────────────────────
            _ImagePicker(image: _image, onTap: _showImageSourceSheet),
            const SizedBox(height: 24),

            // ── Nombre ────────────────────────────────────────────────────
            _buildLabel('Nombre del plato *'),
            const SizedBox(height: 8),
            TextFormField(
              controller  : _nameController,
              textCapitalization: TextCapitalization.sentences,
              decoration  : _inputDecoration('Ej: Arroz con pollo', Icons.restaurant_menu_outlined),
              validator   : (v) => (v == null || v.trim().isEmpty)
                  ? 'El nombre es obligatorio' : null,
            ),
            const SizedBox(height: 20),

            // ── Tipo de comida ────────────────────────────────────────────
            _buildLabel('Tipo de comida *'),
            const SizedBox(height: 8),
            _MealTypeSelector(
              selected  : _selectedType,
              types     : _mealTypes,
              onChanged : (t) => setState(() => _selectedType = t),
            ),
            const SizedBox(height: 20),

            // ── Descripción ───────────────────────────────────────────────
            _buildLabel('Descripción / ingredientes'),
            const SizedBox(height: 8),
            TextFormField(
              controller  : _descriptionController,
              maxLines    : 4,
              textCapitalization: TextCapitalization.sentences,
              decoration  : _inputDecoration(
                'Ej: Arroz blanco, pollo a la plancha, ensalada verde...',
                Icons.notes_outlined,
              ).copyWith(alignLabelWithHint: true),
            ),
            const SizedBox(height: 36),

            // ── Botón Guardar ─────────────────────────────────────────────
            SizedBox(
              width : double.infinity,
              height: 54,
              child : ElevatedButton(
                style   : ElevatedButton.styleFrom(
                  backgroundColor : AppColors.brown,
                  foregroundColor : Colors.white,
                  shape           : RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation : 2,
                  textStyle : const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                onPressed: _isSaving ? null : _save,
                child    : _isSaving
                    ? const SizedBox(
                        width: 22, height: 22,
                        child: CircularProgressIndicator(
                          color      : Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : Text(_isEditing ? 'Actualizar Comida' : 'Guardar Comida'),
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  // ─── Helpers de UI ────────────────────────────────────────────────────────

  Widget _buildLabel(String text) => Text(
    text,
    style: const TextStyle(
      fontWeight : FontWeight.w600,
      fontSize   : 14,
      color      : AppColors.dark,
    ),
  );

  InputDecoration _inputDecoration(String hint, IconData icon) =>
    InputDecoration(
      hintText      : hint,
      prefixIcon    : Icon(icon, color: AppColors.moss),
      filled        : true,
      fillColor     : Colors.white,
      border        : OutlineInputBorder(
        borderRadius : BorderRadius.circular(12),
        borderSide   : const BorderSide(color: AppColors.grey300),
      ),
      enabledBorder : OutlineInputBorder(
        borderRadius : BorderRadius.circular(12),
        borderSide   : const BorderSide(color: AppColors.grey300),
      ),
      focusedBorder : OutlineInputBorder(
        borderRadius : BorderRadius.circular(12),
        borderSide   : const BorderSide(color: AppColors.moss, width: 2),
      ),
      errorBorder   : OutlineInputBorder(
        borderRadius : BorderRadius.circular(12),
        borderSide   : const BorderSide(color: AppColors.error),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
}

// ─── Widgets auxiliares ───────────────────────────────────────────────────────

class _ImagePicker extends StatelessWidget {
  final File?      image;
  final VoidCallback onTap;

  const _ImagePicker({required this.image, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 200,
          width : double.infinity,
          color : AppColors.tan.withOpacity(0.3),
          child : image == null
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.add_a_photo_outlined, size: 48, color: AppColors.brown),
                    SizedBox(height: 10),
                    Text('Añadir foto',
                      style: TextStyle(color: AppColors.brown, fontWeight: FontWeight.w600)),
                    SizedBox(height: 4),
                    Text('Cámara o galería',
                      style: TextStyle(color: AppColors.grey500, fontSize: 12)),
                  ],
                )
              : Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.file(image!, fit: BoxFit.cover),
                    Positioned(
                      top: 8, right: 8,
                      child: Container(
                        decoration: BoxDecoration(
                          color        : Colors.black54,
                          borderRadius : BorderRadius.circular(20),
                        ),
                        padding: const EdgeInsets.all(6),
                        child  : const Icon(Icons.edit, color: Colors.white, size: 18),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _MealTypeSelector extends StatelessWidget {
  final String          selected;
  final List<String>    types;
  final ValueChanged<String> onChanged;

  const _MealTypeSelector({
    required this.selected,
    required this.types,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing : 8,
      runSpacing: 8,
      children: types.map((type) {
        final bool isSelected = type == selected;
        final Color bgColor   = AppColors.mealTypeColors[type]   ?? AppColors.grey100;
        final Color textColor = AppColors.mealTypeTextColors[type] ?? AppColors.grey700;

        return GestureDetector(
          onTap: () => onChanged(type),
          child: AnimatedContainer(
            duration : const Duration(milliseconds: 200),
            padding  : const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color       : isSelected ? textColor : bgColor,
              borderRadius: BorderRadius.circular(30),
              border      : Border.all(
                color: isSelected ? textColor : Colors.transparent,
                width: 2,
              ),
              boxShadow: isSelected
                  ? [BoxShadow(color: textColor.withOpacity(0.3), blurRadius: 6, offset: const Offset(0, 2))]
                  : [],
            ),
            child: Text(
              type,
              style: TextStyle(
                color      : isSelected ? Colors.white : textColor,
                fontWeight : FontWeight.w600,
                fontSize   : 13,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}