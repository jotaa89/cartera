// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'prestamo.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetPrestamoCollection on Isar {
  IsarCollection<Prestamo> get prestamos => this.collection();
}

const PrestamoSchema = CollectionSchema(
  name: r'Prestamo',
  id: 4990525605904692032,
  properties: {
    r'capital': PropertySchema(
      id: 0,
      name: r'capital',
      type: IsarType.double,
    ),
    r'clienteId': PropertySchema(
      id: 1,
      name: r'clienteId',
      type: IsarType.string,
    ),
    r'cobradorId': PropertySchema(
      id: 2,
      name: r'cobradorId',
      type: IsarType.string,
    ),
    r'codigo': PropertySchema(
      id: 3,
      name: r'codigo',
      type: IsarType.string,
    ),
    r'cuotaDiaria': PropertySchema(
      id: 4,
      name: r'cuotaDiaria',
      type: IsarType.double,
    ),
    r'diasPlazo': PropertySchema(
      id: 5,
      name: r'diasPlazo',
      type: IsarType.long,
    ),
    r'estado': PropertySchema(
      id: 6,
      name: r'estado',
      type: IsarType.string,
      enumMap: _PrestamoestadoEnumValueMap,
    ),
    r'fechaCreacion': PropertySchema(
      id: 7,
      name: r'fechaCreacion',
      type: IsarType.dateTime,
    ),
    r'fechaInicio': PropertySchema(
      id: 8,
      name: r'fechaInicio',
      type: IsarType.dateTime,
    ),
    r'fechaPrestamo': PropertySchema(
      id: 9,
      name: r'fechaPrestamo',
      type: IsarType.dateTime,
    ),
    r'fechaVencimiento': PropertySchema(
      id: 10,
      name: r'fechaVencimiento',
      type: IsarType.dateTime,
    ),
    r'id': PropertySchema(
      id: 11,
      name: r'id',
      type: IsarType.string,
    ),
    r'prestamoPadreId': PropertySchema(
      id: 12,
      name: r'prestamoPadreId',
      type: IsarType.string,
    ),
    r'saldoPendiente': PropertySchema(
      id: 13,
      name: r'saldoPendiente',
      type: IsarType.double,
    ),
    r'tasaInteres': PropertySchema(
      id: 14,
      name: r'tasaInteres',
      type: IsarType.double,
    ),
    r'tipoPrestamo': PropertySchema(
      id: 15,
      name: r'tipoPrestamo',
      type: IsarType.string,
      enumMap: _PrestamotipoPrestamoEnumValueMap,
    ),
    r'ultimaActualizacion': PropertySchema(
      id: 16,
      name: r'ultimaActualizacion',
      type: IsarType.dateTime,
    )
  },
  estimateSize: _prestamoEstimateSize,
  serialize: _prestamoSerialize,
  deserialize: _prestamoDeserialize,
  deserializeProp: _prestamoDeserializeProp,
  idName: r'isarId',
  indexes: {
    r'id': IndexSchema(
      id: -3268401673993471357,
      name: r'id',
      unique: true,
      replace: true,
      properties: [
        IndexPropertySchema(
          name: r'id',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    ),
    r'codigo': IndexSchema(
      id: 2475659939796141935,
      name: r'codigo',
      unique: true,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'codigo',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    ),
    r'fechaInicio': IndexSchema(
      id: -8943925949262073739,
      name: r'fechaInicio',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'fechaInicio',
          type: IndexType.value,
          caseSensitive: false,
        )
      ],
    ),
    r'fechaPrestamo': IndexSchema(
      id: 5659624929976488533,
      name: r'fechaPrestamo',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'fechaPrestamo',
          type: IndexType.value,
          caseSensitive: false,
        )
      ],
    ),
    r'fechaVencimiento': IndexSchema(
      id: -6579740327436128811,
      name: r'fechaVencimiento',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'fechaVencimiento',
          type: IndexType.value,
          caseSensitive: false,
        )
      ],
    ),
    r'estado': IndexSchema(
      id: -4800696143246816208,
      name: r'estado',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'estado',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    ),
    r'clienteId': IndexSchema(
      id: 8548357859431292524,
      name: r'clienteId',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'clienteId',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    ),
    r'cobradorId': IndexSchema(
      id: 4235954768282383728,
      name: r'cobradorId',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'cobradorId',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    )
  },
  links: {
    r'cliente': LinkSchema(
      id: -4956709140924257911,
      name: r'cliente',
      target: r'Cliente',
      single: true,
    ),
    r'cobrador': LinkSchema(
      id: 6357918592552113208,
      name: r'cobrador',
      target: r'Usuario',
      single: true,
    ),
    r'pagos': LinkSchema(
      id: -1866747813547122605,
      name: r'pagos',
      target: r'Pago',
      single: false,
      linkName: r'prestamo',
    ),
    r'renovacion': LinkSchema(
      id: 7783517940237254620,
      name: r'renovacion',
      target: r'Renovacion',
      single: true,
      linkName: r'prestamoOriginal',
    )
  },
  embeddedSchemas: {},
  getId: _prestamoGetId,
  getLinks: _prestamoGetLinks,
  attach: _prestamoAttach,
  version: '3.1.0+1',
);

