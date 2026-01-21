import 'package:carteras/core/services/excel_service.dart';
import 'package:carteras/core/services/pdf_service.dart';
import 'package:carteras/core/services/sync_service.dart';
import 'package:carteras/data/models/pago.dart';
import 'package:carteras/data/repositories/cliente_repository.dart';
import 'package:carteras/data/repositories/pago_repository.dart';
import 'package:carteras/data/repositories/prestamo_repository.dart';
import 'package:carteras/data/repositories/usuario_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:printing/printing.dart';

class ReporteProvider with ChangeNotifier {
  final SyncService _syncService = SyncService.instance;
  final PagoRepository _pagoRepo = PagoRepository();
  final UsuarioRepository _usuarioRepo = UsuarioRepository();

  // Servicios de exportación
  final PdfService _pdfService = PdfService();
  late final ExcelService _excelService;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _mensajeEstado;
  String? get mensajeEstado => _mensajeEstado;

  // Estado para visualización en UI
  Map<String, dynamic> _resumenDiario = {};
  Map<String, dynamic> get resumenDiario => _resumenDiario;

  List<Pago> _pagosCache = [];

  String? _error;
  String? get error => _error;

  ReporteProvider() {
    _excelService = ExcelService(
      _pagoRepo,
      ClienteRepository(),
      PrestamoRepository(),
      _usuarioRepo,
    );
  }

  /// Carga los datos del reporte para visualizarlos en pantalla
  Future<void> cargarReporteDiario(String cobradorId, DateTime fecha) async {
    _setLoading(true, 'Cargando datos...');
    try {
      await _syncService.syncPagos(cobradorId);
      await _syncService.syncPrestamos(cobradorId);

      final pagos =
          await _pagoRepo.getPagosByCobradorAndFecha(cobradorId, fecha);

      _pagosCache = pagos;

      double totalRecaudado = 0;
      double totalMora = 0;
      for (var p in pagos) {
        totalRecaudado += p.monto;
        totalMora += p.moraExtra;
      }

      _resumenDiario = {
        'totalRecaudado': totalRecaudado,
        'totalMora': totalMora,
        'cantidadPagos': pagos.length,
        'numeroPagos': pagos.length, // Alias para compatibilidad UI
      };
    } catch (e) {
      _error = 'Error cargando reporte: $e';
    } finally {
      _setLoading(false);
    }
  }

  /// Genera y comparte el reporte diario en PDF usando los datos cargados
  Future<void> exportarReporteDiarioPDF(
      String cobradorId, DateTime fecha) async {
    if (_resumenDiario.isEmpty) await cargarReporteDiario(cobradorId, fecha);

    _setLoading(true, 'Generando PDF...');
    try {
      final cobrador = await _usuarioRepo.getUsuario(cobradorId);
      await _pdfService.generarReporteDiaPDF(
        fecha,
        cobrador?.nombre ?? 'Desconocido',
        _resumenDiario,
        _pagosCache,
      );
    } catch (e) {
      _error = 'Error generando reporte: $e';
      debugPrint(_error);
    } finally {
      _setLoading(false);
    }
  }

  /// Genera y comparte el reporte mensual en Excel
  Future<void> exportarReporteMensualExcel(
      String cobradorId, int mes, int anio) async {
    _setLoading(true, 'Sincronizando datos...');
    try {
      await _syncService.syncPagos(cobradorId);

      _setLoading(true, 'Generando Excel...');
      final file =
          await _excelService.exportarReporteMensual(mes, anio, cobradorId);

      // Nota: Sin share_plus, solo guardamos. La UI debería notificar la ruta.
      _mensajeEstado = 'Guardado en: ${file.path}';
      await Future.delayed(const Duration(seconds: 2));
    } catch (e) {
      _error = 'Error exportando Excel: $e';
    } finally {
      _setLoading(false);
    }
  }

  /// Exporta la cartera completa
  Future<void> exportarCarteraExcel(String? cobradorId) async {
    _setLoading(true, 'Sincronizando cartera...');
    try {
      await _syncService.syncClientes(cobradorId);
      await _syncService.syncPrestamos(cobradorId);

      _setLoading(true, 'Generando Excel...');
      final file = await _excelService.exportarCartera(cobradorId);

      _mensajeEstado = 'Guardado en: ${file.path}';
      await Future.delayed(const Duration(seconds: 2));
    } catch (e) {
      _error = 'Error exportando cartera: $e';
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool loading, [String? mensaje]) {
    _isLoading = loading;
    _mensajeEstado = mensaje;
    if (loading) _error = null;
    notifyListeners();
  }
}
