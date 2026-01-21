import 'dart:io';
import 'package:carteras/core/utils/validators.dart';
import 'package:carteras/data/models/cliente.dart';
import 'package:carteras/presentation/providers/auth_provider.dart';
import 'package:carteras/presentation/providers/cliente_provider.dart';
import 'package:carteras/presentation/widgets/image_picker_widget.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CrearClienteScreen extends StatefulWidget {
  final Cliente? clienteEditar;

  const CrearClienteScreen({super.key, this.clienteEditar});

  @override
  State<CrearClienteScreen> createState() => _CrearClienteScreenState();
}

class _CrearClienteScreenState extends State<CrearClienteScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controladores
  late TextEditingController _nombreController;
  late TextEditingController _cedulaController;
  late TextEditingController _telefonoController;
  late TextEditingController _direccionController;
  late TextEditingController _sectorController;
  late TextEditingController _ref1NombreController;
  late TextEditingController _ref1TelController;
  late TextEditingController _ref2NombreController;
  late TextEditingController _ref2TelController;
  late TextEditingController _observacionesController;

  File? _foto;

  @override
  void initState() {
    super.initState();
    final c = widget.clienteEditar;
    _nombreController = TextEditingController(text: c?.nombre);
    _cedulaController = TextEditingController(text: c?.cedula);
    _telefonoController = TextEditingController(text: c?.telefono);
    _direccionController = TextEditingController(text: c?.direccion);
    _sectorController = TextEditingController(text: c?.sector);
    _ref1NombreController = TextEditingController(text: c?.ref1Nombre);
    _ref1TelController = TextEditingController(text: c?.ref1Tel);
    _ref2NombreController = TextEditingController(text: c?.ref2Nombre);
    _ref2TelController = TextEditingController(text: c?.ref2Tel);
    _observacionesController = TextEditingController(text: c?.observaciones);

    if (c?.fotoPath != null) {
      _foto = File(c!.fotoPath!);
    }
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _cedulaController.dispose();
    _telefonoController.dispose();
    _direccionController.dispose();
    _sectorController.dispose();
    _ref1NombreController.dispose();
    _ref1TelController.dispose();
    _ref2NombreController.dispose();
    _ref2TelController.dispose();
    _observacionesController.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final currentUser = authProvider.currentUser;

    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error: No hay usuario autenticado')),
      );
      return;
    }

    final clienteProvider =
        Provider.of<ClienteProvider>(context, listen: false);

    try {
      final isEditing = widget.clienteEditar != null;
      final cliente = isEditing ? widget.clienteEditar! : Cliente();

      cliente
        ..nombre = _nombreController.text.trim()
        ..cedula = _cedulaController.text.trim()
        ..telefono = _telefonoController.text.trim()
        ..direccion = _direccionController.text.trim()
        ..sector = _sectorController.text.trim()
        ..ref1Nombre = _ref1NombreController.text.trim()
        ..ref1Tel = _ref1TelController.text.trim()
        ..ref2Nombre = _ref2NombreController.text.trim()
        ..ref2Tel = _ref2TelController.text.trim()
        ..observaciones = _observacionesController.text.trim()
        ..fotoPath = _foto?.path;

      if (!isEditing) {
        cliente.cobradorId = currentUser.id;
        cliente.fechaCreacion = DateTime.now();
        cliente.activo = true;
        await clienteProvider.crear(cliente, currentUser.id);
      } else {
        await clienteProvider.actualizar(cliente);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(isEditing
                  ? 'Cliente actualizado'
                  : 'Cliente creado exitosamente')),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.select<ClienteProvider, bool>((p) => p.isLoading);

    return Scaffold(
      appBar: AppBar(
        title: Text(
            widget.clienteEditar != null ? 'Editar Cliente' : 'Nuevo Cliente'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: ImagePickerWidget(
                  initialImage: _foto,
                  onImageSelected: (file) => setState(() => _foto = file),
                ),
              ),
              const SizedBox(height: 24),
              Text('Datos Personales',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nombreController,
                decoration: const InputDecoration(
                    labelText: 'Nombre Completo',
                    prefixIcon: Icon(Icons.person)),
                validator: (v) => v!.isEmpty ? 'Requerido' : null,
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _cedulaController,
                      decoration: const InputDecoration(
                          labelText: 'Cédula', prefixIcon: Icon(Icons.badge)),
                      keyboardType: TextInputType.number,
                      validator: Validators.validarCedula,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _telefonoController,
                      decoration: const InputDecoration(
                          labelText: 'Teléfono', prefixIcon: Icon(Icons.phone)),
                      keyboardType: TextInputType.phone,
                      validator: Validators.validarTelefono,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _direccionController,
                decoration: const InputDecoration(
                    labelText: 'Dirección', prefixIcon: Icon(Icons.home)),
                validator: (v) => v!.isEmpty ? 'Requerido' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _sectorController,
                decoration: const InputDecoration(
                    labelText: 'Barrio / Sector', prefixIcon: Icon(Icons.map)),
                validator: (v) => v!.isEmpty ? 'Requerido' : null,
              ),
              const SizedBox(height: 32),
              Text('Referencias',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 16),
              _buildReferenciaSection(
                  1, _ref1NombreController, _ref1TelController),
              const SizedBox(height: 16),
              _buildReferenciaSection(
                  2, _ref2NombreController, _ref2TelController),
              const SizedBox(height: 32),
              TextFormField(
                controller: _observacionesController,
                decoration: const InputDecoration(
                    labelText: 'Observaciones (Opcional)',
                    prefixIcon: Icon(Icons.note)),
                maxLines: 3,
              ),
              const SizedBox(height: 32),
              FilledButton(
                onPressed: isLoading ? null : _guardar,
                style:
                    FilledButton.styleFrom(padding: const EdgeInsets.all(16)),
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(widget.clienteEditar != null
                        ? 'Actualizar Cliente'
                        : 'Guardar Cliente'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReferenciaSection(int num, TextEditingController nombreCtrl,
      TextEditingController telCtrl) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Referencia $num',
                style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextFormField(
              controller: nombreCtrl,
              decoration:
                  const InputDecoration(labelText: 'Nombre', isDense: true),
              validator: (v) => v!.isEmpty ? 'Requerido' : null,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: telCtrl,
              decoration:
                  const InputDecoration(labelText: 'Teléfono', isDense: true),
              keyboardType: TextInputType.phone,
              validator: (v) => v!.isEmpty ? 'Requerido' : null,
            ),
          ],
        ),
      ),
    );
  }
}
