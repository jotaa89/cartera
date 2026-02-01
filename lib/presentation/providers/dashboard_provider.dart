import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:carteras/core/services/isar_service.dart';
import 'package:carteras/data/models/prestamo.dart';
import 'package:carteras/data/models/usuario.dart';
import 'package:carteras/data/models/pago.dart';
import 'package:intl/intl.dart';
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
  List<Map<String, dynamic>> _detallesRecaudoPorCobrador = [];
  List<Map<String, dynamic>> _detallesRecaudoMensual = [];
  String? _error;

  DashboardMetrics get metrics => _metrics;
  bool get isLoading => _isLoading;
  List<Map<String, dynamic>> get detallesPorCobrador => _detallesPorCobrador;
  List<Map<String, dynamic>> get detallesRecaudoPorCobrador =>
      _detallesRecaudoPorCobrador;
  List<Map<String, dynamic>> get detallesRecaudoMensual =>
      _detallesRecaudoMensual;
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

      // Calcular desgloses detallados usando datos locales (Relacionales)
      // Esto habilita la función Premium incluso si estamos online
      await _calculateBreakdowns();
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
      final now = DateTime.now();
      final startOfDay = DateTime(now.year, now.month, now.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));
      final startOfMonth = DateTime(now.year, now.month, 1);
      final endOfMonth = DateTime(now.year, now.month + 1, 1);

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

      // 2. Recaudo Diario (Local)
      final pagosHoy = await isar.pagos
          .filter()
          .fechaBetween(startOfDay, endOfDay)
          .findAll();

      final recaudoDiarioLocal = pagosHoy.fold(0.0, (sum, p) => sum + p.monto);

      // 3. Recaudo Mensual (Local)
      final pagosMes = await isar.pagos
          .filter()
          .fechaBetween(startOfMonth, endOfMonth)
          .findAll();

      final recaudoMensualLocal = pagosMes.fold(0.0, (sum, p) => sum + p.monto);

      // Calcular desgloses
      await _calculateBreakdowns();

      debugPrint(
          '💰 [Dashboard] Dinero en calle calculado (Local): $dineroCalleLocal');

      _metrics = DashboardMetrics(
        dineroEnCalle: dineroCalleLocal,
        recaudoDiario: recaudoDiarioLocal,
        recaudoMensual: recaudoMensualLocal,
      );
    } catch (e) {
      _error = 'Error cargando dashboard local: $e';
      debugPrint('❌ [Dashboard] Error local: $e');
    }
  }

  /// Calcula los desgloses detallados usando Isar (Local)
  /// Permite agrupar por cobrador gracias a las relaciones de Isar.
  Future<void> _calculateBreakdowns() async {
    final Isar isar = await IsarService.instance.isar;
    final usuarios = await isar.usuarios.where().findAll();
    final mapNombres = {for (var u in usuarios) u.id: u.nombre};

    // A. Desglose Dinero en Calle
    final prestamosActivos =
        await isar.prestamos.filter().saldoPendienteGreaterThan(0.1).findAll();

    final Map<String, double> agrupadoCalle = {};
    for (var p in prestamosActivos) {
      agrupadoCalle[p.cobradorId] =
          (agrupadoCalle[p.cobradorId] ?? 0) + p.saldoPendiente;
    }
    _detallesPorCobrador = _mapToSortedList(agrupadoCalle, mapNombres);

    // B. Desglose Recaudo Diario
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final pagosHoy =
        await isar.pagos.filter().fechaBetween(startOfDay, endOfDay).findAll();

    final Map<String, double> agrupadoRecaudo = {};
    for (var p in pagosHoy) {
      await p.prestamo.load(); // Cargar relación para obtener cobrador
      final cobradorId = p.prestamo.value?.cobradorId ?? 'Desconocido';
      agrupadoRecaudo[cobradorId] =
          (agrupadoRecaudo[cobradorId] ?? 0) + p.monto;
    }
    _detallesRecaudoPorCobrador = _mapToSortedList(agrupadoRecaudo, mapNombres);

    // C. Desglose Histórico Mensual (Últimos 6 meses)
    final sixMonthsAgo = DateTime(now.year, now.month - 5, 1);

    final pagosHistoricos =
        await isar.pagos.filter().fechaGreaterThan(sixMonthsAgo).findAll();

    final Map<String, double> agrupadoMes = {};

    for (var p in pagosHistoricos) {
      final key = DateFormat('yyyy-MM').format(p.fecha);
      agrupadoMes[key] = (agrupadoMes[key] ?? 0) + p.monto;
    }

    _detallesRecaudoMensual = agrupadoMes.entries.map((e) {
      final date = DateFormat('yyyy-MM').parse(e.key);
      final monthName = DateFormat('MMMM yyyy', 'es_CO').format(date);
      return {
        'mes': monthName[0].toUpperCase() + monthName.substring(1),
        'monto': e.value,
        'rawDate': date,
      };
    }).toList();

    _detallesRecaudoMensual.sort((a, b) =>
        (b['rawDate'] as DateTime).compareTo(a['rawDate'] as DateTime));
  }

  List<Map<String, dynamic>> _mapToSortedList(
      Map<String, double> agrupado, Map<String, String> nombres) {
    final list = agrupado.entries
        .map((e) => {
              'nombre':
                  nombres[e.key] ?? 'Cobrador (${e.key.substring(0, 4)}..)',
              'monto': e.value,
            })
        .toList();
    list.sort((a, b) => (b['monto'] as double).compareTo(a['monto'] as double));
    return list;
  }
}
