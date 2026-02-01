import 'package:carteras/core/constants/app_version.dart';
import 'package:carteras/core/services/version_service.dart';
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
                    onTap: () => _mostrarDetalleDineroCalle(context, provider),
                  ),
                  SizedBox(height: 16),
                  _MetricCard(
                    icon: Icons.calendar_today,
                    title: 'Recaudo Diario',
                    value: provider.metrics.recaudoDiario,
                    subtitle: 'Cobrado hoy en todas las rutas',
                    color: Colors.green,
                    onTap: () =>
                        _mostrarDetalleRecaudoDiario(context, provider),
                  ),
                  SizedBox(height: 16),
                  _MetricCard(
                    icon: Icons.calendar_month,
                    title: 'Recaudo Mensual',
                    value: provider.metrics.recaudoMensual,
                    subtitle: 'Acumulado del mes en curso',
                    color: Colors.purple,
                    onTap: () =>
                        _mostrarDetalleRecaudoMensual(context, provider),
                  ),
                ],
              ),
            ),
    );
  }

  void _mostrarDetalleDineroCalle(
      BuildContext context, DashboardProvider provider) {
    // 🔒 VALIDACIÓN DE FLAVOR / VERSIÓN
    if (VersionService.currentVersion != AppVersion.premium) {
      showDialog(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('👑 Función Premium'),
          content: const Text(
              'El desglose detallado por cobrador está disponible solo en la versión Premium.'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(c),
                child: const Text('Entendido'))
          ],
        ),
      );
      return;
    }

    // Lógica Premium: Mostrar detalle
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('💰 Dinero en Calle por Cobrador',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            const Divider(),
            Expanded(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: provider.detallesPorCobrador.length,
                itemBuilder: (context, index) {
                  final item = provider.detallesPorCobrador[index];
                  return ListTile(
                    leading: CircleAvatar(
                      child: Text(item['nombre'].substring(0, 1)),
                    ),
                    title: Text(item['nombre']),
                    trailing: Text(
                      '\$${NumberFormat('#,###').format(item['monto'])}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _mostrarDetalleRecaudoDiario(
      BuildContext context, DashboardProvider provider) {
    // 🔒 VALIDACIÓN DE FLAVOR / VERSIÓN
    if (VersionService.currentVersion != AppVersion.premium) {
      showDialog(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('👑 Función Premium'),
          content: const Text(
              'El desglose de recaudo por cobrador está disponible solo en la versión Premium.'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(c),
                child: const Text('Entendido'))
          ],
        ),
      );
      return;
    }

    // Lógica Premium: Mostrar detalle
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('📅 Recaudo de Hoy por Cobrador',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            const Divider(),
            Expanded(
              child: provider.detallesRecaudoPorCobrador.isEmpty
                  ? const Center(
                      child: Text('No hay recaudos registrados hoy.'))
                  : ListView.builder(
                      shrinkWrap: true,
                      itemCount: provider.detallesRecaudoPorCobrador.length,
                      itemBuilder: (context, index) {
                        final item = provider.detallesRecaudoPorCobrador[index];
                        return ListTile(
                          leading: CircleAvatar(
                            child: Text(item['nombre'].substring(0, 1)),
                          ),
                          title: Text(item['nombre']),
                          trailing: Text(
                            '\$${NumberFormat('#,###').format(item['monto'])}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _mostrarDetalleRecaudoMensual(
      BuildContext context, DashboardProvider provider) {
    // 🔒 VALIDACIÓN DE FLAVOR / VERSIÓN
    if (VersionService.currentVersion != AppVersion.premium) {
      showDialog(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('👑 Función Premium'),
          content: const Text(
              'El historial de recaudo mensual está disponible solo en la versión Premium.'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(c),
                child: const Text('Entendido'))
          ],
        ),
      );
      return;
    }

    // Lógica Premium: Mostrar detalle
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('📅 Historial de Recaudo (Últimos 6 meses)',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            const Divider(),
            Expanded(
              child: provider.detallesRecaudoMensual.isEmpty
                  ? const Center(child: Text('No hay historial disponible.'))
                  : ListView.builder(
                      shrinkWrap: true,
                      itemCount: provider.detallesRecaudoMensual.length,
                      itemBuilder: (context, index) {
                        final item = provider.detallesRecaudoMensual[index];
                        return ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: Colors.purple,
                            child: Icon(Icons.calendar_month,
                                color: Colors.white, size: 20),
                          ),
                          title: Text(item['mes']),
                          trailing: Text(
                            '\$${NumberFormat('#,###').format(item['monto'])}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        );
                      },
                    ),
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
  final VoidCallback? onTap;

  _MetricCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias, // Para que el InkWell respete los bordes
      child: InkWell(
        onTap: onTap,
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
              if (onTap != null) // Indicador visual de que es tocable
                Icon(Icons.chevron_right, color: Colors.grey[400]),
            ],
          ),
        ),
      ),
    );
  }
}
