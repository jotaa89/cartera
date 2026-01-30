// c:/Users/jemr1/Documents/carteras/lib/core/services/excel_service.dart
import 'dart:io';
import 'package:carteras/core/utils/formatters.dart';
import 'package:carteras/data/models/cliente.dart';
import 'package:carteras/data/models/fast_hash.dart';
import 'package:carteras/data/models/prestamo.dart';
import 'package:carteras/data/repositories/cliente_repository.dart';
import 'package:carteras/data/repositories/pago_repository.dart';
import 'package:carteras/data/repositories/prestamo_repository.dart';
import 'package:carteras/data/repositories/usuario_repository.dart';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';

class ExcelService {
  final PagoRepository _pagoRepo;
  final ClienteRepository _clienteRepo;
  final PrestamoRepository _prestamoRepo;
  final UsuarioRepository _usuarioRepo;

  ExcelService(
      this._pagoRepo, this._clienteRepo, this._prestamoRepo, this._usuarioRepo);

  Future<File> exportarReporteMensual(
      int mes, int anio, String cobradorId) async {
    final excel = Excel.createExcel();
    final sheet = excel['Resumen'];

    // Obtener los datos del repositorio
    final cobrador = await _usuarioRepo.getUsuario(cobradorId);
    final totalCobrado =
        await _pagoRepo.calcTotalMesCobrador(cobradorId, mes, anio);
    // TODO: Añadir más estadísticas desde los repositorios (ej. préstamos nuevos, renovaciones)

    // Escribir los encabezados
    sheet.cell(CellIndex.indexByString("A1")).value =
        TextCellValue("Reporte Mensual");
    sheet.cell(CellIndex.indexByString("A2")).value =
        TextCellValue("Mes: $mes/$anio");
    sheet.cell(CellIndex.indexByString("B2")).value =
        TextCellValue("Cobrador: ${cobrador?.nombre ?? 'N/A'}");

    sheet.cell(CellIndex.indexByString("A4")).value = TextCellValue("Concepto");
    sheet.cell(CellIndex.indexByString("B4")).value = TextCellValue("Valor");

    // Llenar los datos
    sheet.cell(CellIndex.indexByString("A5")).value =
        TextCellValue("Total Cobrado");
    sheet.cell(CellIndex.indexByString("B5")).value =
        TextCellValue(Formatters.formatMoney(totalCobrado));

    // Guardar el archivo
    final dir = await getApplicationDocumentsDirectory();
    final path = "${dir.path}/reporte_mensual_$mes-$anio.xlsx";
    final file = File(path);
    final bytes = excel.save();
    if (bytes != null) {
      await file.writeAsBytes(bytes);
    }

    return file;
  }

  Future<File> exportarCartera(String? cobradorId) async {
    final excel = Excel.createExcel();
    final sheet = excel[cobradorId == null ? 'Cartera General' : 'Cartera'];

    // Obtener los datos del repositorio
    List<Cliente> clientes;
    if (cobradorId != null) {
      clientes = await _clienteRepo.getClientesByCobradorId(cobradorId);
    } else {
      clientes = await _clienteRepo
          .getAllClientes(); // Asumiendo que existe este método
    }

    // Escribir los encabezados
    sheet.cell(CellIndex.indexByString("A1")).value =
        TextCellValue("Reporte de Cartera");
    if (cobradorId != null) {
      final cobrador = await _usuarioRepo.getUsuario(cobradorId);
      sheet.cell(CellIndex.indexByString("B1")).value =
          TextCellValue("Cobrador: ${cobrador?.nombre ?? 'N/A'}");
    }

    sheet.cell(CellIndex.indexByString("A3")).value = TextCellValue("Cliente");
    sheet.cell(CellIndex.indexByString("B3")).value =
        TextCellValue("Saldo Pendiente");
    sheet.cell(CellIndex.indexByString("C3")).value = TextCellValue("Teléfono");
    sheet.cell(CellIndex.indexByString("D3")).value =
        TextCellValue("Dirección");
    sheet.cell(CellIndex.indexByString("E3")).value = TextCellValue("Barrio");

    // Llenar los datos
    for (var i = 0; i < clientes.length; i++) {
      final cliente = clientes[i];
      final prestamos = await _prestamoRepo.getPrestamosByClienteId(cliente.id);
      final saldoTotal = prestamos
          .where((p) => p.estado == EstadoPrestamo.activo)
          .fold(0.0, (sum, p) => sum + p.saldoPendiente);

      sheet.cell(CellIndex.indexByString("A${i + 4}")).value =
          TextCellValue(cliente.nombre);
      sheet.cell(CellIndex.indexByString("B${i + 4}")).value =
          TextCellValue(Formatters.formatMoney(saldoTotal)); // Corrected line
      sheet.cell(CellIndex.indexByString("C${i + 4}")).value =
          TextCellValue(cliente.telefono);
      sheet.cell(CellIndex.indexByString("D${i + 4}")).value =
          TextCellValue(cliente.direccion);
      sheet.cell(CellIndex.indexByString("E${i + 4}")).value =
          TextCellValue(cliente.barrio);
    }

    // Autoajustar el ancho de las columnas
    sheet.setColumnAutoFit(0);
    sheet.setColumnAutoFit(1);
    sheet.setColumnAutoFit(2);
    sheet.setColumnAutoFit(3);
    sheet.setColumnAutoFit(4);

    // Guardar el archivo
    final dir = await getApplicationDocumentsDirectory();
    final path = "${dir.path}/cartera.xlsx";
    final file = File(path);
    final bytes = excel.save();
    if (bytes != null) {
      await file.writeAsBytes(bytes);
    }

    return file;
  }
}
