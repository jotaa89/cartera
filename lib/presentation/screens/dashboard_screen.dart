import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import 'package:carteras/presentation/providers/dashboard_provider.dart';

class DashboardScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => DashboardProvider()..loadGlobalMetrics(),
      child: _DashboardContent(),
    );
  }
}

class _DashboardContent extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DashboardProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text('Dashboard Global'),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: () => provider.loadGlobalMetrics(),
          ),
        ],
      ),
      body: provider.isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Column(
                children: [
                  _MetricCard(
                    icon: Icons.attach_money,
                    title: 'Dinero en la Calle',
                    value: provider.metrics.dineroEnCalle,
                    subtitle: 'Total saldo pendiente (Global)',
                    color: Colors.blue,
                  ),
                  SizedBox(height: 16),
                  _MetricCard(
                    icon: Icons.calendar_today,
                    title: 'Recaudo Diario',
                    value: provider.metrics.recaudoDiario,
                    subtitle: 'Cobrado hoy en todas las rutas',
                    color: Colors.green,
                  ),
                  SizedBox(height: 16),
                  _MetricCard(
                    icon: Icons.calendar_month,
                    title: 'Recaudo Mensual',
                    value: provider.metrics.recaudoMensual,
                    subtitle: 'Acumulado del mes en curso',
                    color: Colors.purple,
                  ),
                ],
              ),
            ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final double value;
  final String subtitle;
  final Color color;

  _MetricCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color,
              radius: 30,
              child: Icon(icon, color: Colors.white, size: 30),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  Text(
                    '\$${NumberFormat('#,###').format(value)}',
                    style: TextStyle(
                        fontSize: 24,
                        color: color,
                        fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 4),
                  Text(subtitle,
                      style: TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
