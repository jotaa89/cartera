import 'package:cloud_firestore/cloud_firestore.dart' hide Index;
import 'package:carteras/data/models/estado_especial.dart';
import 'package:carteras/data/models/prestamo.dart';
import 'package:carteras/data/models/fast_hash.dart';
import 'package:isar/isar.dart';

part 'cliente.g.dart';

@collection
class Cliente {
  Id get isarId => fastHash(id);

  @Index(unique: true, replace: true)
  String id = '';

  @Index(unique: true)
  String codigo = '';

  @Index(caseSensitive: false)
  String nombre = '';

  @Index(unique: true)
  String cedula = '';

  @Index()
  String telefono = '';

  @Index()
  String cobradorId = '';

  String direccion = '';
  String sector = '';
  String ref1Nombre = '';
  String ref1Tel = '';
  String ref2Nombre = '';
  String ref2Tel = '';
  String? fotoPath;
  String? observaciones;
  late DateTime fechaCreacion = DateTime.now();
  bool activo = true;
  DateTime? ultimaActualizacion;

  @Backlink(to: 'cliente')
  final estadosEsp = IsarLinks<EstadoEspecial>();

  @Backlink(to: 'cliente')
  final prestamos = IsarLinks<Prestamo>();

  Cliente({
    this.activo = true,
    this.nombre = '',
    this.cedula = '',
    this.telefono = '',
    this.direccion = '',
    this.sector = '',
    this.ref1Nombre = '',
    this.ref1Tel = '',
    this.ref2Nombre = '',
    this.ref2Tel = '',
    this.observaciones,
  });

  /// Serializa el objeto para guardar en Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'cobradorId': cobradorId,
      'codigo': codigo,
      'nombre': nombre,
      'cedula': cedula,
      'telefono': telefono,
      'direccion': direccion,
      'sector': sector,
      'ref1Nombre': ref1Nombre,
      'ref1Tel': ref1Tel,
      'ref2Nombre': ref2Nombre,
      'ref2Tel': ref2Tel,
      'fotoPath': fotoPath,
      'observaciones': observaciones,
      'fechaCreacion': fechaCreacion.toIso8601String(),
      'activo': activo,
      'ultimaActualizacion': FieldValue.serverTimestamp(),
    };
  }

  /// Crea una instancia local desde un documento de Firestore
  factory Cliente.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Cliente()
      ..id = doc.id
      ..cobradorId = data['cobradorId'] ?? ''
      ..codigo = data['codigo'] ?? ''
      ..nombre = data['nombre'] ?? ''
      ..cedula = data['cedula'] ?? ''
      ..telefono = data['telefono'] ?? ''
      ..direccion = data['direccion'] ?? ''
      ..sector = data['sector'] ?? ''
      ..ref1Nombre = data['ref1Nombre'] ?? ''
      ..ref1Tel = data['ref1Tel'] ?? ''
      ..ref2Nombre = data['ref2Nombre'] ?? ''
      ..ref2Tel = data['ref2Tel'] ?? ''
      ..fotoPath = data['fotoPath']
      ..observaciones = data['observaciones']
      ..activo = data['activo'] ?? true
      ..fechaCreacion =
          DateTime.tryParse(data['fechaCreacion'] ?? '') ?? DateTime.now()
      ..ultimaActualizacion = DateTime.now();
  }
}
