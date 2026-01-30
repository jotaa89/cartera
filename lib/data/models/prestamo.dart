import 'package:carteras/data/models/cliente.dart';
import 'package:carteras/data/models/fast_hash.dart';
import 'package:carteras/data/models/pago.dart';
import 'package:carteras/data/models/renovacion.dart';
import 'package:carteras/data/models/usuario.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Index, Query;
import 'package:isar/isar.dart';

part 'prestamo.g.dart';

enum TipoPrestamo { diario, semanal, quincenal }

enum EstadoPrestamo { activo, completado, renovado, moroso }

@collection
class Prestamo {
  Id get isarId => fastHash(id);

  @Index(unique: true, replace: true)
  late String id;

  @Index(unique: true)
  late String codigo;

  late double capital;

  @Enumerated(EnumType.name)
  late TipoPrestamo tipoPrestamo;

  late double tasaInteres;
  late double cuotaDiaria;

  @Index()
  late DateTime fechaInicio;

  @Index()
  DateTime fechaPrestamo = DateTime.now();

  @Index()
  late DateTime fechaVencimiento;

  late int diasPlazo;
  late double saldoPendiente;

  @Index()
  @Enumerated(EnumType.name)
  late EstadoPrestamo estado;

  String? prestamoPadreId;

  // IDs explícitos para sincronización con Firestore
  @Index()
  late String clienteId;

  @Index()
  late String cobradorId;

  // Relaciones Isar (para uso local en UI)
  final cliente = IsarLink<Cliente>();
  final cobrador = IsarLink<Usuario>();

  @Backlink(to: 'prestamo')
  final pagos = IsarLinks<Pago>();

  @Backlink(to: 'prestamoOriginal')
  final renovacion = IsarLink<Renovacion>();

  DateTime fechaCreacion = DateTime.now();
  DateTime? ultimaActualizacion;

  Prestamo();

  Map<String, dynamic> toFirestore() {
    return {
      'codigo': codigo,
      'capital': capital,
      'tipoPrestamo': tipoPrestamo.name,
      'tasaInteres': tasaInteres,
      'cuotaDiaria': cuotaDiaria,
      'fechaInicio': fechaInicio.toIso8601String(),
      'fechaPrestamo': fechaPrestamo.toIso8601String(),
      'fechaVencimiento': fechaVencimiento.toIso8601String(),
      'diasPlazo': diasPlazo,
      'saldoPendiente': saldoPendiente,
      'estado': estado.name,
      'prestamoPadreId': prestamoPadreId,
      'clienteId': clienteId,
      'cobradorId': cobradorId,
      'fechaCreacion': fechaCreacion.toIso8601String(),
      'ultimaActualizacion': FieldValue.serverTimestamp(),
    };
  }

  factory Prestamo.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    DateTime parseFecha(dynamic value) {
      if (value is Timestamp) return value.toDate();
      if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
      return DateTime.now();
    }

    return Prestamo()
      ..id = doc.id
      ..codigo = data['codigo'] ?? ''
      ..capital = (data['capital'] as num).toDouble()
      ..tipoPrestamo = TipoPrestamo.values.firstWhere(
          (e) => e.name == data['tipoPrestamo'],
          orElse: () => TipoPrestamo.diario)
      ..tasaInteres = (data['tasaInteres'] as num).toDouble()
      ..cuotaDiaria = (data['cuotaDiaria'] as num).toDouble()
      ..fechaInicio = parseFecha(data['fechaInicio'])
      ..fechaPrestamo = parseFecha(data['fechaPrestamo'])
      ..fechaVencimiento = parseFecha(data['fechaVencimiento'])
      ..diasPlazo = data['diasPlazo'] as int
      ..saldoPendiente = (data['saldoPendiente'] as num).toDouble()
      ..estado = EstadoPrestamo.values.firstWhere(
          (e) => e.name == data['estado'],
          orElse: () => EstadoPrestamo.activo)
      ..prestamoPadreId = data['prestamoPadreId']
      ..clienteId = data['clienteId'] ?? ''
      ..cobradorId = data['cobradorId'] ?? ''
      ..fechaCreacion = parseFecha(data['fechaCreacion'])
      ..ultimaActualizacion =
          (data['ultimaActualizacion'] as Timestamp?)?.toDate();
  }
}
