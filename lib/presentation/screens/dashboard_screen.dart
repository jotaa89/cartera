import 'package:carteras/presentation/providers/dashboard_provider.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    // Cargar datos al iniciar la pantalla
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<DashboardProvider>(context, listen: false)
          .loadGlobalMetrics();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<DashboardProvider>(context);
    final metrics = provider.metrics;
    final isLoading = provider.isLoading;
    final currencyFormat =
        NumberFormat.currency(symbol: '\$', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Global'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => provider.loadGlobalMetrics(),
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => provider.loadGlobalMetrics(),
              child: ListView(
                padding: const EdgeInsets.all(16.0),
                children: [
                  if (provider.error != null)
                    Card(
                      color: Colors.red.shade50,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(
                          provider.error!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                    ),
                  _buildMetricCard(
                    context,
                    title: 'Dinero en la Calle',
                    subtitle: 'Total saldo pendiente (Global)',
                    value: currencyFormat.format(metrics.dineroEnCalle),
                    icon: Icons.monetization_on,
                    color: Colors.blue,
                  ),
                  const SizedBox(height: 16),
                  _buildMetricCard(
                    context,
                    title: 'Recaudo Diario',
                    subtitle: 'Cobrado hoy en todas las rutas',
                    value: currencyFormat.format(metrics.recaudoDiario),
                    icon: Icons.today,
                    color: Colors.green,
                  ),
                  const SizedBox(height: 16),
                  _buildMetricCard(
                    context,
                    title: 'Recaudo Mensual',
                    subtitle: 'Acumulado del mes en curso',
                    value: currencyFormat.format(metrics.recaudoMensual),
                    icon: Icons.calendar_month,
                    color: Colors.purple,
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildMetricCard(BuildContext context,
      {required String title,
      required String subtitle,
      required String value,
      required IconData icon,
      required Color color}) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: color, size: 40),
                Text(
                  value,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
