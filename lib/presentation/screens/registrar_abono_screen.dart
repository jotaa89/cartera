import 'package:carteras/core/utils/formatters.dart';
import 'package:carteras/data/models/prestamo.dart';
import 'package:carteras/presentation/providers/prestamo_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class RegistrarAbonoScreen extends StatefulWidget {
  final Prestamo prestamo;

  const RegistrarAbonoScreen(
      {super.key, required this.prestamo, required String prestamoId});

  @override
  State<RegistrarAbonoScreen> createState() => _RegistrarAbonoScreenState();
}

class _RegistrarAbonoScreenState extends State<RegistrarAbonoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _montoController = TextEditingController();
  final _moraController = TextEditingController(text: '0');
  final _notasController = TextEditingController();

  @override
  void dispose() {
    _montoController.dispose();
    _moraController.dispose();
    _notasController.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    final monto =
        double.tryParse(_montoController.text.replaceAll(',', '')) ?? 0;
    final mora = double.tryParse(_moraController.text.replaceAll(',', '')) ?? 0;
    final notas = _notasController.text.trim();

    final provider = Provider.of<PrestamoProvider>(context, listen: false);
    final exito = await provider.registrarPago(
      widget.prestamo.id,
      monto,
      mora,
      notas.isEmpty ? null : notas,
    );

    if (mounted) {
      if (exito) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pago registrado exitosamente')),
        );
        Navigator.of(context).pop();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(provider.error ?? 'Error al registrar pago'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final saldo = widget.prestamo.saldoPendiente;

    return Scaffold(
      appBar: AppBar(title: const Text('Registrar Abono')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: ListTile(
                  title: const Text('Saldo Pendiente'),
                  trailing: Text(
                    Formatters.formatMoney(saldo),
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _montoController,
                decoration: const InputDecoration(
                  labelText: 'Monto del Abono',
                  prefixText: '\$ ',
                ),
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Requerido';
                  final val = double.tryParse(v.replaceAll(',', ''));
                  if (val == null) return 'Inválido';
                  if (val > saldo) return 'No puede exceder el saldo';
                  if (val <= 0) return 'Debe ser mayor a 0';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _moraController,
                decoration: const InputDecoration(
                  labelText: 'Mora / Interés Extra (Opcional)',
                  prefixText: '\$ ',
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notasController,
                decoration: const InputDecoration(
                  labelText: 'Notas (Opcional)',
                  hintText: 'Ej: Pagó adelantado',
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _guardar,
                style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16)),
                child: const Text('REGISTRAR PAGO'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
