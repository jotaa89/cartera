import 'package:carteras/data/models/cliente.dart';
import 'package:carteras/data/models/fast_hash.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Index;
import 'package:isar/isar.dart';

part 'estado_especial.g.dart';

enum TipoEstadoEspecial {
  noPaga,
  ausente,
  rechazado,
  seguimiento,
  otro,
  noEncontrado,
  promesa,
  telefonoApagado,
  enfermo,
  mudado,
}

@collection
class EstadoEspecial {
  Id get isarId => fastHash(id);

  @Index(unique: true, replace: true)
  late String id;

  @Index()
  late String clienteId;

  final cliente = IsarLink<Cliente>();

  @Enumerated(EnumType.name)
  late TipoEstadoEspecial tipo;

  String? notas;

  late DateTime fechaCreacion;

  EstadoEspecial();

  Map<String, dynamic> toFirestore() {
    return {
      'clienteId': clienteId,
      'tipo': tipo.name,
      'notas': notas,
      'fechaCreacion': fechaCreacion.toIso8601String(),
    };
  }

  factory EstadoEspecial.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return EstadoEspecial()
      ..id = doc.id
      ..clienteId = data['clienteId'] ?? ''
      ..tipo = TipoEstadoEspecial.values.firstWhere(
          (e) => e.name == data['tipo'],
          orElse: () => TipoEstadoEspecial.otro)
      ..notas = data['notas']
      ..fechaCreacion =
          DateTime.tryParse(data['fechaCreacion'] ?? '') ?? DateTime.now();
  }
}
