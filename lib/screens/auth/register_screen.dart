import 'package:flutter/material.dart';
import '../../services/auth_error_message.dart';
import '../../services/auth_service.dart';
import '../../utils/auth_validators.dart';
import '../child_gate_screen.dart';
import 'auth_widgets.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final AuthService _authService = AuthService();
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Pendaftaran Gagal'),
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

  void _register() async {
    if (_isLoading || !_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      final response = await _authService.signUpWithEmail(
        _emailController.text.trim(), 
        _passwordController.text.trim(), 
        _nameController.text.trim(),
      );
      
      if (mounted) {
        // Cek apakah user sudah confirmed (tidak perlu verifikasi email)
        if (response.user != null && response.session != null) {
          final nama = response.user?.userMetadata?['full_name']?.toString() ?? _nameController.text.trim();
          Navigator.pushAndRemoveUntil(
            context, 
            MaterialPageRoute(builder: (_) => ChildGateScreen(nama: nama)),
            (route) => false,
          );
        } else {
          // Supabase meminta verifikasi email terlebih dahulu
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Verifikasi Email'),
              content: const Text(
                'Akun berhasil dibuat! Silakan cek email Anda untuk verifikasi, lalu login kembali.',
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    Navigator.pop(context); // Kembali ke login
                  },
                  child: const Text('OK'),
                ),
              ],
            ),
          );
        }
      }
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

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      title: 'Daftar akun baru',
      subtitle: 'Gratis, cukup nama, email, dan password.',
      showBack: true,
      children: [
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AuthField(
                controller: _nameController,
                label: 'Nama lengkap',
                icon: Icons.face_rounded,
                keyboardType: TextInputType.name,
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Nama tidak boleh kosong';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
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
                validator: validateNewPassword,
              ),
              const SizedBox(height: 20),
              AuthSubmitButton(
                label: 'Daftar',
                loading: _isLoading,
                onPressed: _register,
              ),
            ],
          ),
        ),
        const AuthOrDivider(),
        GoogleButton(
          label: 'Daftar dengan Google',
          onPressed: _isLoading ? null : _loginGoogle,
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Sudah punya akun? Masuk di sini'),
        ),
      ],
    );
  }
}
