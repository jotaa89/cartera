// c:/Users/jemr1/Documents/carteras/lib/presentation/screens/renovacion_screen.dart
import 'package:carteras/core/utils/fecha_utils.dart';
import 'package:carteras/core/router/app_router.dart';
import 'package:carteras/data/models/prestamo.dart';
import 'package:carteras/presentation/dialogs/confirmar_renovacion_dialog.dart';
import 'package:carteras/presentation/providers/prestamo_provider.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

const double MIN_ABONO_RENOVACION = 10000.0;

class RenovacionScreen extends StatefulWidget {
  final Prestamo prestamo;
  const RenovacionScreen({super.key, required this.prestamo});

  @override
  State<RenovacionScreen> createState() => _RenovacionScreenState();
}

class _RenovacionScreenState extends State<RenovacionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _abonoController = TextEditingController();
  double _abono = 0;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _abonoController.addListener(() {
      setState(() {
        _abono = double.tryParse(_abonoController.text) ?? 0;
      });
    });
  }

  @override
  void dispose() {
    _abonoController.dispose();
    super.dispose();
  }

  Future<void> _confirmarRenovacion() async {
    if (!_formKey.currentState!.validate()) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => ConfirmarRenovacionDialog(
        saldoActual: widget.prestamo.saldoPendiente,
        abono: _abono,
        saldoNuevo: widget.prestamo.saldoPendiente - _abono,
        onConfirm: () {},
      ),
    );

    if (confirm == true) {
      setState(() => _isLoading = true);
      try {
        final saldoNuevo = widget.prestamo.saldoPendiente - _abono;
        final nuevoCapital = saldoNuevo;
        final tasa = widget.prestamo.tasaInteres;
        final nuevoSaldoConInteres = nuevoCapital * (1 + (tasa / 100));

        final nuevoPrestamo = Prestamo()
          ..id = DateTime.now().millisecondsSinceEpoch.toString() // ID temporal
          ..codigo = '' // Se genera en repositorio
          ..capital = nuevoCapital
          ..saldoPendiente = nuevoSaldoConInteres
          ..tasaInteres = tasa
          ..diasPlazo = widget.prestamo.diasPlazo
          ..cuotaDiaria = nuevoSaldoConInteres / widget.prestamo.diasPlazo
          ..fechaInicio = DateTime.now()
          ..fechaVencimiento = FechaUtils.calcFechaVenc(
              DateTime.now(), widget.prestamo.diasPlazo)
          ..tipoPrestamo = widget.prestamo.tipoPrestamo
          ..estado = EstadoPrestamo.activo
          ..clienteId = widget.prestamo.clienteId
          ..cobradorId = widget.prestamo.cobradorId;

        await Provider.of<PrestamoProvider>(context, listen: false)
            .renovarPrestamo(widget.prestamo, nuevoPrestamo, _abono);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Préstamo renovado con éxito')),
          );
          Navigator.of(context)
              .pushNamedAndRemoveUntil(AppRoutes.home, (route) => false);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error al renovar: $e')),
          );
        }
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final moneyFormat =
        NumberFormat.currency(locale: 'es_CO', symbol: '\$', decimalDigits: 0);
    final saldoNuevo = widget.prestamo.saldoPendiente - _abono;

    return Scaffold(
      appBar: AppBar(title: const Text('Renovar Préstamo')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16.0),
                children: [
                  ListTile(
                    title: const Text('Saldo Pendiente Actual'),
                    trailing: Text(
                      moneyFormat.format(widget.prestamo.saldoPendiente),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _abonoController,
                    decoration: const InputDecoration(
                      labelText: 'Abono para Renovación',
                      prefixText: '\$ ',
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      final val = double.tryParse(value ?? '');
                      if (val == null) return 'Ingrese un monto válido.';
                      if (val < MIN_ABONO_RENOVACION)
                        return 'El abono mínimo es ${moneyFormat.format(MIN_ABONO_RENOVACION)}.';
                      if (val > widget.prestamo.saldoPendiente)
                        return 'El abono no puede superar el saldo.';
                      return null;
                    },
                  ),
                  const Divider(height: 32),
                  ListTile(
                    title: const Text('Capital del Nuevo Préstamo'),
                    trailing: Text(
                      moneyFormat.format(saldoNuevo),
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: _confirmarRenovacion,
                    icon: const Icon(Icons.sync),
                    label: const Text('Confirmar Renovación'),
                    style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16)),
                  ),
                ],
              ),
            ),
    );
  }
}
