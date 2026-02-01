import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:carteras/core/services/isar_service.dart';
import 'package:carteras/data/models/prestamo.dart';
import 'package:carteras/data/models/usuario.dart';
import 'package:isar/isar.dart';

class DashboardMetrics {
  final double dineroEnCalle;
  final double recaudoDiario;
  final double recaudoMensual;

  DashboardMetrics({
    this.dineroEnCalle = 0,
    this.recaudoDiario = 0,
    this.recaudoMensual = 0,
  });
}

class DashboardProvider extends ChangeNotifier {
  DashboardMetrics _metrics = DashboardMetrics();
  bool _isLoading = false;
  List<Map<String, dynamic>> _detallesPorCobrador = [];
  String? _error;

  DashboardMetrics get metrics => _metrics;
  bool get isLoading => _isLoading;
  List<Map<String, dynamic>> get detallesPorCobrador => _detallesPorCobrador;
  String? get error => _error;

  Future<void> loadGlobalMetrics() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final firestore = FirebaseFirestore.instance;
      final now = DateTime.now();

      // 1. Dinero en la Calle (Global)
      // Suma de saldoPendiente de todos los préstamos activos en la nube
      final prestamosQuery = firestore
          .collection('prestamos')
          .where('estado', isEqualTo: 'activo');

      final dineroCalleSnapshot =
          await prestamosQuery.aggregate(sum('saldoPendiente')).get();
      final dineroCalle = dineroCalleSnapshot.getSum('saldoPendiente') ?? 0.0;

      // ⚠️ FALLBACK: Si Firebase dice 0, verificamos Isar
      if (dineroCalle == 0) {
        debugPrint(
            '⚠️ Dashboard: Firebase retornó 0. Intentando cálculo local (Isar)...');
        await _loadFromIsar();
        return;
      }

      // 2. Recaudo Diario (Global)
      // Suma de pagos realizados hoy por cualquier cobrador
      final startOfDay = DateTime(now.year, now.month, now.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      final pagosDiariosQuery = firestore
          .collection('pagos')
          .where('fechaPago',
              isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
          .where('fechaPago', isLessThan: Timestamp.fromDate(endOfDay));

      final recaudoDiarioSnapshot =
          await pagosDiariosQuery.aggregate(sum('monto')).get();
      final recaudoDiario = recaudoDiarioSnapshot.getSum('monto') ?? 0.0;

      // 3. Recaudo Mensual (Global)
      final startOfMonth = DateTime(now.year, now.month, 1);
      final endOfMonth = DateTime(now.year, now.month + 1, 1);

      final pagosMensualesQuery = firestore
          .collection('pagos')
          .where('fechaPago',
              isGreaterThanOrEqualTo: Timestamp.fromDate(startOfMonth))
          .where('fechaPago', isLessThan: Timestamp.fromDate(endOfMonth));

      final recaudoMensualSnapshot =
          await pagosMensualesQuery.aggregate(sum('monto')).get();
      final recaudoMensual = recaudoMensualSnapshot.getSum('monto') ?? 0.0;

      _metrics = DashboardMetrics(
        dineroEnCalle: dineroCalle.toDouble(),
        recaudoDiario: recaudoDiario.toDouble(),
        recaudoMensual: recaudoMensual.toDouble(),
      );
    } catch (e) {
      _error = 'Error cargando dashboard: $e';
      debugPrint(_error);
      // CORRECCIÓN: Si falla Firebase (por internet o permisos), forzamos carga local
      debugPrint('⚠️ Fallo en Cloud. Intentando carga local...');
      await _loadFromIsar();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadFromIsar() async {
    try {
      final Isar isar = await IsarService.instance.isar;
      debugPrint('📊 [Dashboard] Calculando métricas locales desde Isar...');

      // 1. Dinero en Calle (Local)
      // CAMBIO: Filtramos por saldoPendiente > 0 en lugar de estado.
      // Esto es más seguro y cubre préstamos activos y vencidos.
      final prestamosActivos = await isar.prestamos
          .filter()
          .saldoPendienteGreaterThan(0.1) // Ignoramos residuos menores a 0.1
          .findAll();

      // Calcular total
      final dineroCalleLocal =
          prestamosActivos.fold(0.0, (sum, p) => sum + p.saldoPendiente);

      // Calcular desglose por cobrador (Feature Premium)
      final usuarios = await isar.usuarios.where().findAll();
      final mapNombres = {for (var u in usuarios) u.id: u.nombre};
      final Map<String, double> agrupado = {};

      for (var p in prestamosActivos) {
        agrupado[p.cobradorId] =
            (agrupado[p.cobradorId] ?? 0) + p.saldoPendiente;
      }

      _detallesPorCobrador = agrupado.entries.map((e) {
        return {
          'nombre':
              mapNombres[e.key] ?? 'Cobrador (${e.key.substring(0, 4)}..)',
          'monto': e.value,
        };
      }).toList();
      // Ordenar de mayor a menor deuda
      _detallesPorCobrador.sort(
          (a, b) => (b['monto'] as double).compareTo(a['monto'] as double));

      debugPrint(
          '💰 [Dashboard] Dinero en calle calculado (Local): $dineroCalleLocal');

      _metrics = DashboardMetrics(
        dineroEnCalle: dineroCalleLocal,
        recaudoDiario:
            0, // No podemos calcular esto sin el modelo de Pagos en Isar
        recaudoMensual: 0,
      );
    } catch (e) {
      _error = 'Error cargando dashboard local: $e';
      debugPrint('❌ [Dashboard] Error local: $e');
    }
  }
}
