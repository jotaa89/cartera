import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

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
  String? _error;

  DashboardMetrics get metrics => _metrics;
  bool get isLoading => _isLoading;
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
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
