import 'package:carteras/core/utils/formatters.dart';
import 'package:carteras/core/constants/app_constants.dart';
import 'package:carteras/data/models/cliente.dart';
import 'package:carteras/data/models/prestamo.dart';
import 'package:carteras/data/models/usuario.dart';
import 'package:carteras/presentation/providers/auth_provider.dart';
import 'package:carteras/presentation/providers/prestamo_provider.dart';
import 'package:carteras/presentation/widgets/cliente_search_dropdown.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CrearPrestamoScreen extends StatefulWidget {
  const CrearPrestamoScreen({super.key, String? clienteId});

  @override
  State<CrearPrestamoScreen> createState() => _CrearPrestamoScreenState();
}

class _CrearPrestamoScreenState extends State<CrearPrestamoScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controladores
  final _montoController = TextEditingController();
  final _interesController =
      TextEditingController(text: AppConstants.TASA_INTERES.toString());
  final _plazoController = TextEditingController();

  Cliente? _selectedCliente;

  // Variables calculadas
  double _total = 0;
  double _cuota = 0;

  @override
  void initState() {
    super.initState();
    // Escuchar cambios para recalcular en tiempo real
    _montoController.addListener(_calcularValores);
    _interesController.addListener(_calcularValores);
    _plazoController.addListener(_calcularValores);
  }

  @override
  void dispose() {
    _montoController.dispose();
    _interesController.dispose();
    _plazoController.dispose();
    super.dispose();
  }

  void _calcularValores() {
    final monto = double.tryParse(_montoController.text) ?? 0;
    final interes = double.tryParse(_interesController.text) ?? 0;
    final plazo = int.tryParse(_plazoController.text) ?? 0;

    if (monto > 0 && plazo > 0) {
      // Lógica de cálculo:
      // Ganancia = Monto * (Interés / 100)
      // Total = Monto + Ganancia
      // Cuota = Total / Plazo
      final ganancia = monto * (interes / 100);
      final total = monto + ganancia;
      final cuota = total / plazo;

      setState(() {
        _total = total;
        _cuota = cuota;
      });
    } else {
      setState(() {
        _total = 0;
        _cuota = 0;
      });
    }
  }

  Future<void> _guardarPrestamo() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedCliente == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor seleccione un cliente')),
      );
      return;
    }

    // Crear objeto Préstamo
    final prestamo = Prestamo()
      ..capital = double.parse(_montoController.text)
      ..cuotaDiaria = _cuota
      ..saldoPendiente = _total
      ..estado = EstadoPrestamo.activo
      ..fechaInicio = DateTime.now()
      ..fechaVencimiento =
          DateTime.now().add(Duration(days: int.parse(_plazoController.text)));

    prestamo.cliente.value = _selectedCliente;

    try {
      final provider = Provider.of<PrestamoProvider>(context, listen: false);
      await provider.crear(prestamo);

      if (mounted) {
        Navigator.of(context).pop(); // Regresar a la pantalla anterior
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Préstamo creado exitosamente')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al crear préstamo: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading =
        context.select<PrestamoProvider, bool>((p) => p.isLoading);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final isAdmin = authProvider.currentUser?.rol == RolUsuario.admin;

    return Scaffold(
      appBar: AppBar(title: const Text('Crear Préstamo')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClienteSearchDropdown(
                onSelected: (cliente) =>
                    setState(() => _selectedCliente = cliente),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _montoController,
                decoration: const InputDecoration(
                    labelText: 'Monto a Prestar', border: OutlineInputBorder()),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                validator: (v) => v!.isEmpty ? 'Requerido' : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _interesController,
                      readOnly: !isAdmin,
                      decoration: InputDecoration(
                          labelText: 'Interés %',
                          border: const OutlineInputBorder(),
                          filled: !isAdmin,
                          fillColor: !isAdmin ? Colors.grey.shade200 : null),
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      validator: (v) => v!.isEmpty ? 'Requerido' : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _plazoController,
                      decoration: const InputDecoration(
                          labelText: 'Plazo (Días)',
                          border: OutlineInputBorder()),
                      keyboardType: TextInputType.number,
                      validator: (v) => v!.isEmpty ? 'Requerido' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Card(
                color: Colors.blue.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      _buildInfoRow('Total a Pagar:', _total),
                      const Divider(),
                      _buildInfoRow('Cuota Diaria:', _cuota, isBold: true),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: isLoading ? null : _guardarPrestamo,
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Guardar Préstamo'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, double value, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 16)),
        Text(
          Formatters.formatMoney(value),
          style: TextStyle(
            fontSize: 18,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            color: Colors.blue.shade900,
          ),
        ),
      ],
    );
  }
}