int _prestamoEstimateSize(
  Prestamo object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.clienteId.length * 3;
  bytesCount += 3 + object.cobradorId.length * 3;
  bytesCount += 3 + object.codigo.length * 3;
  bytesCount += 3 + object.estado.name.length * 3;
  bytesCount += 3 + object.id.length * 3;
  {
    final value = object.prestamoPadreId;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.tipoPrestamo.name.length * 3;
  return bytesCount;
}

void _prestamoSerialize(
  Prestamo object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeDouble(offsets[0], object.capital);
  writer.writeString(offsets[1], object.clienteId);
  writer.writeString(offsets[2], object.cobradorId);
  writer.writeString(offsets[3], object.codigo);
  writer.writeDouble(offsets[4], object.cuotaDiaria);
  writer.writeLong(offsets[5], object.diasPlazo);
  writer.writeString(offsets[6], object.estado.name);
  writer.writeDateTime(offsets[7], object.fechaCreacion);
  writer.writeDateTime(offsets[8], object.fechaInicio);
  writer.writeDateTime(offsets[9], object.fechaPrestamo);
  writer.writeDateTime(offsets[10], object.fechaVencimiento);
  writer.writeString(offsets[11], object.id);
  writer.writeString(offsets[12], object.prestamoPadreId);
  writer.writeDouble(offsets[13], object.saldoPendiente);
  writer.writeDouble(offsets[14], object.tasaInteres);
  writer.writeString(offsets[15], object.tipoPrestamo.name);
  writer.writeDateTime(offsets[16], object.ultimaActualizacion);
}

Prestamo _prestamoDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = Prestamo();
  object.capital = reader.readDouble(offsets[0]);
  object.clienteId = reader.readString(offsets[1]);
  object.cobradorId = reader.readString(offsets[2]);
  object.codigo = reader.readString(offsets[3]);
  object.cuotaDiaria = reader.readDouble(offsets[4]);
  object.diasPlazo = reader.readLong(offsets[5]);
  object.estado =
      _PrestamoestadoValueEnumMap[reader.readStringOrNull(offsets[6])] ??
          EstadoPrestamo.activo;
  object.fechaCreacion = reader.readDateTime(offsets[7]);
  object.fechaInicio = reader.readDateTime(offsets[8]);
  object.fechaPrestamo = reader.readDateTime(offsets[9]);
  object.fechaVencimiento = reader.readDateTime(offsets[10]);
  object.id = reader.readString(offsets[11]);
  object.prestamoPadreId = reader.readStringOrNull(offsets[12]);
  object.saldoPendiente = reader.readDouble(offsets[13]);
  object.tasaInteres = reader.readDouble(offsets[14]);
  object.tipoPrestamo =
      _PrestamotipoPrestamoValueEnumMap[reader.readStringOrNull(offsets[15])] ??
          TipoPrestamo.diario;
  object.ultimaActualizacion = reader.readDateTimeOrNull(offsets[16]);
  return object;
}

