// c:\Users\jemr1\Documents\carteras\lib\presentation\providers\prestamo_provider.dart
import 'package:carteras/data/models/prestamo.dart';
import 'package:carteras/data/repositories/prestamo_repository.dart';
import 'package:carteras/data/repositories/pago_repository.dart';
import 'package:flutter/foundation.dart';

class PrestamoProvider with ChangeNotifier {
  final PrestamoRepository _prestamoRepository = PrestamoRepository();

  List<Prestamo> _prestamos = [];
  List<Prestamo> get prestamos => _prestamos;

  String? _cobradorId;

  Prestamo? _selectedPrestamo;
  Prestamo? get selectedPrestamo => _selectedPrestamo;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _estaDescargando = false;
  bool get estaDescargando => _estaDescargando;

  String? _error;
  String? get error => _error;

  // Variables para recordar el último filtro y poder refrescar tras descarga
  DateTime _lastFecha = DateTime.now();
  String _lastFiltro = 'todos';

  Future<void> loadPrestamosDelDia(
      String cobradorId, DateTime fecha, String filtro) async {
    _cobradorId = cobradorId;
    _lastFecha = fecha;
    _lastFiltro = filtro;
    _isLoading = true;
    _error = null;
    _prestamos = []; // Limpiar lista anterior para evitar confusión visual
    notifyListeners();
    try {
      _prestamos = await _prestamoRepository.listarDelDia(
        cobradorId,
        fecha,
        filtro,
      );
    } catch (e) {
      _error = "Error al cargar los préstamos del día: $e";
      _prestamos = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadPrestamoById(String id) async {
    _isLoading = true;
    notifyListeners();
    _selectedPrestamo = await _prestamoRepository.getPrestamoById(id);
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadPrestamosByCliente(String clienteId) async {
    _isLoading = true;
    _error = null;
    // No notificar al inicio para no parpadear en la pantalla de detalle
    try {
      _prestamos = await _prestamoRepository.getPrestamosByClienteId(clienteId);
    } catch (e) {
      _error = "Error al cargar los préstamos del cliente: $e";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> crear(Prestamo prestamo) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _prestamoRepository.crear(prestamo);
    } catch (e) {
      _error = "Error al crear el préstamo: $e";
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> registrarPago(
      String prestamoId, double monto, double moraExtra, String? notas) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final pagoRepo = PagoRepository();
      await pagoRepo.registrar(prestamoId, monto, moraExtra, notas);

      // On success, optimistically update the UI and refresh data from source.
      if (_selectedPrestamo != null) {
        _selectedPrestamo!.saldoPendiente -= (monto + moraExtra);
        if (_selectedPrestamo!.saldoPendiente <= 0) {
          _selectedPrestamo!.estado = EstadoPrestamo.completado;
        }
        // Refresh the lists and the selected item to get the definitive state
        if (_cobradorId != null) {
          await refreshPrestamosList(_cobradorId!, DateTime.now(), '');
        } else {
          await loadPrestamoById(prestamoId);
        }
      }
      return true; // Indicate success
    } catch (e) {
      _error = "Error al registrar el pago: $e";
      return false; // Indicate failure
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> renovarPrestamo(
      Prestamo prestamoOriginal, Prestamo nuevoPrestamo, double abono) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _prestamoRepository.renovarPrestamo(
          prestamoOriginal, abono, nuevoPrestamo);

      if (_selectedPrestamo != null) {
        _selectedPrestamo!.estado = EstadoPrestamo.renovado;
        if (_cobradorId != null) {
          await refreshPrestamosList(_cobradorId!, DateTime.now(), '');
        }
      }
      return true; // Indicate success
    } catch (e) {
      _error = "Error al renovar el préstamo: $e";
      return false; // Indicate failure
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshPrestamosList(
      String cobradorId, DateTime fecha, String filtro) async {
    await loadPrestamosDelDia(cobradorId, fecha, filtro);
    if (_selectedPrestamo != null) {
      // Recarga también el préstamo seleccionado para actualizar su estado en la pantalla de detalle,
      // si es necesario, solo si el ID sigue siendo el mismo (para evitar errores si el préstamo fue renovado)

      await loadPrestamoById(_selectedPrestamo!.id);
    }
  }

  /// Descarga los préstamos desde Firestore y actualiza el estado local.
  Future<void> descargarPrestamosDesdeNube({String? cobradorId}) async {
    if (_estaDescargando) return;

    _estaDescargando = true;
    notifyListeners();

    try {
      await _prestamoRepository.sincronizarPrestamosDesdeNube(
          cobradorId: cobradorId);

      // Refrescar la lista si tenemos un cobrador seleccionado
      if (_cobradorId != null) {
        await loadPrestamosDelDia(_cobradorId!, _lastFecha, _lastFiltro);
      }
    } catch (e) {
      _error = "Error al descargar préstamos desde la nube: $e";
    } finally {
      _estaDescargando = false;
      notifyListeners();
    }
  }
}
