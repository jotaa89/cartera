// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'renovacion.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetRenovacionCollection on Isar {
  IsarCollection<Renovacion> get renovacions => this.collection();
}

const RenovacionSchema = CollectionSchema(
  name: r'Renovacion',
  id: -4012255615561585710,
  properties: {
    r'abonoRealizado': PropertySchema(
      id: 0,
      name: r'abonoRealizado',
      type: IsarType.double,
    ),
    r'fechaRenovacion': PropertySchema(
      id: 1,
      name: r'fechaRenovacion',
      type: IsarType.dateTime,
    ),
    r'saldoAnterior': PropertySchema(
      id: 2,
      name: r'saldoAnterior',
      type: IsarType.double,
    ),
    r'saldoNuevo': PropertySchema(
      id: 3,
      name: r'saldoNuevo',
      type: IsarType.double,
    )
  },
  estimateSize: _renovacionEstimateSize,
  serialize: _renovacionSerialize,
  deserialize: _renovacionDeserialize,
  deserializeProp: _renovacionDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {
    r'prestamoOriginal': LinkSchema(
      id: 4999824018997043884,
      name: r'prestamoOriginal',
      target: r'Prestamo',
      single: true,
    ),
    r'prestamoNuevo': LinkSchema(
      id: -4268080677327561223,
      name: r'prestamoNuevo',
      target: r'Prestamo',
      single: true,
    )
  },
  embeddedSchemas: {},
  getId: _renovacionGetId,
  getLinks: _renovacionGetLinks,
  attach: _renovacionAttach,
  version: '3.1.0+1',
);

int _renovacionEstimateSize(
  Renovacion object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  return bytesCount;
}

void _renovacionSerialize(
  Renovacion object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeDouble(offsets[0], object.abonoRealizado);
  writer.writeDateTime(offsets[1], object.fechaRenovacion);
  writer.writeDouble(offsets[2], object.saldoAnterior);
  writer.writeDouble(offsets[3], object.saldoNuevo);
}

Renovacion _renovacionDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = Renovacion();
  object.abonoRealizado = reader.readDouble(offsets[0]);
  object.fechaRenovacion = reader.readDateTime(offsets[1]);
  object.id = id;
  object.saldoAnterior = reader.readDouble(offsets[2]);
  object.saldoNuevo = reader.readDouble(offsets[3]);
  return object;
}

