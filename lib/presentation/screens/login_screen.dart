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
  // Inicializamos en 'Admin' para facilitar las pruebas, pero es editable
  final TextEditingController _userController = TextEditingController();
  String _pin = '';

  void _onKeyPressed(String value) {
    if (value == 'DEL') {
      if (_pin.isNotEmpty) {
        setState(() {
          _pin = _pin.substring(0, _pin.length - 1);
        });
      }
    } else {
      if (_pin.length < 6) {
        setState(() {
          _pin += value;
        });
        if (_pin.length == 6) {
          _attemptLogin();
        }
      }
    }
  }

  Future<void> _attemptLogin() async {
    final authProvider = context.read<AuthProvider>();
    final user = _userController.text.trim();

    if (user.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor ingrese un usuario')),
      );
      return;
    }

    // ✅ CRÍTICO: Usar await para esperar a que el Provider termine (sea éxito o error)
    // Esto evita que la navegación ocurra antes de tiempo o que el error no se capture.
    final success = await authProvider.login(user, _pin);

    if (!mounted) return;

    if (success) {
      // ✅ Navegación segura solo si fue exitoso
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      // ❌ Error: Limpiar PIN y mostrar mensaje
      setState(() {
        _pin = '';
      });

      if (authProvider.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(authProvider.error!),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // ✅ CRÍTICO: Escuchar isLoading para bloquear la pantalla visualmente
    // Si ves una pantalla GRIS aquí, es probable que falte el AuthProvider en main.dart
    final isLoading = context.select((AuthProvider p) => p.isLoading);

    return Scaffold(
      // Permite cerrar el teclado al tocar cualquier parte vacía de la pantalla
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Stack(
          children: [
            // Contenido Principal
            LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints:
                        BoxConstraints(minHeight: constraints.maxHeight),
                    child: SafeArea(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 20),
                          const Icon(Icons.lock_outline,
                              size: 60, color: Colors.blue),
                          const SizedBox(height: 10),
                          const Text(
                            'Bienvenido',
                            style: TextStyle(
                                fontSize: 24, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 20),

                          // Campo de Usuario
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 50),
                            child: TextField(
                              controller: _userController,
                              textAlign: TextAlign.center,
                              // Eliminado readOnly: true para permitir editar
                              decoration: const InputDecoration(
                                labelText: 'Usuario',
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.person),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Indicador de PIN (Puntos)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(6, (index) {
                              return Container(
                                margin: const EdgeInsets.all(8),
                                width: 16,
                                height: 16,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: index < _pin.length
                                      ? Colors.blue
                                      : Colors.grey.shade300,
                                ),
                              );
                            }),
                          ),

                          // Usamos un espacio flexible pequeño en lugar de Spacer
                          // para mantener los elementos agrupados y visibles
                          const SizedBox(height: 20),

                          // Teclado Numérico
                          SizedBox(
                            height: 340,
                            child: PinKeypad(
                              onKeyPressed: _onKeyPressed,
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),

            // ✅ Overlay de Carga
            if (isLoading)
              Container(
                color: Colors.black54,
                width: double.infinity,
                height: double.infinity,
                child: const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(color: Colors.white),
                      SizedBox(height: 20),
                      Text(
                        'Verificando...',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            decoration: TextDecoration.none),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
