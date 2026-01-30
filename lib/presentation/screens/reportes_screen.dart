import 'package:carteras/core/utils/formatters.dart';
import 'package:carteras/data/models/usuario.dart';
import 'package:carteras/presentation/providers/auth_provider.dart';
import 'package:carteras/presentation/providers/reporte_provider.dart';
import 'package:carteras/presentation/providers/usuario_provider.dart';
import 'package:flutter/material.dart';
import 'package:carteras/presentation/widgets/sync_indicator.dart';
import 'package:provider/provider.dart';

class ReportesScreen extends StatefulWidget {
  const ReportesScreen({super.key});

  @override
  State<ReportesScreen> createState() => _ReportesScreenState();
}

class _ReportesScreenState extends State<ReportesScreen> {
  DateTime _fechaSeleccionada = DateTime.now();
  String _tipoReporte = 'diario'; // diario, mensual, cartera
  String? _selectedCobradorId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      if (authProvider.currentUser?.rol == RolUsuario.admin) {
        Provider.of<UsuarioProvider>(context, listen: false).loadUsuarios();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final reporteProvider = Provider.of<ReporteProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final usuario = authProvider.currentUser;
    final esAdmin = usuario?.rol == RolUsuario.admin;

    if (usuario == null) return const SizedBox.shrink();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reportes y Exportación'),
        actions: const [
          SyncIndicator(),
        ],
      ),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (esAdmin) ...[
                  _buildFiltroCobrador(context),
                  const SizedBox(height: 16),
                ],
                // Selector de Tipo
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'diario', label: Text('Diario')),
                    ButtonSegment(value: 'mensual', label: Text('Mensual')),
                    ButtonSegment(value: 'cartera', label: Text('Cartera')),
                  ],
                  selected: {_tipoReporte},
                  onSelectionChanged: (Set<String> newSelection) {
                    setState(() {
                      _tipoReporte = newSelection.first;
                    });
                  },
                ),
                const SizedBox(height: 24),

                // Controles según tipo
                if (_tipoReporte == 'diario') ...[
                  _buildDatePicker(context),
                  const SizedBox(height: 16),
                  const Text(
                    'Genera un PDF con el resumen de cobros, moras y gastos del día seleccionado.',
                    style: TextStyle(color: Colors.grey),
                  ),
                ] else if (_tipoReporte == 'mensual') ...[
                  // Selector de mes simplificado (podría ser un dropdown)
                  ListTile(
                    title: Text(
                        "Mes: ${Formatters.formatDate(_fechaSeleccionada).substring(3)}"),
                    trailing: const Icon(Icons.calendar_month),
                    onTap: () => _pickDate(
                        context), // Reutilizamos picker por simplicidad
                  ),
                  const Text(
                    'Genera un Excel con el consolidado de todo el mes.',
                    style: TextStyle(color: Colors.grey),
                  ),
                ] else ...[
                  const Text(
                    'Genera un Excel con el estado actual de todos los clientes y sus saldos.',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],

                const Spacer(),

                if (reporteProvider.error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: Text(
                      reporteProvider.error!,
                      style: const TextStyle(color: Colors.red),
                      textAlign: TextAlign.center,
                    ),
                  ),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _tipoReporte == 'diario'
                          ? Colors.red.shade700
                          : Colors.green.shade700,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    icon: Icon(_getButtonIcon()),
                    label: Text(_getButtonText(),
                        style: const TextStyle(fontSize: 16)),
                    onPressed: () {
                      // Determinar el ID del cobrador a usar
                      String targetId = usuario.id;
                      if (esAdmin) {
                        final usuarioProvider = Provider.of<UsuarioProvider>(
                            context,
                            listen: false);
                        // Usar seleccionado, o el primero de la lista, o fallback al admin
                        targetId = _selectedCobradorId ??
                            (usuarioProvider.usuarios.isNotEmpty
                                ? usuarioProvider.usuarios.first.id
                                : usuario.id);
                      }

                      if (_tipoReporte == 'diario') {
                        reporteProvider.exportarReporteDiarioPDF(
                            targetId, _fechaSeleccionada);
                      } else if (_tipoReporte == 'mensual') {
                        reporteProvider.exportarReporteMensualExcel(targetId,
                            _fechaSeleccionada.month, _fechaSeleccionada.year);
                      } else {
                        reporteProvider.exportarCarteraExcel(targetId);
                      }
                    },
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),

          // Overlay de Carga
          if (reporteProvider.isLoading)
            Container(
              color: Colors.black54,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(color: Colors.white),
                    const SizedBox(height: 16),
                    Text(
                      reporteProvider.mensajeEstado ?? 'Procesando...',
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDatePicker(BuildContext context) {
    return InkWell(
      onTap: () => _pickDate(context),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              Formatters.formatDate(_fechaSeleccionada),
              style: const TextStyle(fontSize: 16),
            ),
            const Icon(Icons.calendar_today),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _fechaSeleccionada,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _fechaSeleccionada) {
      setState(() {
        _fechaSeleccionada = picked;
      });
    }
  }

  String _getButtonText() {
    switch (_tipoReporte) {
      case 'diario':
        return 'Exportar PDF';
      case 'mensual':
        return 'Exportar Excel Mensual';
      case 'cartera':
        return 'Exportar Cartera Completa';
      default:
        return 'Exportar';
    }
  }

  IconData _getButtonIcon() {
    return _tipoReporte == 'diario' ? Icons.picture_as_pdf : Icons.table_view;
  }

  Widget _buildFiltroCobrador(BuildContext context) {
    final usuarioProvider = Provider.of<UsuarioProvider>(context);

    // Calcular valor visual (si es null, intentar mostrar el primero por defecto)
    String? valorDropdown = _selectedCobradorId;
    if (valorDropdown == null && usuarioProvider.usuarios.isNotEmpty) {
      valorDropdown = usuarioProvider.usuarios.first.id;
    }

    // Verificar que el valor exista en la lista actual
    if (valorDropdown != null &&
        !usuarioProvider.usuarios.any((u) => u.id == valorDropdown)) {
      valorDropdown = null;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true,
          value: valorDropdown,
          hint: const Text('Seleccione un cobrador'),
          items: usuarioProvider.usuarios.map((u) {
            return DropdownMenuItem(value: u.id, child: Text(u.nombre));
          }).toList(),
          onChanged: (v) => setState(() => _selectedCobradorId = v),
        ),
      ),
    );
  }
}
