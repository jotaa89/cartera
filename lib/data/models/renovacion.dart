import 'package:carteras/data/models/prestamo.dart';
import 'package:isar/isar.dart';

part 'renovacion.g.dart';

@collection
class Renovacion {
  Id id = Isar.autoIncrement;

  late double abonoRealizado;
  late DateTime fechaRenovacion;
  late double saldoAnterior;
  late double saldoNuevo;

  final prestamoOriginal = IsarLink<Prestamo>();
  final prestamoNuevo = IsarLink<Prestamo>();
}
