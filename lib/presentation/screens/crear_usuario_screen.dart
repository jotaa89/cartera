import 'package:carteras/data/models/usuario.dart';
import 'package:carteras/exceptions/app_exceptions.dart';
import 'package:carteras/presentation/providers/usuario_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  RolUsuario _rolSeleccionado = RolUsuario.cobrador;
  bool _isLoading = false;
  bool _obscurePin = true;
  Usuario? _usuarioEditar;
  bool _isInit = true;

  @override
  void dispose() {
    _nombreController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isInit) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is Usuario) {
        _usuarioEditar = args;
        _nombreController.text = args.nombre;
        _rolSeleccionado = args.rol;
      }
      _isInit = false;
    }
  }

  Future<void> _guardarUsuario() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final provider = Provider.of<UsuarioProvider>(context, listen: false);

      if (_usuarioEditar != null) {
        await provider.editarUsuario(
          _usuarioEditar!.id,
          _nombreController.text.trim(),
          _pinController.text.trim(), // Puede estar vacío
          _rolSeleccionado,
        );
      } else {
        await provider.crearUsuario(
          _nombreController.text.trim(),
          _pinController.text.trim(),
          _rolSeleccionado,
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(_usuarioEditar != null
                  ? 'Usuario actualizado'
                  : 'Usuario creado exitosamente')),
        );
        Navigator.of(context).pop();
      }
    } on LimiteUsuariosException catch (e) {
      if (mounted) {
        _mostrarError(e.message);
      }
    } catch (e) {
      if (mounted) {
        _mostrarError('Error al guardar usuario: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _mostrarError(String mensaje) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(mensaje),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Aceptar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            Text(_usuarioEditar != null ? 'Editar Usuario' : 'Crear Usuario'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nombreController,
                decoration: const InputDecoration(
                  labelText: 'Nombre Completo',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                textCapitalization: TextCapitalization.words,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'El nombre es obligatorio';
                  }
                  if (value.trim().length < 3) {
                    return 'El nombre debe tener al menos 3 caracteres';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _pinController,
                decoration: InputDecoration(
                  labelText: _usuarioEditar != null
                      ? 'Nuevo PIN (Opcional)'
                      : 'PIN de Acceso (6 dígitos)',
                  prefixIcon: const Icon(Icons.lock),
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePin ? Icons.visibility : Icons.visibility_off,
                    ),
                    onPressed: () {
                      setState(() => _obscurePin = !_obscurePin);
                    },
                  ),
                ),
                keyboardType: TextInputType.number,
                obscureText: _obscurePin,
                maxLength: 6,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (value) {
                  if (_usuarioEditar == null) {
                    // Modo Crear: Obligatorio
                    if (value == null || value.isEmpty) {
                      return 'El PIN es obligatorio';
                    }
                  }
                  // Validación de longitud si se ingresó algo
                  if (value != null && value.isNotEmpty && value.length != 6) {
                    return 'El PIN debe tener 6 dígitos';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<RolUsuario>(
                value: _rolSeleccionado,
                decoration: const InputDecoration(
                  labelText: 'Rol del Usuario',
                  prefixIcon: Icon(Icons.admin_panel_settings),
                  border: OutlineInputBorder(),
                ),
                items: RolUsuario.values.map((rol) {
                  return DropdownMenuItem(
                    value: rol,
                    child: Text(rol.name.toUpperCase()),
                  );
                }).toList(),
                onChanged: (RolUsuario? value) {
                  if (value != null) {
                    setState(() => _rolSeleccionado = value);
                  }
                },
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _isLoading ? null : _guardarUsuario,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(_usuarioEditar != null
                        ? 'ACTUALIZAR USUARIO'
                        : 'GUARDAR USUARIO'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
