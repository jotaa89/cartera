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

  // ==========================================
  // DATOS DEL TITULAR (TODOS OBLIGATORIOS)
  // ==========================================
  @Index(caseSensitive: false)
  String nombre = '';
  String telefono = '';

  @Index(unique: true)
  String cedula = '';

  String direccion = '';
  String barrio = '';

  String? cedulaFrenteUrl;
  String? cedulaDorsoUrl;

  // ==========================================
  // DATOS DEL CODEUDOR (TODOS OPCIONALES)
  // ==========================================
  String? nombreCodeudor;
  String? telefonoCodeudor;
  String? cedulaCodeudor;
  String? cedulaCodeudorFrenteUrl;
  String? cedulaCodeudorDorsoUrl;

  // ==========================================
  // REFERENCIAS (MÍNIMO 1 OBLIGATORIA)
  // ==========================================
  // Referencia 1 (OBLIGATORIA)
  String? nombreReferencia1;
  String? telefonoReferencia1;

  // Referencia 2 (OPCIONAL)
  String? nombreReferencia2;
  String? telefonoReferencia2;

  // ==========================================
  // METADATOS
  // ==========================================
  @Index()
  String cobradorId = '';
  bool activo = true;
  late DateTime fechaCreacion = DateTime.now();
  DateTime? ultimaActualizacion;
  String? observaciones;

  @Backlink(to: 'cliente')
  final estadosEsp = IsarLinks<EstadoEspecial>();

  @Backlink(to: 'cliente')
  final prestamos = IsarLinks<Prestamo>();

  Cliente({
    this.activo = true,
    this.nombre = '',
    this.telefono = '',
    this.cedula = '',
    this.direccion = '',
    this.barrio = '',
    this.observaciones,
  });

  // ==========================================
  // MÉTODOS HELPER
  // ==========================================

  /// Verifica si tiene las fotos OBLIGATORIAS
  bool get tieneFotosObligatorias =>
      cedulaFrenteUrl != null &&
      cedulaFrenteUrl!.isNotEmpty &&
      cedulaDorsoUrl != null &&
      cedulaDorsoUrl!.isNotEmpty;

  /// Verifica si tiene al menos una referencia completa
  bool get tieneReferencias =>
      nombreReferencia1 != null &&
      nombreReferencia1!.isNotEmpty &&
      telefonoReferencia1 != null &&
      telefonoReferencia1!.isNotEmpty;

  /// Verifica si tiene datos de codeudor
  bool get tieneCodeudor =>
      nombreCodeudor != null && nombreCodeudor!.isNotEmpty;

  /// Serializa el objeto para guardar en Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'cobradorId': cobradorId,
      'codigo': codigo,
      'nombre': nombre,
      'cedula': cedula,
      'telefono': telefono,
      'direccion': direccion,
      'barrio': barrio,
      'cedulaFrenteUrl': cedulaFrenteUrl,
      'cedulaDorsoUrl': cedulaDorsoUrl,
      'nombreCodeudor': nombreCodeudor,
      'telefonoCodeudor': telefonoCodeudor,
      'cedulaCodeudor': cedulaCodeudor,
      'cedulaCodeudorFrenteUrl': cedulaCodeudorFrenteUrl,
      'cedulaCodeudorDorsoUrl': cedulaCodeudorDorsoUrl,
      'nombreReferencia1': nombreReferencia1,
      'telefonoReferencia1': telefonoReferencia1,
      'nombreReferencia2': nombreReferencia2,
      'telefonoReferencia2': telefonoReferencia2,
      'observaciones': observaciones,
      'fechaCreacion': fechaCreacion.toIso8601String(),
      'activo': activo,
      'ultimaActualizacion': FieldValue.serverTimestamp(),
    };
  }

  /// Crea una instancia local desde un documento de Firestore
  factory Cliente.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    DateTime parseFecha(dynamic value) {
      if (value is Timestamp) return value.toDate();
      if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
      return DateTime.now();
    }

    return Cliente()
      ..id = doc.id
      ..cobradorId = data['cobradorId'] ?? ''
      ..codigo = data['codigo'] ?? ''
      ..nombre = data['nombre'] ?? ''
      ..cedula = data['cedula'] ?? ''
      ..telefono = data['telefono'] ?? ''
      ..direccion = data['direccion'] ?? ''
      ..barrio = data['barrio'] ?? ''
      ..cedulaFrenteUrl = data['cedulaFrenteUrl']
      ..cedulaDorsoUrl = data['cedulaDorsoUrl']
      ..nombreCodeudor = data['nombreCodeudor']
      ..telefonoCodeudor = data['telefonoCodeudor']
      ..cedulaCodeudor = data['cedulaCodeudor']
      ..cedulaCodeudorFrenteUrl = data['cedulaCodeudorFrenteUrl']
      ..cedulaCodeudorDorsoUrl = data['cedulaCodeudorDorsoUrl']
      ..nombreReferencia1 = data['nombreReferencia1']
      ..telefonoReferencia1 = data['telefonoReferencia1']
      ..nombreReferencia2 = data['nombreReferencia2']
      ..telefonoReferencia2 = data['telefonoReferencia2']
      ..observaciones = data['observaciones']
      ..activo = data['activo'] ?? true
      ..fechaCreacion = parseFecha(data['fechaCreacion'])
      ..ultimaActualizacion =
          (data['ultimaActualizacion'] as Timestamp?)?.toDate();
  }
}
