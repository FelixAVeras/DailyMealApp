import 'package:dailymeal/helpers/appColors.dart';
import 'package:dailymeal/pages/home_page.dart';
import 'package:flutter/material.dart';
import 'package:dailymeal/pages/journal/journal_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey             = GlobalKey<FormState>();
  final _emailController     = TextEditingController();
  final _passwordController  = TextEditingController();

  bool _hidePassword = true;
  bool _isLoading    = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ─── Acciones ─────────────────────────────────────────────────────────────

  void _togglePassword() => setState(() => _hidePassword = !_hidePassword);

  /// Continuar sin cuenta — va directo al Home
  void _continueAsGuest() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HomePage()),
    );
  }

  /// Login (pendiente de implementar con auth real)
  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 400)); // Simulado por ahora

    if (mounted) {
      setState(() => _isLoading = false);
      // TODO: conectar con Firebase Auth / Supabase
      // Por ahora navega al Home como guest
      _continueAsGuest();
    }
  }

  // ─── UI ───────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 40),
          child: Form(
            key : _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [

                // ── Logo / Header ──────────────────────────────────────
                const SizedBox(height: 20),
                const Icon(Icons.set_meal, size: 72, color: AppColors.moss),
                const SizedBox(height: 16),
                Text(
                  'DailyMeal',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize   : 40,
                    fontWeight : FontWeight.bold,
                    color      : AppColors.dark,
                    letterSpacing: -1,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Eat well, eat smarter.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize  : 16,
                    fontStyle : FontStyle.italic,
                    color     : AppColors.grey500,
                  ),
                ),
                const SizedBox(height: 48),

                // ── Correo ─────────────────────────────────────────────
                TextFormField(
                  controller    : _emailController,
                  keyboardType  : TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration    : _inputDecoration(
                    label: 'Correo electrónico',
                    hint : 'ejemplo@email.com',
                    icon : Icons.alternate_email,
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Introduce tu correo electrónico';
                    }
                    if (!v.contains('@') || !v.contains('.')) {
                      return 'Introduce un correo válido';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // ── Contraseña ─────────────────────────────────────────
                TextFormField(
                  controller      : _passwordController,
                  obscureText     : _hidePassword,
                  textInputAction : TextInputAction.done,
                  onFieldSubmitted: (_) => _login(),
                  decoration      : _inputDecoration(
                    label : 'Contraseña',
                    hint  : '••••••••',
                    icon  : Icons.lock_outline,
                  ).copyWith(
                    suffixIcon: IconButton(
                      icon    : Icon(
                        _hidePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                        color : AppColors.grey500,
                      ),
                      onPressed: _togglePassword,
                    ),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Introduce tu contraseña';
                    if (v.length < 6)           return 'Mínimo 6 caracteres';
                    return null;
                  },
                ),
                const SizedBox(height: 32),

                // ── Botón entrar ───────────────────────────────────────
                SizedBox(
                  height: 54,
                  child : ElevatedButton(
                    style    : ElevatedButton.styleFrom(
                      backgroundColor : AppColors.moss,
                      foregroundColor : Colors.white,
                      shape           : RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      elevation : 2,
                      textStyle : const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    onPressed: _isLoading ? null : _login,
                    child    : _isLoading
                        ? const SizedBox(
                            width: 22, height: 22,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2.5))
                        : const Text('Entrar'),
                  ),
                ),
                const SizedBox(height: 16),

                // ── Registrarse ────────────────────────────────────────
                OutlinedButton(
                  style    : OutlinedButton.styleFrom(
                    foregroundColor : AppColors.moss,
                    side            : const BorderSide(color: AppColors.moss),
                    shape           : RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    padding : const EdgeInsets.symmetric(vertical: 14),
                    textStyle: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                  // TODO: onPressed: () => Navigator.push(...RegisterPage...)
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Registro disponible próximamente'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  ),
                  child: const Text('Crear cuenta'),
                ),

                // ── Divisor ────────────────────────────────────────────
                const SizedBox(height: 24),
                Row(
                  children: const [
                    Expanded(child: Divider()),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child  : Text('o', style: TextStyle(color: AppColors.grey500)),
                    ),
                    Expanded(child: Divider()),
                  ],
                ),
                const SizedBox(height: 16),

                // ── Continuar sin registro ─────────────────────────────
                TextButton(
                  onPressed: _continueAsGuest,
                  child: const Text(
                    'Continuar sin registro',
                    style: TextStyle(
                      color     : AppColors.brown,
                      fontWeight: FontWeight.w600,
                      fontSize  : 15,
                    ),
                  ),
                ),

              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    required String hint,
    required IconData icon,
  }) =>
    InputDecoration(
      labelText     : label,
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