P _renovacionDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readDouble(offset)) as P;
    case 1:
      return (reader.readDateTime(offset)) as P;
    case 2:
      return (reader.readDouble(offset)) as P;
    case 3:
      return (reader.readDouble(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _renovacionGetId(Renovacion object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _renovacionGetLinks(Renovacion object) {
  return [object.prestamoOriginal, object.prestamoNuevo];
}

void _renovacionAttach(IsarCollection<dynamic> col, Id id, Renovacion object) {
  object.id = id;
  object.prestamoOriginal
      .attach(col, col.isar.collection<Prestamo>(), r'prestamoOriginal', id);
  object.prestamoNuevo
      .attach(col, col.isar.collection<Prestamo>(), r'prestamoNuevo', id);
}

extension RenovacionQueryWhereSort
    on QueryBuilder<Renovacion, Renovacion, QWhere> {
  QueryBuilder<Renovacion, Renovacion, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension RenovacionQueryWhere
    on QueryBuilder<Renovacion, Renovacion, QWhereClause> {
  QueryBuilder<Renovacion, Renovacion, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<Renovacion, Renovacion, QAfterWhereClause> idNotEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<Renovacion, Renovacion, QAfterWhereClause> idGreaterThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<Renovacion, Renovacion, QAfterWhereClause> idLessThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<Renovacion, Renovacion, QAfterWhereClause> idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: lowerId,
        includeLower: includeLower,
        upper: upperId,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension RenovacionQueryFilter
    on QueryBuilder<Renovacion, Renovacion, QFilterCondition> {
  QueryBuilder<Renovacion, Renovacion, QAfterFilterCondition>
      abonoRealizadoEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'abonoRealizado',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Renovacion, Renovacion, QAfterFilterCondition>
      abonoRealizadoGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'abonoRealizado',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Renovacion, Renovacion, QAfterFilterCondition>
      abonoRealizadoLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'abonoRealizado',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Renovacion, Renovacion, QAfterFilterCondition>
      abonoRealizadoBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'abonoRealizado',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Renovacion, Renovacion, QAfterFilterCondition>
      fechaRenovacionEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'fechaRenovacion',
        value: value,
      ));
    });
  }

  QueryBuilder<Renovacion, Renovacion, QAfterFilterCondition>
      fechaRenovacionGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'fechaRenovacion',
        value: value,
      ));
    });
  }

  QueryBuilder<Renovacion, Renovacion, QAfterFilterCondition>
      fechaRenovacionLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'fechaRenovacion',
        value: value,
      ));
    });
  }

  QueryBuilder<Renovacion, Renovacion, QAfterFilterCondition>
      fechaRenovacionBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'fechaRenovacion',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Renovacion, Renovacion, QAfterFilterCondition> idEqualTo(
      Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<Renovacion, Renovacion, QAfterFilterCondition> idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<Renovacion, Renovacion, QAfterFilterCondition> idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<Renovacion, Renovacion, QAfterFilterCondition> idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'id',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Renovacion, Renovacion, QAfterFilterCondition>
      saldoAnteriorEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'saldoAnterior',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Renovacion, Renovacion, QAfterFilterCondition>
      saldoAnteriorGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'saldoAnterior',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Renovacion, Renovacion, QAfterFilterCondition>
      saldoAnteriorLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'saldoAnterior',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Renovacion, Renovacion, QAfterFilterCondition>
      saldoAnteriorBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'saldoAnterior',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Renovacion, Renovacion, QAfterFilterCondition> saldoNuevoEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'saldoNuevo',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Renovacion, Renovacion, QAfterFilterCondition>
      saldoNuevoGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'saldoNuevo',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Renovacion, Renovacion, QAfterFilterCondition>
      saldoNuevoLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'saldoNuevo',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Renovacion, Renovacion, QAfterFilterCondition> saldoNuevoBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'saldoNuevo',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }
}

extension RenovacionQueryObject
    on QueryBuilder<Renovacion, Renovacion, QFilterCondition> {}

extension RenovacionQueryLinks
    on QueryBuilder<Renovacion, Renovacion, QFilterCondition> {
  QueryBuilder<Renovacion, Renovacion, QAfterFilterCondition> prestamoOriginal(
      FilterQuery<Prestamo> q) {
    return QueryBuilder.apply(this, (query) {
      return query.link(q, r'prestamoOriginal');
    });
  }

  QueryBuilder<Renovacion, Renovacion, QAfterFilterCondition>
      prestamoOriginalIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.linkLength(r'prestamoOriginal', 0, true, 0, true);
    });
  }

  QueryBuilder<Renovacion, Renovacion, QAfterFilterCondition> prestamoNuevo(
      FilterQuery<Prestamo> q) {
    return QueryBuilder.apply(this, (query) {
      return query.link(q, r'prestamoNuevo');
    });
  }

  QueryBuilder<Renovacion, Renovacion, QAfterFilterCondition>
      prestamoNuevoIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.linkLength(r'prestamoNuevo', 0, true, 0, true);
    });
  }
}

