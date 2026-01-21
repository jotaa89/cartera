import 'package:carteras/core/constants/app_constants.dart';
import 'package:carteras/core/utils/fecha_utils.dart';
import 'package:carteras/core/utils/formatters.dart';
import 'package:carteras/data/models/prestamo.dart';
import 'package:carteras/presentation/dialogs/confirmar_renovacion_dialog.dart';
import 'package:carteras/presentation/providers/prestamo_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

class RenovacionScreen extends StatefulWidget {
  const RenovacionScreen({super.key, required Prestamo prestamo});

  @override
  State<RenovacionScreen> createState() => _RenovacionScreenState();
}

class _RenovacionScreenState extends State<RenovacionScreen> {
  final _abonoController = TextEditingController();
  double _nuevoSaldo = 0;
  String? _errorValidacion;
  String? _prestamoId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Obtener ID de los argumentos y cargar préstamo si es necesario
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is String) {
      _prestamoId = args;
      final provider = Provider.of<PrestamoProvider>(context, listen: false);
      if (provider.selectedPrestamo?.id != _prestamoId) {
        provider.loadPrestamoById(_prestamoId!);
      }
    }
  }

  @override
  void dispose() {
    _abonoController.dispose();
    super.dispose();
  }

  void _calcularNuevoSaldo(double saldoActual) {
    final abono = double.tryParse(
            _abonoController.text.replaceAll(RegExp(r'[^0-9]'), '')) ??
        0;
    setState(() {
      _nuevoSaldo = saldoActual - abono;
      if (_nuevoSaldo < 0) _nuevoSaldo = 0;

      // Validaciones en tiempo real
      if (abono < AppConstants.MIN_ABONO_RENOVACION) {
        _errorValidacion =
            'Mínimo ${Formatters.formatMoney(AppConstants.MIN_ABONO_RENOVACION)}';
      } else if (abono >= saldoActual) {
        _errorValidacion = 'El abono debe ser menor al saldo total';
      } else {
        _errorValidacion = null;
      }
    });
  }

  void _onRenovar(BuildContext context, PrestamoProvider provider) {
    final prestamo = provider.selectedPrestamo!;
    final abono = double.tryParse(
            _abonoController.text.replaceAll(RegExp(r'[^0-9]'), '')) ??
        0;

    if (_errorValidacion != null || abono <= 0) return;

    showDialog(
      context: context,
      builder: (ctx) => ConfirmarRenovacionDialog(
        saldoActual: prestamo.saldoPendiente,
        abono: abono,
        saldoNuevo: _nuevoSaldo,
        onConfirm: () async {
          // Calcular condiciones del nuevo préstamo
          final nuevoCapital = _nuevoSaldo;
          final nuevoSaldoConInteres =
              nuevoCapital * (1 + (prestamo.tasaInteres / 100));

          final nuevoPrestamo = Prestamo()
            ..id = DateTime.now().millisecondsSinceEpoch.toString()
            ..codigo = '' // Se genera en repositorio
            ..capital = nuevoCapital
            ..saldoPendiente = nuevoSaldoConInteres
            ..tasaInteres = prestamo.tasaInteres
            ..diasPlazo = prestamo.diasPlazo
            ..cuotaDiaria = nuevoSaldoConInteres / prestamo.diasPlazo
            ..fechaInicio = DateTime.now()
            ..fechaVencimiento =
                FechaUtils.calcFechaVenc(DateTime.now(), prestamo.diasPlazo)
            ..tipoPrestamo = prestamo.tipoPrestamo
            ..estado = EstadoPrestamo.activo
            ..clienteId = prestamo.clienteId
            ..cobradorId = prestamo.cobradorId;

          final success =
              await provider.renovarPrestamo(prestamo, nuevoPrestamo, abono);
          if (mounted) {
            if (success) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('✅ Préstamo renovado exitosamente'),
                  backgroundColor: Colors.green,
                ),
              );
              Navigator.of(context).popUntil((route) => route.isFirst);
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(provider.error ?? 'Error al renovar'),
                  backgroundColor: Colors.red,
                ),
              );
            }
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<PrestamoProvider>(context);
    final prestamo = provider.selectedPrestamo;

    if (provider.isLoading && prestamo == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (prestamo == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Renovación')),
        body: const Center(child: Text('Préstamo no encontrado')),
      );
    }

    // Inicializar nuevo saldo si es la primera carga
    if (_nuevoSaldo == 0 && _abonoController.text.isEmpty) {
      _nuevoSaldo = prestamo.saldoPendiente;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Renovar Préstamo')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const Text('Saldo Pendiente Actual',
                        style: TextStyle(color: Colors.grey)),
                    Text(
                      Formatters.formatMoney(prestamo.saldoPendiente),
                      style: const TextStyle(
                          fontSize: 32, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _abonoController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: 'Abono Inicial',
                prefixText: '\$ ',
                errorText: _errorValidacion,
                helperText:
                    'Mínimo ${Formatters.formatMoney(AppConstants.MIN_ABONO_RENOVACION)}',
              ),
              onChanged: (_) => _calcularNuevoSaldo(prestamo.saldoPendiente),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Nuevo Capital a Financiar:',
                    style: TextStyle(fontSize: 16)),
                Text(
                  Formatters.formatMoney(_nuevoSaldo),
                  style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue),
                ),
              ],
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: (_errorValidacion == null &&
                        _abonoController.text.isNotEmpty &&
                        !provider.isLoading)
                    ? () => _onRenovar(context, provider)
                    : null,
                icon: provider.isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.autorenew),
                label: Text(
                  provider.isLoading ? 'Procesando...' : 'Continuar',
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
