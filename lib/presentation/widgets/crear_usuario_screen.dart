// c:/Users/jemr1/Documents/carteras/lib/presentation/screens/crear_usuario_screen.dart
import 'package:carteras/exceptions/app_exceptions.dart';
import 'package:carteras/presentation/providers/usuario_provider.dart';
import 'package:carteras/data/models/usuario.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CrearUsuarioScreen extends StatefulWidget {
  const CrearUsuarioScreen({super.key});

  @override
  State<CrearUsuarioScreen> createState() => _CrearUsuarioScreenState();
}

class _CrearUsuarioScreenState extends State<CrearUsuarioScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _pinController = TextEditingController();
  final _confirmPinController = TextEditingController();
  RolUsuario _selectedRol = RolUsuario.cobrador;
  bool _isLoading = false;

  @override
  void dispose() {
    _nombreController.dispose();
    _pinController.dispose();
    _confirmPinController.dispose();
    super.dispose();
  }

  Future<void> _guardarUsuario() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await Provider.of<UsuarioProvider>(context, listen: false).crearUsuario(
        _nombreController.text,
        _pinController.text,
        _selectedRol,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Usuario creado con éxito')),
        );
        Navigator.of(context).pop();
      }
    } on LimiteUsuariosException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Límite alcanzado: ${e.message}'),
              backgroundColor: Colors.orange),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Crear Nuevo Usuario')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16.0),
                children: [
                  TextFormField(
                    controller: _nombreController,
                    decoration:
                        const InputDecoration(labelText: 'Nombre Completo'),
                    validator: (v) =>
                        v!.isEmpty ? 'El nombre es requerido' : null,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<RolUsuario>(
                    value: _selectedRol,
                    decoration:
                        const InputDecoration(labelText: 'Rol del Usuario'),
                    items: RolUsuario.values
                        .map((rol) => DropdownMenuItem(
                              value: rol,
                              child: Text(rol == RolUsuario.admin
                                  ? 'Administrador'
                                  : 'Cobrador'),
                            ))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => _selectedRol = value);
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _pinController,
                    decoration:
                        const InputDecoration(labelText: 'PIN de 4 dígitos'),
                    keyboardType: TextInputType.number,
                    obscureText: true,
                    maxLength: 4,
                    validator: (v) {
                      if (v == null || v.length != 4)
                        return 'El PIN debe tener 4 dígitos.';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _confirmPinController,
                    decoration:
                        const InputDecoration(labelText: 'Confirmar PIN'),
                    keyboardType: TextInputType.number,
                    obscureText: true,
                    maxLength: 4,
                    validator: (v) {
                      if (v != _pinController.text)
                        return 'Los PINs no coinciden.';
                      return null;
                    },
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton.icon(
                    onPressed: _guardarUsuario,
                    icon: const Icon(Icons.save),
                    label: const Text('Guardar Usuario'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
