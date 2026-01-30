import 'package:carteras/core/constants/app_constants.dart';
import 'package:carteras/core/utils/formatters.dart';
import 'package:carteras/core/utils/fecha_utils.dart';
import 'package:carteras/data/models/prestamo.dart';
import 'package:carteras/data/repositories/prestamo_repository.dart';
import 'package:carteras/presentation/dialogs/confirmar_renovacion_dialog.dart';
import 'package:carteras/presentation/providers/prestamo_provider.dart';
import 'package:carteras/presentation/widgets/boton_grande.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

class RenovacionScreen extends StatefulWidget {
  final String prestamoId;
  const RenovacionScreen({super.key, required this.prestamoId});

  @override
  State<RenovacionScreen> createState() => _RenovacionScreenState();
}

class _RenovacionScreenState extends State<RenovacionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _abonoController = TextEditingController();

  Prestamo? _prestamo;
  bool _isLoading = true;
  bool _isProcessing = false;

  double _nuevoCapital = 0;

  @override
  void initState() {
    super.initState();
    _cargarPrestamo();
  }

  @override
  void dispose() {
    _abonoController.dispose();
    super.dispose();
  }

  Future<void> _cargarPrestamo() async {
    try {
      final repo = Provider.of<PrestamoRepository>(context, listen: false);
      final p = await repo.getPrestamoById(widget.prestamoId);

      if (mounted) {
        setState(() {
          _prestamo = p;
          _isLoading = false;
        });
        _calcularNuevoCapital();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al cargar préstamo: $e')),
        );
        Navigator.pop(context);
      }
    }
  }

  void _calcularNuevoCapital() {
    if (_prestamo == null) return;

    final abono = double.tryParse(
            _abonoController.text.replaceAll(RegExp(r'[^0-9.]'), '')) ??
        0;

    setState(() {
      _nuevoCapital = _prestamo!.saldoPendiente - abono;
      if (_nuevoCapital < 0) _nuevoCapital = 0;
    });
  }

  Future<void> _procesarRenovacion() async {
    if (!_formKey.currentState!.validate()) return;
    if (_prestamo == null) return;

    final abono = double.tryParse(
            _abonoController.text.replaceAll(RegExp(r'[^0-9.]'), '')) ??
        0;

    if (abono < AppConstants.MIN_ABONO_RENOVACION) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                'El abono mínimo es ${Formatters.formatMoney(AppConstants.MIN_ABONO_RENOVACION)}')),
      );
      return;
    }

    if (abono >= _prestamo!.saldoPendiente) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text(
                'El abono cubre todo el saldo. Use "Registrar Pago" en su lugar.')),
      );
      return;
    }

    // Mostrar diálogo de confirmación
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => ConfirmarRenovacionDialog(
        saldoActual: _prestamo!.saldoPendiente,
        abono: abono,
        saldoNuevo: _nuevoCapital,
        onConfirm: () => Navigator.pop(context, true),
      ),
    );

    if (confirmar != true) return;

    setState(() => _isProcessing = true);

    try {
      final provider = Provider.of<PrestamoProvider>(context, listen: false);

      // Crear el objeto del nuevo préstamo con las condiciones estándar
      final nuevoPrestamo = Prestamo()
        ..capital = _nuevoCapital
        ..saldoPendiente =
            _nuevoCapital * (1 + (AppConstants.TASA_INTERES / 100))
        ..fechaPrestamo = DateTime.now()
        ..fechaVencimiento =
            FechaUtils.calcFechaVenc(DateTime.now(), AppConstants.DIAS_PLAZO)
        ..estado = EstadoPrestamo.activo
        ..clienteId = _prestamo!.clienteId
        ..cobradorId = _prestamo!.cobradorId;

      final success =
          await provider.renovarPrestamo(_prestamo!, nuevoPrestamo, abono);

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Préstamo renovado exitosamente')),
          );
          Navigator.pop(context, true);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content:
                    Text(provider.error ?? 'Error al procesar renovación')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_prestamo == null) {
      return const Scaffold(body: Center(child: Text('Error al cargar')));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Renovar Préstamo')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                color: Colors.orange.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Text('Saldo Pendiente Actual',
                          style: TextStyle(fontSize: 16)),
                      const SizedBox(height: 8),
                      Text(
                        Formatters.formatMoney(_prestamo!.saldoPendiente),
                        style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange.shade900),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _abonoController,
                decoration: const InputDecoration(
                  labelText: 'Abono Inicial',
                  prefixText: '\$ ',
                  helperText: 'Monto a abonar antes de refinanciar',
                  border: OutlineInputBorder(),
                ),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                ],
                onChanged: (_) => _calcularNuevoCapital(),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Requerido';
                  return null;
                },
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    _buildRow('Saldo Actual', _prestamo!.saldoPendiente),
                    const Divider(),
                    _buildRow(
                        '(-) Abono',
                        double.tryParse(_abonoController.text
                                .replaceAll(RegExp(r'[^0-9.]'), '')) ??
                            0,
                        isNegative: true),
                    const Divider(thickness: 2),
                    _buildRow('Nuevo Capital', _nuevoCapital, isBold: true),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              BotonGrande(
                text: 'CONTINUAR RENOVACIÓN',
                icon: Icons.arrow_forward,
                backgroundColor: Colors.orange,
                isLoading: _isProcessing,
                onPressed: _procesarRenovacion,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRow(String label, double amount,
      {bool isNegative = false, bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
        Text(
          '${isNegative ? "- " : ""}${Formatters.formatMoney(amount)}',
          style: TextStyle(
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            color:
                isNegative ? Colors.red : (isBold ? Colors.blue : Colors.black),
            fontSize: isBold ? 18 : 16,
          ),
        ),
      ],
    );
  }
}
