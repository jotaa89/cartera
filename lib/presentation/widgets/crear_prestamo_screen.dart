// c:/Users/jemr1/Documents/carteras/lib/presentation/screens/crear_prestamo_screen.dart
import 'package:carteras/data/models/cliente.dart';
import 'package:carteras/data/models/prestamo.dart';
import 'package:carteras/presentation/providers/auth_provider.dart';
import 'package:carteras/presentation/providers/prestamo_provider.dart';
import 'package:carteras/presentation/widgets/cliente_search_dropdown.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class CrearPrestamoScreen extends StatefulWidget {
  final int? clienteId;
  const CrearPrestamoScreen({super.key, this.clienteId});

  @override
  State<CrearPrestamoScreen> createState() => _CrearPrestamoScreenState();
}

class _CrearPrestamoScreenState extends State<CrearPrestamoScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  Cliente? _selectedCliente;
  final _capitalController = TextEditingController();
  double _capital = 0;
  int _diasPlazo = 25;
  double _tasaInteres = 25.0;

  @override
  void initState() {
    super.initState();
    _capitalController.addListener(() {
      setState(() {
        _capital = double.tryParse(_capitalController.text) ?? 0;
      });
    });
  }

  @override
  void dispose() {
    _capitalController.dispose();
    super.dispose();
  }

  double get _cuotaDiaria {
    if (_capital <= 0 || _diasPlazo <= 0) return 0;
    return (_capital * (1 + (_tasaInteres / 100))) / _diasPlazo;
  }

  Future<void> _guardarPrestamo() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final cobrador = authProvider.currentUser;

    if (cobrador == null) {
      // Manejar error
      setState(() => _isLoading = false);
      return;
    }

    final nuevoPrestamo = Prestamo()
      ..cliente.value = _selectedCliente
      ..cobrador.value = cobrador
      ..capital = _capital
      ..tasaInteres = _tasaInteres
      ..diasPlazo = _diasPlazo
      ..cuotaDiaria = _cuotaDiaria
      ..saldoPendiente = _capital * (1 + (_tasaInteres / 100))
      ..fechaInicio = DateTime.now()
      // TODO: Usar FechaUtils para calcular fecha de vencimiento excluyendo festivos/domingos
      ..fechaVencimiento = DateTime.now().add(Duration(days: _diasPlazo))
      ..estado = EstadoPrestamo.activo
      ..tipoPrestamo = TipoPrestamo.diario;

    try {
      await Provider.of<PrestamoProvider>(context, listen: false)
          .crear(nuevoPrestamo);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Préstamo creado con éxito')),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al crear el préstamo: $e')),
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
    final moneyFormat =
        NumberFormat.currency(locale: 'es_CO', symbol: '\$', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(title: const Text('Crear Nuevo Préstamo')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16.0),
                children: [
                  ClienteSearchDropdown(
                    onSelected: (cliente) =>
                        setState(() => _selectedCliente = cliente),
                    validator: (cliente) =>
                        cliente == null ? 'Debe seleccionar un cliente.' : null,
                    cobradorId: '',
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _capitalController,
                    decoration: const InputDecoration(
                        labelText: 'Monto del Capital', prefixText: '\$ '),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      final val = double.tryParse(value ?? '');
                      if (val == null) return 'Ingrese un monto válido.';
                      if (val < 50000) return 'El capital mínimo es \$50,000.';
                      if (val > 10000000)
                        return 'El capital máximo es \$10,000,000.';
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                  _buildInfoCalculado(
                    'Cuota Diaria:',
                    moneyFormat.format(_cuotaDiaria),
                  ),
                  const SizedBox(height: 12),
                  _buildInfoCalculado(
                    'Total a Pagar:',
                    moneyFormat.format(_capital * (1 + (_tasaInteres / 100))),
                  ),
                  const SizedBox(height: 12),
                  _buildInfoCalculado(
                    'Fecha de Vencimiento:',
                    DateFormat('dd/MM/yyyy')
                        .format(DateTime.now().add(Duration(days: _diasPlazo))),
                  ),
                  const Divider(height: 32),
                  ElevatedButton.icon(
                    onPressed: _guardarPrestamo,
                    icon: const Icon(Icons.save),
                    label: const Text('Crear Préstamo'),
                    style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16)),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildInfoCalculado(String label, String value) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: textTheme.titleMedium),
        Text(
          value,
          style: textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ],
    );
  }
}
