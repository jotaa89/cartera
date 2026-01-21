import 'package:carteras/data/models/prestamo.dart';
import 'package:isar/isar.dart';

import 'fast_hash.dart';

part 'pago.g.dart';

@collection
class Pago {
  Id get isarId => fastHash(id);

  @Index(unique: true, replace: true)
  late String id;

  @Index()
  late DateTime fecha;

  late double monto;
  double moraExtra = 0.0;
  String? notas;
  bool sincronizado = false;

  final prestamo = IsarLink<Prestamo>();

  Pago(
      {required this.fecha,
      required this.monto,
      this.moraExtra = 0.0,
      this.notas});
}
