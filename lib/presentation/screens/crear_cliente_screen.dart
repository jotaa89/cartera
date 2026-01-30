import 'dart:io';
import 'package:carteras/core/services/storage_service.dart';
import 'package:carteras/core/utils/validators.dart';
import 'package:carteras/data/models/cliente.dart';
import 'package:carteras/data/repositories/cliente_repository.dart';
import 'package:carteras/presentation/providers/auth_provider.dart';
import 'package:carteras/presentation/widgets/boton_grande.dart';
import 'package:carteras/presentation/widgets/foto_capture_widget.dart';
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
  final _nombreController = TextEditingController();
  final _cedulaController = TextEditingController();
  final _telefonoController = TextEditingController();
  final _direccionController = TextEditingController();
  final _barrioController = TextEditingController();

  // Controladores - REFERENCIAS
  final _nombreReferencia1Controller = TextEditingController();
  final _telefonoReferencia1Controller = TextEditingController();
  final _nombreReferencia2Controller = TextEditingController();
  final _telefonoReferencia2Controller = TextEditingController();

  // Controladores - CODEUDOR
  final _nombreCodeudorController = TextEditingController();
  final _telefonoCodeudorController = TextEditingController();
  final _direccionCodeudorController = TextEditingController();
  final _cedulaCodeudorController = TextEditingController();

  // Fotos
  File? _fotoCedulaTitularFrente;
  File? _fotoCedulaTitularReverso;
  File? _fotoCedulaCodeudorFrente;
  File? _fotoCedulaCodeudorReverso;

  bool _isLoading = false;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    if (widget.clienteEditar != null) {
      _isEditing = true;
      _cargarDatosCliente(widget.clienteEditar!);
    }
  }

  void _cargarDatosCliente(Cliente cliente) {
    _nombreController.text = cliente.nombre;
    _cedulaController.text = cliente.cedula.toString();
    _telefonoController.text = cliente.telefono;
    _direccionController.text = cliente.direccion;
    _barrioController.text = cliente.barrio;
    _nombreReferencia1Controller.text = cliente.nombreReferencia1 ?? '';
    _telefonoReferencia1Controller.text = cliente.telefonoReferencia1 ?? '';
    _nombreReferencia2Controller.text = cliente.nombreReferencia2 ?? '';
    _telefonoReferencia2Controller.text = cliente.telefonoReferencia2 ?? '';
    _nombreCodeudorController.text = cliente.nombreCodeudor ?? '';
    _telefonoCodeudorController.text = cliente.telefonoCodeudor ?? '';
    _cedulaCodeudorController.text = cliente.cedulaCodeudor?.toString() ?? '';
    // Nota: Las fotos existentes son URLs, este widget maneja Files para nuevas capturas.
    // En una implementación completa, FotoCaptureWidget debería mostrar la URL si el File es null.
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _cedulaController.dispose();
    _telefonoController.dispose();
    _direccionController.dispose();
    _barrioController.dispose();
    _nombreReferencia1Controller.dispose();
    _telefonoReferencia1Controller.dispose();
    _nombreReferencia2Controller.dispose();
    _telefonoReferencia2Controller.dispose();
    _nombreCodeudorController.dispose();
    _telefonoCodeudorController.dispose();
    _direccionCodeudorController.dispose();
    _cedulaCodeudorController.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    // Validar fotos solo si es creación (en edición son opcionales si ya existen)
    if (!_isEditing) {
      if (_fotoCedulaTitularFrente == null ||
          _fotoCedulaTitularReverso == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text(
                  '⚠️ Las fotos de la cédula del TITULAR son obligatorias')),
        );
        return;
      }
    }

    // Validar referencias
    if (_nombreReferencia1Controller.text.isEmpty ||
        _telefonoReferencia1Controller.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('⚠️ Debes agregar al menos una referencia completa')),
      );
      return;
    }

    // Advertencia si hay codeudor sin fotos
    if (_nombreCodeudorController.text.isNotEmpty &&
        (_fotoCedulaCodeudorFrente == null ||
            _fotoCedulaCodeudorReverso == null) &&
        !_isEditing) {
      // Aquí podríamos mostrar un diálogo de confirmación, pero por brevedad continuamos
    }

    setState(() => _isLoading = true);

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final clienteRepo =
          Provider.of<ClienteRepository>(context, listen: false);
      final currentUser = authProvider.currentUser;

      if (currentUser == null) throw Exception('No hay sesión activa');

      final cliente = _isEditing ? widget.clienteEditar! : Cliente();

      cliente.nombre = _nombreController.text.trim();
      cliente.cedula = _cedulaController.text.trim();
      cliente.telefono = _telefonoController.text.trim();
      cliente.direccion = _direccionController.text.trim();
      cliente.barrio = _barrioController.text.trim();
      cliente.nombreReferencia1 = _nombreReferencia1Controller.text.trim();
      cliente.telefonoReferencia1 = _telefonoReferencia1Controller.text.trim();
      cliente.nombreReferencia2 = _nombreReferencia2Controller.text.trim();
      cliente.telefonoReferencia2 = _telefonoReferencia2Controller.text.trim();
      cliente.nombreCodeudor = _nombreCodeudorController.text.trim();
      cliente.telefonoCodeudor = _telefonoCodeudorController.text.trim();
      cliente.cedulaCodeudor = _cedulaCodeudorController.text.trim();

      if (!_isEditing) {
        cliente.cobradorId = currentUser.id;
        await clienteRepo.crear(cliente);
      } else {
        await clienteRepo.actualizar(cliente);
      }

      // Subir fotos si se capturaron nuevas
      final Map<TipoFoto, File> fotosNuevas = {};
      if (_fotoCedulaTitularFrente != null) {
        fotosNuevas[TipoFoto.cedulaTitularFrente] = _fotoCedulaTitularFrente!;
      }
      if (_fotoCedulaTitularReverso != null) {
        fotosNuevas[TipoFoto.cedulaTitularReverso] = _fotoCedulaTitularReverso!;
      }
      if (_fotoCedulaCodeudorFrente != null) {
        fotosNuevas[TipoFoto.cedulaCodeudorFrente] = _fotoCedulaCodeudorFrente!;
      }
      if (_fotoCedulaCodeudorReverso != null) {
        fotosNuevas[TipoFoto.cedulaCodeudorReverso] =
            _fotoCedulaCodeudorReverso!;
      }

      if (fotosNuevas.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Subiendo fotos...')),
        );
        await clienteRepo.subirFotosCliente(cliente, fotosNuevas);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Cliente guardado exitosamente')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:
          AppBar(title: Text(_isEditing ? 'Editar Cliente' : 'Nuevo Cliente')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ========================================
              // SECCIÓN 1: DATOS DEL TITULAR
              // ========================================
              _buildSeccionHeader('📋 Datos del Titular', obligatorio: true),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nombreController,
                decoration: const InputDecoration(labelText: 'Nombre Completo'),
                validator: (v) => v!.isEmpty ? 'Requerido' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _cedulaController,
                decoration:
                    const InputDecoration(labelText: 'Cédula (Opcional)'),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _telefonoController,
                decoration: const InputDecoration(labelText: 'Teléfono'),
                keyboardType: TextInputType.phone,
                validator: Validators.validarTelefono,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _direccionController,
                decoration: const InputDecoration(labelText: 'Dirección'),
                validator: (v) => v!.isEmpty ? 'Requerido' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _barrioController,
                decoration: const InputDecoration(labelText: 'Barrio'),
                validator: (v) => v!.isEmpty ? 'Requerido' : null,
              ),
              const SizedBox(height: 24),

              // ========================================
              // SECCIÓN 2: FOTOS DEL TITULAR
              // ========================================
              _buildSeccionHeader('📸 Fotos del Titular', obligatorio: true),
              const SizedBox(height: 12),
              FotoCaptureWidget(
                etiqueta: 'Cédula Titular (Frente)',
                fotoActual: _fotoCedulaTitularFrente,
                onFotoCambiada: (f) =>
                    setState(() => _fotoCedulaTitularFrente = f),
                icono: Icons.credit_card,
                colorBorde: Colors.red,
              ),
              const SizedBox(height: 12),
              FotoCaptureWidget(
                etiqueta: 'Cédula Titular (Reverso)',
                fotoActual: _fotoCedulaTitularReverso,
                onFotoCambiada: (f) =>
                    setState(() => _fotoCedulaTitularReverso = f),
                icono: Icons.credit_card,
                colorBorde: Colors.red,
              ),

              // ========================================
              // SECCIÓN 3: REFERENCIAS
              // ========================================
              const SizedBox(height: 24),
              _buildSeccionHeader('👥 Referencias',
                  obligatorio: true,
                  subtitulo: 'Mínimo 1 referencia obligatoria'),
              const SizedBox(height: 12),

              // Referencia 1
              Card(
                color: Colors.red.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _nombreReferencia1Controller,
                        decoration: const InputDecoration(
                            labelText: 'Nombre Referencia 1 *'),
                        validator: (v) => v!.isEmpty ? 'Requerido' : null,
                      ),
                      TextFormField(
                        controller: _telefonoReferencia1Controller,
                        decoration: const InputDecoration(
                            labelText: 'Teléfono Referencia 1 *'),
                        keyboardType: TextInputType.phone,
                        validator: (v) => v!.isEmpty ? 'Requerido' : null,
                      ),
                    ],
                  ),
                ),
              ),

              // Referencia 2
              Card(
                color: Colors.blue.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _nombreReferencia2Controller,
                        decoration: const InputDecoration(
                            labelText: 'Nombre Referencia 2 (Opcional)'),
                      ),
                      TextFormField(
                        controller: _telefonoReferencia2Controller,
                        decoration: const InputDecoration(
                            labelText: 'Teléfono Referencia 2'),
                        keyboardType: TextInputType.phone,
                      ),
                    ],
                  ),
                ),
              ),

              // ========================================
              // SECCIÓN 4: DATOS DEL CODEUDOR
              // ========================================
              const SizedBox(height: 24),
              _buildSeccionHeader('👤 Datos del Codeudor', obligatorio: false),
              const SizedBox(height: 12),
              Card(
                color: Colors.grey.shade100,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _nombreCodeudorController,
                        decoration:
                            const InputDecoration(labelText: 'Nombre Codeudor'),
                      ),
                      TextFormField(
                        controller: _telefonoCodeudorController,
                        decoration: const InputDecoration(
                            labelText: 'Teléfono Codeudor'),
                        keyboardType: TextInputType.phone,
                      ),
                      TextFormField(
                        controller: _cedulaCodeudorController,
                        decoration:
                            const InputDecoration(labelText: 'Cédula Codeudor'),
                        keyboardType: TextInputType.number,
                      ),
                    ],
                  ),
                ),
              ),

              // ========================================
              // SECCIÓN 5: FOTOS DEL CODEUDOR
              // ========================================
              const SizedBox(height: 24),
              _buildSeccionHeader('📷 Fotos del Codeudor', obligatorio: false),
              const SizedBox(height: 12),
              FotoCaptureWidget(
                etiqueta: 'Cédula Codeudor (Frente)',
                fotoActual: _fotoCedulaCodeudorFrente,
                onFotoCambiada: (f) =>
                    setState(() => _fotoCedulaCodeudorFrente = f),
                icono: Icons.credit_card,
              ),
              const SizedBox(height: 12),
              FotoCaptureWidget(
                etiqueta: 'Cédula Codeudor (Reverso)',
                fotoActual: _fotoCedulaCodeudorReverso,
                onFotoCambiada: (f) =>
                    setState(() => _fotoCedulaCodeudorReverso = f),
                icono: Icons.credit_card,
              ),

              const SizedBox(height: 32),
              BotonGrande(
                text: 'GUARDAR CLIENTE',
                icon: Icons.save,
                isLoading: _isLoading,
                onPressed: _guardar,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSeccionHeader(String titulo,
      {bool obligatorio = false, String? subtitulo}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              titulo,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            if (obligatorio) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  'OBLIGATORIO',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ],
        ),
        if (subtitulo != null) ...[
          const SizedBox(height: 4),
          Text(
            subtitulo,
            style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
                fontStyle: FontStyle.italic),
          ),
        ],
      ],
    );
  }
}