extension RenovacionQuerySortBy
    on QueryBuilder<Renovacion, Renovacion, QSortBy> {
  QueryBuilder<Renovacion, Renovacion, QAfterSortBy> sortByAbonoRealizado() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'abonoRealizado', Sort.asc);
    });
  }

  QueryBuilder<Renovacion, Renovacion, QAfterSortBy>
      sortByAbonoRealizadoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'abonoRealizado', Sort.desc);
    });
  }

  QueryBuilder<Renovacion, Renovacion, QAfterSortBy> sortByFechaRenovacion() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaRenovacion', Sort.asc);
    });
  }

  QueryBuilder<Renovacion, Renovacion, QAfterSortBy>
      sortByFechaRenovacionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaRenovacion', Sort.desc);
    });
  }

  QueryBuilder<Renovacion, Renovacion, QAfterSortBy> sortBySaldoAnterior() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'saldoAnterior', Sort.asc);
    });
  }

  QueryBuilder<Renovacion, Renovacion, QAfterSortBy> sortBySaldoAnteriorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'saldoAnterior', Sort.desc);
    });
  }

  QueryBuilder<Renovacion, Renovacion, QAfterSortBy> sortBySaldoNuevo() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'saldoNuevo', Sort.asc);
    });
  }

  QueryBuilder<Renovacion, Renovacion, QAfterSortBy> sortBySaldoNuevoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'saldoNuevo', Sort.desc);
    });
  }
}

extension RenovacionQuerySortThenBy
    on QueryBuilder<Renovacion, Renovacion, QSortThenBy> {
  QueryBuilder<Renovacion, Renovacion, QAfterSortBy> thenByAbonoRealizado() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'abonoRealizado', Sort.asc);
    });
  }

  QueryBuilder<Renovacion, Renovacion, QAfterSortBy>
      thenByAbonoRealizadoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'abonoRealizado', Sort.desc);
    });
  }

  QueryBuilder<Renovacion, Renovacion, QAfterSortBy> thenByFechaRenovacion() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaRenovacion', Sort.asc);
    });
  }

  QueryBuilder<Renovacion, Renovacion, QAfterSortBy>
      thenByFechaRenovacionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaRenovacion', Sort.desc);
    });
  }

  QueryBuilder<Renovacion, Renovacion, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<Renovacion, Renovacion, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<Renovacion, Renovacion, QAfterSortBy> thenBySaldoAnterior() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'saldoAnterior', Sort.asc);
    });
  }

  QueryBuilder<Renovacion, Renovacion, QAfterSortBy> thenBySaldoAnteriorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'saldoAnterior', Sort.desc);
    });
  }

  QueryBuilder<Renovacion, Renovacion, QAfterSortBy> thenBySaldoNuevo() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'saldoNuevo', Sort.asc);
    });
  }

  QueryBuilder<Renovacion, Renovacion, QAfterSortBy> thenBySaldoNuevoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'saldoNuevo', Sort.desc);
    });
  }
}

extension RenovacionQueryWhereDistinct
    on QueryBuilder<Renovacion, Renovacion, QDistinct> {
  QueryBuilder<Renovacion, Renovacion, QDistinct> distinctByAbonoRealizado() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'abonoRealizado');
    });
  }

  QueryBuilder<Renovacion, Renovacion, QDistinct> distinctByFechaRenovacion() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'fechaRenovacion');
    });
  }

  QueryBuilder<Renovacion, Renovacion, QDistinct> distinctBySaldoAnterior() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'saldoAnterior');
    });
  }

  QueryBuilder<Renovacion, Renovacion, QDistinct> distinctBySaldoNuevo() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'saldoNuevo');
    });
  }
}

extension RenovacionQueryProperty
    on QueryBuilder<Renovacion, Renovacion, QQueryProperty> {
  QueryBuilder<Renovacion, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<Renovacion, double, QQueryOperations> abonoRealizadoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'abonoRealizado');
    });
  }

  QueryBuilder<Renovacion, DateTime, QQueryOperations>
      fechaRenovacionProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'fechaRenovacion');
    });
  }

  QueryBuilder<Renovacion, double, QQueryOperations> saldoAnteriorProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'saldoAnterior');
    });
  }

  QueryBuilder<Renovacion, double, QQueryOperations> saldoNuevoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'saldoNuevo');
    });
  }
}
