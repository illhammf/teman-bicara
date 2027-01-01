import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/auth_error_message.dart';
import '../../services/auth_local_storage.dart';
import '../../services/auth_service.dart';
import '../../utils/auth_validators.dart';
import '../child_gate_screen.dart';
import '../home_screen.dart';
import 'auth_widgets.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthService _authService = AuthService();
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadSavedEmail();
  }

  Future<void> _loadSavedEmail() async {
    final prefs = await SharedPreferences.getInstance();
    await AuthLocalStorage.removeLegacyPassword(prefs);
    final email = AuthLocalStorage.savedEmail(prefs);
    if (email != null && mounted && _emailController.text.isEmpty) {
      _emailController.text = email;
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Login Gagal'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _loginEmail() async {
    if (_isLoading || !_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      final email = _emailController.text.trim();
      final response = await _authService.signInWithEmail(email, _passwordController.text.trim());
      final prefs = await SharedPreferences.getInstance();
      await AuthLocalStorage.saveEmail(prefs, email);
      if (!mounted) return;

      final nama = response.user?.userMetadata?['full_name']?.toString() ?? 'Pengguna';
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => ChildGateScreen(nama: nama)));
    } catch (e) {
      if (mounted) {
        _showErrorDialog(authErrorMessage(e));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _loginGoogle() async {
    if (_isLoading) return;

    setState(() => _isLoading = true);
    try {
      final response = await _authService.signInWithGoogle();
      if (response != null && mounted) {
        final nama = response.user?.userMetadata?['full_name']?.toString() ?? 'Pengguna';
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => ChildGateScreen(nama: nama)));
      }
    } catch (e) {
      if (mounted) {
        _showErrorDialog(authErrorMessage(e));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _loginGuest() async {
    if (_isLoading) return;

    setState(() => _isLoading = true);
    try {
      await _authService.signInAnonymously();
      if (mounted) {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeScreen(nama: 'Tamu')));
      }
    } catch (e) {
      if (mounted) {
        _showErrorDialog(authErrorMessage(e));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      title: 'Masuk ke Teman Bicara',
      subtitle: 'Supaya riwayat dan profil anak tersimpan.',
      children: [
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AuthField(
                controller: _emailController,
                label: 'Email',
                icon: Icons.mail_rounded,
                keyboardType: TextInputType.emailAddress,
                validator: validateEmail,
              ),
              const SizedBox(height: 14),
              AuthField(
                controller: _passwordController,
                label: 'Password',
                icon: Icons.lock_rounded,
                keyboardType: TextInputType.visiblePassword,
                isPassword: true,
                validator: validateLoginPassword,
              ),
              const SizedBox(height: 20),
              AuthSubmitButton(
                label: 'Masuk',
                loading: _isLoading,
                onPressed: _loginEmail,
              ),
            ],
          ),
        ),
        const AuthOrDivider(),
        GoogleButton(
          label: 'Masuk dengan Google',
          onPressed: _isLoading ? null : _loginGoogle,
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: _isLoading ? null : _loginGuest,
          child: const Text('Coba dulu sebagai tamu'),
        ),
        TextButton(
          onPressed: () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterScreen()));
          },
          child: const Text('Belum punya akun? Daftar di sini'),
        ),
      ],
    );
  }
}
