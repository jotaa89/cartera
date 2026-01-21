// c:/Users/jemr1/Documents/carteras/lib/presentation/screens/reportes_screen.dart
import 'package:carteras/presentation/providers/auth_provider.dart';
import 'package:carteras/presentation/providers/reporte_provider.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class ReportesScreen extends StatefulWidget {
  const ReportesScreen({super.key});

  @override
  State<ReportesScreen> createState() => _ReportesScreenState();
}

class _ReportesScreenState extends State<ReportesScreen> {
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _cargarReporte();
    });
  }

  void _cargarReporte() {
    final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
    if (user != null) {
      Provider.of<ReporteProvider>(context, listen: false)
          .cargarReporteDiario(user.id, _selectedDate);
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
      _cargarReporte();
    }
  }

  @override
  Widget build(BuildContext context) {
    final reporteProvider = Provider.of<ReporteProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final resumen = reporteProvider.resumenDiario;
    final moneyFormat =
        NumberFormat.currency(locale: 'es_CO', symbol: '\$', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reportes'),
        actions: [
          if (!reporteProvider.isLoading)
            IconButton(
              icon: const Icon(Icons.picture_as_pdf),
              onPressed: resumen.isEmpty
                  ? null
                  : () {
                      reporteProvider.exportarReporteDiarioPDF(
                          authProvider.currentUser!.id, _selectedDate);
                    },
              tooltip: 'Exportar a PDF',
            ),
        ],
      ),
      body: Column(
        children: [
          ListTile(
            title: const Text('Fecha del Reporte'),
            subtitle:
                Text(DateFormat.yMMMMEEEEd('es_CO').format(_selectedDate)),
            trailing: const Icon(Icons.calendar_today),
            onTap: () => _selectDate(context),
          ),
          const Divider(),
          if (reporteProvider.isLoading)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else if (reporteProvider.error != null)
            Expanded(child: Center(child: Text(reporteProvider.error!)))
          else
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildResumenCard(
                      'Total Cobrado',
                      moneyFormat.format(resumen['totalCobrado'] ?? 0),
                      Icons.attach_money,
                      Colors.green),
                  _buildResumenCard(
                      'Número de Pagos',
                      (resumen['numeroPagos'] ?? 0).toString(),
                      Icons.receipt,
                      Colors.blue),
                  _buildResumenCard(
                      'Total Mora Cobrada',
                      moneyFormat.format(resumen['totalMora'] ?? 0),
                      Icons.warning,
                      Colors.orange),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildResumenCard(
      String title, String value, IconData icon, Color color) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: color, size: 40),
        title: Text(title),
        trailing: Text(
          value,
          style: Theme.of(context)
              .textTheme
              .headlineSmall
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
