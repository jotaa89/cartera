// c:/Users/jemr1/Documents/carteras/lib/core/services/pdf_service.dart

import 'package:carteras/data/models/pago.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class PdfService {
  Future<void> generarReporteDiaPDF(DateTime fecha, String nombreCobrador,
      Map<String, dynamic> resumen, List<Pago> pagos) async {
    final pdf = pw.Document();
    final moneyFormat =
        NumberFormat.currency(locale: 'es_CO', symbol: '\$', decimalDigits: 0);

    // TODO: Cargar un logo real desde los assets
    // final logo = pw.MemoryImage((await rootBundle.load('assets/images/logo.png')).buffer.asUint8List());

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.letter,
        header: (context) => _buildHeader(context, fecha, nombreCobrador),
        build: (context) => [
          _buildResumen(resumen, moneyFormat),
          pw.SizedBox(height: 20),
          _buildTablaPagos(pagos, moneyFormat),
        ],
        footer: (context) => _buildFooter(context),
      ),
    );

    await Printing.sharePdf(
        bytes: await pdf.save(),
        filename:
            'reporte_diario_${DateFormat('yyyy-MM-dd').format(fecha)}.pdf');
  }

  pw.Widget _buildHeader(
      pw.Context context, DateTime fecha, String nombreCobrador) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('Reporte Diario de Cobros',
            style: pw.Theme.of(context).header2),
        pw.Text('Fecha: ${DateFormat('dd/MM/yyyy').format(fecha)}'),
        pw.Text('Cobrador: $nombreCobrador'),
        pw.Divider(thickness: 1, height: 20),
      ],
    );
  }

  pw.Widget _buildResumen(Map<String, dynamic> resumen, NumberFormat format) {
    return pw.Table.fromTextArray(
      cellAlignment: pw.Alignment.centerLeft,
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
      cellStyle: const pw.TextStyle(fontSize: 10),
      data: <List<String>>[
        <String>['Concepto', 'Valor'],
        <String>['Total Cobrado', format.format(resumen['totalCobrado'] ?? 0)],
        <String>['Número de Pagos', (resumen['numeroPagos'] ?? 0).toString()],
        <String>['Total Mora', format.format(resumen['totalMora'] ?? 0)],
      ],
    );
  }

  pw.Widget _buildTablaPagos(List<Pago> pagos, NumberFormat format) {
    return pw.Table.fromTextArray(
      headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
      cellPadding: const pw.EdgeInsets.all(4),
      data: <List<String>>[
        <String>['Cliente', 'Monto', 'Mora', 'Total'],
        ...pagos.map((pago) => [
              pago.prestamo.value?.cliente.value?.nombre ?? 'N/A',
              format.format(pago.monto),
              format.format(pago.moraExtra),
              format.format(pago.monto + pago.moraExtra),
            ]),
      ],
    );
  }

  pw.Widget _buildFooter(pw.Context context) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
            'Generado el ${DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now())}'),
        pw.Text('Página ${context.pageNumber} de ${context.pagesCount}',
            style: pw.Theme.of(context).defaultTextStyle),
      ],
    );
  }
}
