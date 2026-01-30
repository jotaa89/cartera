import 'dart:math';

import 'package:carteras/core/constants/app_constants.dart';
import 'package:carteras/core/utils/fecha_utils.dart';
import 'package:carteras/core/utils/formatters.dart';
import 'package:carteras/core/utils/validators.dart';
import 'package:carteras/data/models/cliente.dart';
import 'package:carteras/data/models/prestamo.dart';
import 'package:carteras/data/models/usuario.dart';
import 'package:carteras/presentation/providers/auth_provider.dart';
import 'package:carteras/presentation/widgets/cliente_search_dropdown.dart';
import 'package:carteras/presentation/widgets/boton_grande.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:carteras/data/repositories/cliente_repository.dart';
import 'package:carteras/data/repositories/prestamo_repository.dart';

class CrearPrestamoScreen extends StatefulWidget {
  final String? clienteId;

  const CrearPrestamoScreen({super.key, this.clienteId});

  @override
  State<CrearPrestamoScreen> createState() => _CrearPrestamoScreenState();
}

class _CrearPrestamoScreenState extends State<CrearPrestamoScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controladores
  final _capitalController = TextEditingController();
  final _diasController =
      TextEditingController(text: AppConstants.DIAS_PLAZO.toString());
  final _tasaController =
      TextEditingController(text: AppConstants.TASA_INTERES.toString());

  // Estado
  Cliente? _selectedCliente;
  late DateTime _fechaInicio;
  TipoPrestamo _tipoPrestamo = TipoPrestamo.diario;
  bool _isLoading = false;
  bool _isInitializing = false;

  // Cálculos
  double _cuotaDiaria = 0;
  DateTime _fechaVenc = DateTime.now();
  double _totalPagar = 0;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _fechaInicio = DateTime(now.year, now.month, now.day);

    // Si viene un clienteId predefinido, intentamos cargarlo
    if (widget.clienteId != null) {
      _isInitializing = true;
      _cargarClienteInicial();
    } else {
      _calcularValores(notify: false);
    }
  }

  Future<void> _cargarClienteInicial() async {
    final clienteRepo = Provider.of<ClienteRepository>(context, listen: false);
    final cliente = await clienteRepo.getClienteById(widget.clienteId!);
    if (mounted) {
      _selectedCliente = cliente;
      _isInitializing = false;
      _calcularValores(notify: false);
      setState(() {});
    }
  }

  @override
  void dispose() {
    _capitalController.dispose();
    _diasController.dispose();
    _tasaController.dispose();
    super.dispose();
  }

  void _calcularValores({bool notify = true}) {
    final capital = double.tryParse(
            _capitalController.text.replaceAll(RegExp(r'[^0-9.]'), '')) ??
        0;
    final dias = int.tryParse(_diasController.text) ?? AppConstants.DIAS_PLAZO;
    final tasa =
        double.tryParse(_tasaController.text) ?? AppConstants.TASA_INTERES;

    if (capital > 0 && dias > 0) {
      final interesTotal = capital * (tasa / 100);
      _totalPagar = capital + interesTotal;
      _cuotaDiaria = _totalPagar / dias;
      _fechaVenc = FechaUtils.calcFechaVenc(_fechaInicio, dias);
    } else {
      _cuotaDiaria = 0;
      _totalPagar = 0;
      _fechaVenc = _fechaInicio;
    }
    if (notify && mounted) setState(() {});
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    if (_selectedCliente == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Debe seleccionar un cliente')),
      );
      return;
    }

    final capital = double.tryParse(
        _capitalController.text.replaceAll(RegExp(r'[^0-9.]'), ''));
    if (capital == null || capital <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('El capital debe ser un número mayor a 0')),
      );
      return;
    }

    // Validar que la fecha de vencimiento sea posterior a la de inicio
    if (!_fechaVenc.isAfter(_fechaInicio)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text(
                'La fecha de vencimiento debe ser posterior a la fecha de inicio')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final user = authProvider.currentUser;
      if (user == null) throw Exception('No hay usuario autenticado');
      final dias = int.parse(_diasController.text);
      final tasa = double.parse(_tasaController.text);

      // Generar ID único (Fallback simple si uuid no está disponible)
      final newId =
          '${DateTime.now().millisecondsSinceEpoch}-${Random().nextInt(1000)}';

      final nuevoPrestamo = Prestamo()
        ..id = newId
        ..codigo = '' // El repositorio se encarga de generar el código P-XXXX
        ..capital = capital
        ..saldoPendiente = _totalPagar
        ..estado = EstadoPrestamo.activo
        ..clienteId = _selectedCliente!.id
        ..cobradorId = _selectedCliente!.cobradorId
        ..tipoPrestamo = _tipoPrestamo
        ..tasaInteres = tasa
        ..cuotaDiaria = _cuotaDiaria
        ..fechaInicio = _fechaInicio
        ..fechaVencimiento = _fechaVenc
        ..diasPlazo = dias;

      // Vinculación Isar
      nuevoPrestamo.cliente.value = _selectedCliente;

      final prestamoRepo =
          Provider.of<PrestamoRepository>(context, listen: false);
      await prestamoRepo.crear(nuevoPrestamo);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Préstamo creado exitosamente')),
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
    final user = Provider.of<AuthProvider>(context).currentUser;

    if (_isInitializing) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Nuevo Préstamo')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Selección de Cliente
              if (user != null)
                ClienteSearchDropdown(
                  cobradorId: user.rol == RolUsuario.admin ? '' : user.id,
                  initialValue: _selectedCliente,
                  onSelected: (cliente) {
                    setState(() => _selectedCliente = cliente);
                  },
                ),
              const SizedBox(height: 16),

              // Capital
              TextFormField(
                controller: _capitalController,
                decoration: const InputDecoration(
                  labelText: 'Capital a prestar',
                  prefixText: '\$ ',
                ),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                ],
                validator: Validators.validarMonto,
                onChanged: (_) => _calcularValores(),
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  // Días Plazo
                  Expanded(
                    child: TextFormField(
                      controller: _diasController,
                      decoration:
                          const InputDecoration(labelText: 'Días Plazo'),
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      onChanged: (_) => _calcularValores(),
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Tasa Interés
                  Expanded(
                    child: TextFormField(
                      controller: _tasaController,
                      decoration: const InputDecoration(labelText: 'Interés %'),
                      keyboardType: TextInputType.number,
                      onChanged: (_) => _calcularValores(),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Tipo de Préstamo
              DropdownButtonFormField<TipoPrestamo>(
                value: _tipoPrestamo,
                decoration: const InputDecoration(labelText: 'Frecuencia'),
                items: TipoPrestamo.values.map((tipo) {
                  return DropdownMenuItem(
                    value: tipo,
                    child: Text(tipo.name.toUpperCase()),
                  );
                }).toList(),
                onChanged: (val) => setState(() => _tipoPrestamo = val!),
              ),
              const SizedBox(height: 24),

              // Resumen Calculado
              Card(
                color: Colors.blue.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _buildResumenRow('Cuota Diaria',
                          Formatters.formatMoney(_cuotaDiaria), true),
                      const Divider(),
                      _buildResumenRow('Total a Pagar',
                          Formatters.formatMoney(_totalPagar), false),
                      const SizedBox(height: 8),
                      _buildResumenRow('Vencimiento',
                          Formatters.formatDate(_fechaVenc), false),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              BotonGrande(
                text: 'Crear Préstamo',
                icon: Icons.save,
                isLoading: _isLoading,
                onPressed: () {
                  _guardar();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResumenRow(String label, String value, bool isBold) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 16)),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            color: isBold ? Colors.blue.shade800 : Colors.black87,
          ),
        ),
      ],
    );
  }
}