P _prestamoDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readDouble(offset)) as P;
    case 1:
      return (reader.readString(offset)) as P;
    case 2:
      return (reader.readString(offset)) as P;
    case 3:
      return (reader.readString(offset)) as P;
    case 4:
      return (reader.readDouble(offset)) as P;
    case 5:
      return (reader.readLong(offset)) as P;
    case 6:
      return (_PrestamoestadoValueEnumMap[reader.readStringOrNull(offset)] ??
          EstadoPrestamo.activo) as P;
    case 7:
      return (reader.readDateTime(offset)) as P;
    case 8:
      return (reader.readDateTime(offset)) as P;
    case 9:
      return (reader.readDateTime(offset)) as P;
    case 10:
      return (reader.readDateTime(offset)) as P;
    case 11:
      return (reader.readString(offset)) as P;
    case 12:
      return (reader.readStringOrNull(offset)) as P;
    case 13:
      return (reader.readDouble(offset)) as P;
    case 14:
      return (reader.readDouble(offset)) as P;
    case 15:
      return (_PrestamotipoPrestamoValueEnumMap[
              reader.readStringOrNull(offset)] ??
          TipoPrestamo.diario) as P;
    case 16:
      return (reader.readDateTimeOrNull(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

const _PrestamoestadoEnumValueMap = {
  r'activo': r'activo',
  r'completado': r'completado',
  r'renovado': r'renovado',
  r'moroso': r'moroso',
};
const _PrestamoestadoValueEnumMap = {
  r'activo': EstadoPrestamo.activo,
  r'completado': EstadoPrestamo.completado,
  r'renovado': EstadoPrestamo.renovado,
  r'moroso': EstadoPrestamo.moroso,
};
const _PrestamotipoPrestamoEnumValueMap = {
  r'diario': r'diario',
  r'semanal': r'semanal',
  r'quincenal': r'quincenal',
};
const _PrestamotipoPrestamoValueEnumMap = {
  r'diario': TipoPrestamo.diario,
  r'semanal': TipoPrestamo.semanal,
  r'quincenal': TipoPrestamo.quincenal,
};

Id _prestamoGetId(Prestamo object) {
  return object.isarId;
}

List<IsarLinkBase<dynamic>> _prestamoGetLinks(Prestamo object) {
  return [object.cliente, object.cobrador, object.pagos, object.renovacion];
}

void _prestamoAttach(IsarCollection<dynamic> col, Id id, Prestamo object) {
  object.cliente.attach(col, col.isar.collection<Cliente>(), r'cliente', id);
  object.cobrador.attach(col, col.isar.collection<Usuario>(), r'cobrador', id);
  object.pagos.attach(col, col.isar.collection<Pago>(), r'pagos', id);
  object.renovacion
      .attach(col, col.isar.collection<Renovacion>(), r'renovacion', id);
}

extension PrestamoByIndex on IsarCollection<Prestamo> {
  Future<Prestamo?> getById(String id) {
    return getByIndex(r'id', [id]);
  }

  Prestamo? getByIdSync(String id) {
    return getByIndexSync(r'id', [id]);
  }

  Future<bool> deleteById(String id) {
    return deleteByIndex(r'id', [id]);
  }

  bool deleteByIdSync(String id) {
    return deleteByIndexSync(r'id', [id]);
  }

  Future<List<Prestamo?>> getAllById(List<String> idValues) {
    final values = idValues.map((e) => [e]).toList();
    return getAllByIndex(r'id', values);
  }

  List<Prestamo?> getAllByIdSync(List<String> idValues) {
    final values = idValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'id', values);
  }

  Future<int> deleteAllById(List<String> idValues) {
    final values = idValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'id', values);
  }

  int deleteAllByIdSync(List<String> idValues) {
    final values = idValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'id', values);
  }

  Future<Id> putById(Prestamo object) {
    return putByIndex(r'id', object);
  }

  Id putByIdSync(Prestamo object, {bool saveLinks = true}) {
    return putByIndexSync(r'id', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllById(List<Prestamo> objects) {
    return putAllByIndex(r'id', objects);
  }

  List<Id> putAllByIdSync(List<Prestamo> objects, {bool saveLinks = true}) {
    return putAllByIndexSync(r'id', objects, saveLinks: saveLinks);
  }

  Future<Prestamo?> getByCodigo(String codigo) {
    return getByIndex(r'codigo', [codigo]);
  }

  Prestamo? getByCodigoSync(String codigo) {
    return getByIndexSync(r'codigo', [codigo]);
  }

  Future<bool> deleteByCodigo(String codigo) {
    return deleteByIndex(r'codigo', [codigo]);
  }

  bool deleteByCodigoSync(String codigo) {
    return deleteByIndexSync(r'codigo', [codigo]);
  }

  Future<List<Prestamo?>> getAllByCodigo(List<String> codigoValues) {
    final values = codigoValues.map((e) => [e]).toList();
    return getAllByIndex(r'codigo', values);
  }

  List<Prestamo?> getAllByCodigoSync(List<String> codigoValues) {
    final values = codigoValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'codigo', values);
  }

  Future<int> deleteAllByCodigo(List<String> codigoValues) {
    final values = codigoValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'codigo', values);
  }

  int deleteAllByCodigoSync(List<String> codigoValues) {
    final values = codigoValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'codigo', values);
  }

  Future<Id> putByCodigo(Prestamo object) {
    return putByIndex(r'codigo', object);
  }

  Id putByCodigoSync(Prestamo object, {bool saveLinks = true}) {
    return putByIndexSync(r'codigo', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByCodigo(List<Prestamo> objects) {
    return putAllByIndex(r'codigo', objects);
  }

  List<Id> putAllByCodigoSync(List<Prestamo> objects, {bool saveLinks = true}) {
    return putAllByIndexSync(r'codigo', objects, saveLinks: saveLinks);
  }
}

extension PrestamoQueryWhereSort on QueryBuilder<Prestamo, Prestamo, QWhere> {
  QueryBuilder<Prestamo, Prestamo, QAfterWhere> anyIsarId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterWhere> anyFechaInicio() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'fechaInicio'),
      );
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterWhere> anyFechaPrestamo() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'fechaPrestamo'),
      );
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterWhere> anyFechaVencimiento() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'fechaVencimiento'),
      );
    });
  }
}

