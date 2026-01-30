import 'package:carteras/core/utils/formatters.dart';
import 'package:carteras/data/models/prestamo.dart';
import 'package:carteras/data/repositories/prestamo_repository.dart';
import 'package:carteras/presentation/providers/prestamo_provider.dart';
import 'package:carteras/presentation/widgets/boton_grande.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

class RegistrarAbonoScreen extends StatefulWidget {
  const RegistrarAbonoScreen({super.key});

  @override
  State<RegistrarAbonoScreen> createState() => _RegistrarAbonoScreenState();
}

class _RegistrarAbonoScreenState extends State<RegistrarAbonoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _montoController = TextEditingController();
  final _moraController = TextEditingController();
  final _notasController = TextEditingController();

  String? _prestamoId;
  Prestamo? _prestamo;
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_prestamoId == null) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is String) {
        _prestamoId = args;
        _cargarPrestamo();
      } else {
        // Si no hay argumentos válidos, volver atrás
        Future.microtask(() => Navigator.pop(context));
      }
    }
  }

  @override
  void dispose() {
    _montoController.dispose();
    _moraController.dispose();
    _notasController.dispose();
    super.dispose();
  }

  Future<void> _cargarPrestamo() async {
    try {
      final repo = Provider.of<PrestamoRepository>(context, listen: false);
      final p = await repo.getPrestamoById(_prestamoId!);

      if (mounted) {
        setState(() {
          _prestamo = p;
          _isLoading = false;

          // Sugerir la cuota diaria o el saldo restante si es menor
          if (p != null) {
            double sugerido = p.cuotaDiaria;
            if (sugerido > p.saldoPendiente) sugerido = p.saldoPendiente;
            _montoController.text =
                sugerido.toStringAsFixed(2).replaceAll(RegExp(r'\.00$'), '');
          }
        });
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

  Future<void> _guardarPago() async {
    if (!_formKey.currentState!.validate()) return;
    if (_prestamo == null) return;

    final monto = double.tryParse(
            _montoController.text.replaceAll(RegExp(r'[^0-9.]'), '')) ??
        0;
    final mora = double.tryParse(
            _moraController.text.replaceAll(RegExp(r'[^0-9.]'), '')) ??
        0;
    final notas = _notasController.text.trim();

    if (monto <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('El monto debe ser mayor a 0')),
      );
      return;
    }

    if (monto > _prestamo!.saldoPendiente) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('El monto no puede superar el saldo pendiente')),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final provider = Provider.of<PrestamoProvider>(context, listen: false);
      final success = await provider.registrarPago(
        _prestamoId!,
        monto,
        mora,
        notas.isEmpty ? null : notas,
      );

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Pago registrado exitosamente')),
          );
          Navigator.pop(context, true); // Retorna true para indicar éxito
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text(provider.error ?? 'Error al registrar pago')),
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
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading)
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (_prestamo == null)
      return const Scaffold(body: Center(child: Text('Error al cargar')));

    return Scaffold(
      appBar: AppBar(title: const Text('Registrar Abono')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                color: Colors.blue.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text('Saldo Pendiente',
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Text(Formatters.formatMoney(_prestamo!.saldoPendiente),
                          style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue.shade900)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _montoController,
                decoration: const InputDecoration(
                    labelText: 'Monto a Abonar',
                    prefixText: '\$ ',
                    border: OutlineInputBorder()),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                ],
                validator: (v) => (v == null || v.isEmpty) ? 'Requerido' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _moraController,
                decoration: const InputDecoration(
                    labelText: 'Mora / Interés Extra (Opcional)',
                    prefixText: '\$ ',
                    border: OutlineInputBorder()),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notasController,
                decoration: const InputDecoration(
                    labelText: 'Notas (Opcional)',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.note)),
                maxLines: 2,
              ),
              const SizedBox(height: 32),
              BotonGrande(
                text: 'REGISTRAR PAGO',
                icon: Icons.save_alt,
                isLoading: _isSaving,
                onPressed: _guardarPago,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
