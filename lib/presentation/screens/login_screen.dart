import 'package:carteras/core/router/app_router.dart';
import 'package:carteras/presentation/providers/auth_provider.dart';
import 'package:carteras/presentation/widgets/pin_keypad.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _usuarioController = TextEditingController();
  String _pin = '';
  bool _isLoading = false;

  void _onDigit(String digit) {
    if (_pin.length < 4) {
      setState(() {
        _pin += digit;
      });
      if (_pin.length == 4) {
        _attemptLogin();
      }
    }
  }

  void _onBackspace() {
    if (_pin.isNotEmpty) {
      setState(() {
        _pin = _pin.substring(0, _pin.length - 1);
      });
    }
  }

  Future<void> _attemptLogin() async {
    setState(() => _isLoading = true);
    // Pequeña pausa para UX
    await Future.delayed(const Duration(milliseconds: 300));

    if (!mounted) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    try {
      final usuario = _usuarioController.text.trim();
      if (usuario.isEmpty) {
        _onError('Por favor ingrese un usuario');
        setState(() => _isLoading = false);
        return;
      }

      final success = await authProvider.login(usuario, _pin);
      if (success) {
        if (!mounted) return;
        Navigator.of(context).pushReplacementNamed(AppRoutes.home);
      } else {
        _onError(authProvider.error ?? 'PIN Incorrecto o Usuario Inactivo');
        setState(() => _pin = '');
      }
    } catch (e) {
      _onError('Error: $e');
      setState(() => _pin = '');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _onError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(),
            Icon(Icons.account_balance_wallet,
                size: 80, color: Theme.of(context).primaryColor),
            const SizedBox(height: 20),
            const Text('Carteras Colombia',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 40),

            // Campo de Texto para Usuario
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: TextFormField(
                controller: _usuarioController,
                decoration: const InputDecoration(
                  labelText: 'Usuario',
                  prefixIcon: Icon(Icons.person_outline),
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Visualización de puntos del PIN
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(4, (index) {
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: index < _pin.length
                        ? Theme.of(context).primaryColor
                        : Colors.grey.shade300,
                  ),
                );
              }),
            ),

            const SizedBox(height: 40),
            if (_isLoading)
              const CircularProgressIndicator()
            else
              PinKeypad(
                onDigit: _onDigit,
                onBackspace: _onBackspace,
              ),
            const Spacer(),
            const Text('v1.0.0', style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}