extension PrestamoQueryWhere on QueryBuilder<Prestamo, Prestamo, QWhereClause> {
  QueryBuilder<Prestamo, Prestamo, QAfterWhereClause> isarIdEqualTo(Id isarId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: isarId,
        upper: isarId,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterWhereClause> isarIdNotEqualTo(
      Id isarId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: isarId, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: isarId, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: isarId, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: isarId, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterWhereClause> isarIdGreaterThan(
      Id isarId,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: isarId, includeLower: include),
      );
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterWhereClause> isarIdLessThan(Id isarId,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: isarId, includeUpper: include),
      );
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterWhereClause> isarIdBetween(
    Id lowerIsarId,
    Id upperIsarId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: lowerIsarId,
        includeLower: includeLower,
        upper: upperIsarId,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterWhereClause> idEqualTo(String id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'id',
        value: [id],
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterWhereClause> idNotEqualTo(String id) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'id',
              lower: [],
              upper: [id],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'id',
              lower: [id],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'id',
              lower: [id],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'id',
              lower: [],
              upper: [id],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterWhereClause> codigoEqualTo(
      String codigo) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'codigo',
        value: [codigo],
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterWhereClause> codigoNotEqualTo(
      String codigo) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'codigo',
              lower: [],
              upper: [codigo],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'codigo',
              lower: [codigo],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'codigo',
              lower: [codigo],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'codigo',
              lower: [],
              upper: [codigo],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterWhereClause> fechaInicioEqualTo(
      DateTime fechaInicio) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'fechaInicio',
        value: [fechaInicio],
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterWhereClause> fechaInicioNotEqualTo(
      DateTime fechaInicio) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'fechaInicio',
              lower: [],
              upper: [fechaInicio],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'fechaInicio',
              lower: [fechaInicio],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'fechaInicio',
              lower: [fechaInicio],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'fechaInicio',
              lower: [],
              upper: [fechaInicio],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterWhereClause> fechaInicioGreaterThan(
    DateTime fechaInicio, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'fechaInicio',
        lower: [fechaInicio],
        includeLower: include,
        upper: [],
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterWhereClause> fechaInicioLessThan(
    DateTime fechaInicio, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'fechaInicio',
        lower: [],
        upper: [fechaInicio],
        includeUpper: include,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterWhereClause> fechaInicioBetween(
    DateTime lowerFechaInicio,
    DateTime upperFechaInicio, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'fechaInicio',
        lower: [lowerFechaInicio],
        includeLower: includeLower,
        upper: [upperFechaInicio],
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterWhereClause> fechaPrestamoEqualTo(
      DateTime fechaPrestamo) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'fechaPrestamo',
        value: [fechaPrestamo],
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterWhereClause> fechaPrestamoNotEqualTo(
      DateTime fechaPrestamo) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'fechaPrestamo',
              lower: [],
              upper: [fechaPrestamo],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'fechaPrestamo',
              lower: [fechaPrestamo],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'fechaPrestamo',
              lower: [fechaPrestamo],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'fechaPrestamo',
              lower: [],
              upper: [fechaPrestamo],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterWhereClause> fechaPrestamoGreaterThan(
    DateTime fechaPrestamo, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'fechaPrestamo',
        lower: [fechaPrestamo],
        includeLower: include,
        upper: [],
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterWhereClause> fechaPrestamoLessThan(
    DateTime fechaPrestamo, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'fechaPrestamo',
        lower: [],
        upper: [fechaPrestamo],
        includeUpper: include,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterWhereClause> fechaPrestamoBetween(
    DateTime lowerFechaPrestamo,
    DateTime upperFechaPrestamo, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'fechaPrestamo',
        lower: [lowerFechaPrestamo],
        includeLower: includeLower,
        upper: [upperFechaPrestamo],
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterWhereClause> fechaVencimientoEqualTo(
      DateTime fechaVencimiento) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'fechaVencimiento',
        value: [fechaVencimiento],
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterWhereClause>
      fechaVencimientoNotEqualTo(DateTime fechaVencimiento) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'fechaVencimiento',
              lower: [],
              upper: [fechaVencimiento],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'fechaVencimiento',
              lower: [fechaVencimiento],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'fechaVencimiento',
              lower: [fechaVencimiento],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'fechaVencimiento',
              lower: [],
              upper: [fechaVencimiento],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterWhereClause>
      fechaVencimientoGreaterThan(
    DateTime fechaVencimiento, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'fechaVencimiento',
        lower: [fechaVencimiento],
        includeLower: include,
        upper: [],
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterWhereClause> fechaVencimientoLessThan(
    DateTime fechaVencimiento, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'fechaVencimiento',
        lower: [],
        upper: [fechaVencimiento],
        includeUpper: include,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterWhereClause> fechaVencimientoBetween(
    DateTime lowerFechaVencimiento,
    DateTime upperFechaVencimiento, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'fechaVencimiento',
        lower: [lowerFechaVencimiento],
        includeLower: includeLower,
        upper: [upperFechaVencimiento],
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterWhereClause> estadoEqualTo(
      EstadoPrestamo estado) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'estado',
        value: [estado],
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterWhereClause> estadoNotEqualTo(
      EstadoPrestamo estado) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'estado',
              lower: [],
              upper: [estado],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'estado',
              lower: [estado],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'estado',
              lower: [estado],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'estado',
              lower: [],
              upper: [estado],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterWhereClause> clienteIdEqualTo(
      String clienteId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'clienteId',
        value: [clienteId],
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterWhereClause> clienteIdNotEqualTo(
      String clienteId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'clienteId',
              lower: [],
              upper: [clienteId],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'clienteId',
              lower: [clienteId],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'clienteId',
              lower: [clienteId],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'clienteId',
              lower: [],
              upper: [clienteId],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterWhereClause> cobradorIdEqualTo(
      String cobradorId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'cobradorId',
        value: [cobradorId],
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterWhereClause> cobradorIdNotEqualTo(
      String cobradorId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'cobradorId',
              lower: [],
              upper: [cobradorId],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'cobradorId',
              lower: [cobradorId],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'cobradorId',
              lower: [cobradorId],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'cobradorId',
              lower: [],
              upper: [cobradorId],
              includeUpper: false,
            ));
      }
    });
  }
}

extension PrestamoQueryFilter
    on QueryBuilder<Prestamo, Prestamo, QFilterCondition> {
  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> capitalEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'capital',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> capitalGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'capital',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> capitalLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'capital',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> capitalBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'capital',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> clienteIdEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'clienteId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> clienteIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'clienteId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> clienteIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'clienteId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> clienteIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'clienteId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> clienteIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'clienteId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> clienteIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'clienteId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> clienteIdContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'clienteId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> clienteIdMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'clienteId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> clienteIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'clienteId',
        value: '',
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition>
      clienteIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'clienteId',
        value: '',
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> cobradorIdEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'cobradorId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> cobradorIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'cobradorId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> cobradorIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'cobradorId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> cobradorIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'cobradorId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> cobradorIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'cobradorId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> cobradorIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'cobradorId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> cobradorIdContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'cobradorId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> cobradorIdMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'cobradorId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> cobradorIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'cobradorId',
        value: '',
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition>
      cobradorIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'cobradorId',
        value: '',
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> codigoEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'codigo',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> codigoGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'codigo',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> codigoLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'codigo',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> codigoBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'codigo',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> codigoStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'codigo',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> codigoEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'codigo',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> codigoContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'codigo',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> codigoMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'codigo',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> codigoIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'codigo',
        value: '',
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> codigoIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'codigo',
        value: '',
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> cuotaDiariaEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'cuotaDiaria',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition>
      cuotaDiariaGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'cuotaDiaria',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> cuotaDiariaLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'cuotaDiaria',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> cuotaDiariaBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'cuotaDiaria',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> diasPlazoEqualTo(
      int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'diasPlazo',
        value: value,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> diasPlazoGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'diasPlazo',
        value: value,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> diasPlazoLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'diasPlazo',
        value: value,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> diasPlazoBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'diasPlazo',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> estadoEqualTo(
    EstadoPrestamo value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'estado',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> estadoGreaterThan(
    EstadoPrestamo value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'estado',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> estadoLessThan(
    EstadoPrestamo value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'estado',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> estadoBetween(
    EstadoPrestamo lower,
    EstadoPrestamo upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'estado',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> estadoStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'estado',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> estadoEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'estado',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> estadoContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'estado',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> estadoMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'estado',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> estadoIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'estado',
        value: '',
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> estadoIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'estado',
        value: '',
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> fechaCreacionEqualTo(
      DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'fechaCreacion',
        value: value,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition>
      fechaCreacionGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'fechaCreacion',
        value: value,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> fechaCreacionLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'fechaCreacion',
        value: value,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> fechaCreacionBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'fechaCreacion',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> fechaInicioEqualTo(
      DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'fechaInicio',
        value: value,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition>
      fechaInicioGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'fechaInicio',
        value: value,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> fechaInicioLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'fechaInicio',
        value: value,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> fechaInicioBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'fechaInicio',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> fechaPrestamoEqualTo(
      DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'fechaPrestamo',
        value: value,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition>
      fechaPrestamoGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'fechaPrestamo',
        value: value,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> fechaPrestamoLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'fechaPrestamo',
        value: value,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> fechaPrestamoBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'fechaPrestamo',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition>
      fechaVencimientoEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'fechaVencimiento',
        value: value,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition>
      fechaVencimientoGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'fechaVencimiento',
        value: value,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition>
      fechaVencimientoLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'fechaVencimiento',
        value: value,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition>
      fechaVencimientoBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'fechaVencimiento',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> idEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> idGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'id',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> idLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'id',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> idBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'id',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> idStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'id',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> idEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'id',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> idContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'id',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> idMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'id',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> idIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: '',
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> idIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'id',
        value: '',
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> isarIdEqualTo(
      Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isarId',
        value: value,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> isarIdGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'isarId',
        value: value,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> isarIdLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'isarId',
        value: value,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> isarIdBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'isarId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition>
      prestamoPadreIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'prestamoPadreId',
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition>
      prestamoPadreIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'prestamoPadreId',
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition>
      prestamoPadreIdEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'prestamoPadreId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition>
      prestamoPadreIdGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'prestamoPadreId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition>
      prestamoPadreIdLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'prestamoPadreId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition>
      prestamoPadreIdBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'prestamoPadreId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition>
      prestamoPadreIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'prestamoPadreId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition>
      prestamoPadreIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'prestamoPadreId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition>
      prestamoPadreIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'prestamoPadreId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition>
      prestamoPadreIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'prestamoPadreId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition>
      prestamoPadreIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'prestamoPadreId',
        value: '',
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition>
      prestamoPadreIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'prestamoPadreId',
        value: '',
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> saldoPendienteEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'saldoPendiente',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition>
      saldoPendienteGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'saldoPendiente',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition>
      saldoPendienteLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'saldoPendiente',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> saldoPendienteBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'saldoPendiente',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> tasaInteresEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'tasaInteres',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition>
      tasaInteresGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'tasaInteres',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> tasaInteresLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'tasaInteres',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> tasaInteresBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'tasaInteres',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> tipoPrestamoEqualTo(
    TipoPrestamo value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'tipoPrestamo',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition>
      tipoPrestamoGreaterThan(
    TipoPrestamo value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'tipoPrestamo',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> tipoPrestamoLessThan(
    TipoPrestamo value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'tipoPrestamo',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> tipoPrestamoBetween(
    TipoPrestamo lower,
    TipoPrestamo upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'tipoPrestamo',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition>
      tipoPrestamoStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'tipoPrestamo',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> tipoPrestamoEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'tipoPrestamo',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> tipoPrestamoContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'tipoPrestamo',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> tipoPrestamoMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'tipoPrestamo',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition>
      tipoPrestamoIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'tipoPrestamo',
        value: '',
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition>
      tipoPrestamoIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'tipoPrestamo',
        value: '',
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition>
      ultimaActualizacionIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'ultimaActualizacion',
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition>
      ultimaActualizacionIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'ultimaActualizacion',
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition>
      ultimaActualizacionEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'ultimaActualizacion',
        value: value,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition>
      ultimaActualizacionGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'ultimaActualizacion',
        value: value,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition>
      ultimaActualizacionLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'ultimaActualizacion',
        value: value,
      ));
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition>
      ultimaActualizacionBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'ultimaActualizacion',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension PrestamoQueryObject
    on QueryBuilder<Prestamo, Prestamo, QFilterCondition> {}

extension PrestamoQueryLinks
    on QueryBuilder<Prestamo, Prestamo, QFilterCondition> {
  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> cliente(
      FilterQuery<Cliente> q) {
    return QueryBuilder.apply(this, (query) {
      return query.link(q, r'cliente');
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> clienteIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.linkLength(r'cliente', 0, true, 0, true);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> cobrador(
      FilterQuery<Usuario> q) {
    return QueryBuilder.apply(this, (query) {
      return query.link(q, r'cobrador');
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> cobradorIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.linkLength(r'cobrador', 0, true, 0, true);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> pagos(
      FilterQuery<Pago> q) {
    return QueryBuilder.apply(this, (query) {
      return query.link(q, r'pagos');
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> pagosLengthEqualTo(
      int length) {
    return QueryBuilder.apply(this, (query) {
      return query.linkLength(r'pagos', length, true, length, true);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> pagosIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.linkLength(r'pagos', 0, true, 0, true);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> pagosIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.linkLength(r'pagos', 0, false, 999999, true);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> pagosLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.linkLength(r'pagos', 0, true, length, include);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition>
      pagosLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.linkLength(r'pagos', length, include, 999999, true);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> pagosLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.linkLength(
          r'pagos', lower, includeLower, upper, includeUpper);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> renovacion(
      FilterQuery<Renovacion> q) {
    return QueryBuilder.apply(this, (query) {
      return query.link(q, r'renovacion');
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterFilterCondition> renovacionIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.linkLength(r'renovacion', 0, true, 0, true);
    });
  }
}

extension PrestamoQuerySortBy on QueryBuilder<Prestamo, Prestamo, QSortBy> {
  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> sortByCapital() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'capital', Sort.asc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> sortByCapitalDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'capital', Sort.desc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> sortByClienteId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'clienteId', Sort.asc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> sortByClienteIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'clienteId', Sort.desc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> sortByCobradorId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cobradorId', Sort.asc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> sortByCobradorIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cobradorId', Sort.desc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> sortByCodigo() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'codigo', Sort.asc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> sortByCodigoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'codigo', Sort.desc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> sortByCuotaDiaria() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cuotaDiaria', Sort.asc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> sortByCuotaDiariaDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cuotaDiaria', Sort.desc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> sortByDiasPlazo() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'diasPlazo', Sort.asc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> sortByDiasPlazoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'diasPlazo', Sort.desc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> sortByEstado() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'estado', Sort.asc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> sortByEstadoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'estado', Sort.desc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> sortByFechaCreacion() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaCreacion', Sort.asc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> sortByFechaCreacionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaCreacion', Sort.desc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> sortByFechaInicio() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaInicio', Sort.asc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> sortByFechaInicioDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaInicio', Sort.desc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> sortByFechaPrestamo() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaPrestamo', Sort.asc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> sortByFechaPrestamoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaPrestamo', Sort.desc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> sortByFechaVencimiento() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaVencimiento', Sort.asc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> sortByFechaVencimientoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaVencimiento', Sort.desc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> sortById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> sortByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> sortByPrestamoPadreId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'prestamoPadreId', Sort.asc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> sortByPrestamoPadreIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'prestamoPadreId', Sort.desc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> sortBySaldoPendiente() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'saldoPendiente', Sort.asc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> sortBySaldoPendienteDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'saldoPendiente', Sort.desc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> sortByTasaInteres() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tasaInteres', Sort.asc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> sortByTasaInteresDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tasaInteres', Sort.desc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> sortByTipoPrestamo() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tipoPrestamo', Sort.asc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> sortByTipoPrestamoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tipoPrestamo', Sort.desc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> sortByUltimaActualizacion() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ultimaActualizacion', Sort.asc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy>
      sortByUltimaActualizacionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ultimaActualizacion', Sort.desc);
    });
  }
}

extension PrestamoQuerySortThenBy
    on QueryBuilder<Prestamo, Prestamo, QSortThenBy> {
  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> thenByCapital() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'capital', Sort.asc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> thenByCapitalDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'capital', Sort.desc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> thenByClienteId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'clienteId', Sort.asc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> thenByClienteIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'clienteId', Sort.desc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> thenByCobradorId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cobradorId', Sort.asc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> thenByCobradorIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cobradorId', Sort.desc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> thenByCodigo() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'codigo', Sort.asc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> thenByCodigoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'codigo', Sort.desc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> thenByCuotaDiaria() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cuotaDiaria', Sort.asc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> thenByCuotaDiariaDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cuotaDiaria', Sort.desc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> thenByDiasPlazo() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'diasPlazo', Sort.asc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> thenByDiasPlazoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'diasPlazo', Sort.desc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> thenByEstado() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'estado', Sort.asc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> thenByEstadoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'estado', Sort.desc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> thenByFechaCreacion() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaCreacion', Sort.asc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> thenByFechaCreacionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaCreacion', Sort.desc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> thenByFechaInicio() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaInicio', Sort.asc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> thenByFechaInicioDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaInicio', Sort.desc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> thenByFechaPrestamo() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaPrestamo', Sort.asc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> thenByFechaPrestamoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaPrestamo', Sort.desc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> thenByFechaVencimiento() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaVencimiento', Sort.asc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> thenByFechaVencimientoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaVencimiento', Sort.desc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> thenByIsarId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isarId', Sort.asc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> thenByIsarIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isarId', Sort.desc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> thenByPrestamoPadreId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'prestamoPadreId', Sort.asc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> thenByPrestamoPadreIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'prestamoPadreId', Sort.desc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> thenBySaldoPendiente() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'saldoPendiente', Sort.asc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> thenBySaldoPendienteDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'saldoPendiente', Sort.desc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> thenByTasaInteres() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tasaInteres', Sort.asc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> thenByTasaInteresDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tasaInteres', Sort.desc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> thenByTipoPrestamo() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tipoPrestamo', Sort.asc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> thenByTipoPrestamoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tipoPrestamo', Sort.desc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy> thenByUltimaActualizacion() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ultimaActualizacion', Sort.asc);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QAfterSortBy>
      thenByUltimaActualizacionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ultimaActualizacion', Sort.desc);
    });
  }
}

extension PrestamoQueryWhereDistinct
    on QueryBuilder<Prestamo, Prestamo, QDistinct> {
  QueryBuilder<Prestamo, Prestamo, QDistinct> distinctByCapital() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'capital');
    });
  }

  QueryBuilder<Prestamo, Prestamo, QDistinct> distinctByClienteId(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'clienteId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QDistinct> distinctByCobradorId(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'cobradorId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QDistinct> distinctByCodigo(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'codigo', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QDistinct> distinctByCuotaDiaria() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'cuotaDiaria');
    });
  }

  QueryBuilder<Prestamo, Prestamo, QDistinct> distinctByDiasPlazo() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'diasPlazo');
    });
  }

  QueryBuilder<Prestamo, Prestamo, QDistinct> distinctByEstado(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'estado', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QDistinct> distinctByFechaCreacion() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'fechaCreacion');
    });
  }

  QueryBuilder<Prestamo, Prestamo, QDistinct> distinctByFechaInicio() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'fechaInicio');
    });
  }

  QueryBuilder<Prestamo, Prestamo, QDistinct> distinctByFechaPrestamo() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'fechaPrestamo');
    });
  }

  QueryBuilder<Prestamo, Prestamo, QDistinct> distinctByFechaVencimiento() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'fechaVencimiento');
    });
  }

  QueryBuilder<Prestamo, Prestamo, QDistinct> distinctById(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'id', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QDistinct> distinctByPrestamoPadreId(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'prestamoPadreId',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QDistinct> distinctBySaldoPendiente() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'saldoPendiente');
    });
  }

  QueryBuilder<Prestamo, Prestamo, QDistinct> distinctByTasaInteres() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'tasaInteres');
    });
  }

  QueryBuilder<Prestamo, Prestamo, QDistinct> distinctByTipoPrestamo(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'tipoPrestamo', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Prestamo, Prestamo, QDistinct> distinctByUltimaActualizacion() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'ultimaActualizacion');
    });
  }
}

extension PrestamoQueryProperty
    on QueryBuilder<Prestamo, Prestamo, QQueryProperty> {
  QueryBuilder<Prestamo, int, QQueryOperations> isarIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isarId');
    });
  }

  QueryBuilder<Prestamo, double, QQueryOperations> capitalProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'capital');
    });
  }

  QueryBuilder<Prestamo, String, QQueryOperations> clienteIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'clienteId');
    });
  }

  QueryBuilder<Prestamo, String, QQueryOperations> cobradorIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'cobradorId');
    });
  }

  QueryBuilder<Prestamo, String, QQueryOperations> codigoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'codigo');
    });
  }

  QueryBuilder<Prestamo, double, QQueryOperations> cuotaDiariaProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'cuotaDiaria');
    });
  }

  QueryBuilder<Prestamo, int, QQueryOperations> diasPlazoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'diasPlazo');
    });
  }

  QueryBuilder<Prestamo, EstadoPrestamo, QQueryOperations> estadoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'estado');
    });
  }

  QueryBuilder<Prestamo, DateTime, QQueryOperations> fechaCreacionProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'fechaCreacion');
    });
  }

  QueryBuilder<Prestamo, DateTime, QQueryOperations> fechaInicioProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'fechaInicio');
    });
  }

  QueryBuilder<Prestamo, DateTime, QQueryOperations> fechaPrestamoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'fechaPrestamo');
    });
  }

  QueryBuilder<Prestamo, DateTime, QQueryOperations>
      fechaVencimientoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'fechaVencimiento');
    });
  }

  QueryBuilder<Prestamo, String, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<Prestamo, String?, QQueryOperations> prestamoPadreIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'prestamoPadreId');
    });
  }

  QueryBuilder<Prestamo, double, QQueryOperations> saldoPendienteProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'saldoPendiente');
    });
  }

  QueryBuilder<Prestamo, double, QQueryOperations> tasaInteresProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'tasaInteres');
    });
  }

  QueryBuilder<Prestamo, TipoPrestamo, QQueryOperations>
      tipoPrestamoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'tipoPrestamo');
    });
  }

  QueryBuilder<Prestamo, DateTime?, QQueryOperations>
      ultimaActualizacionProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'ultimaActualizacion');
    });
  }
}
