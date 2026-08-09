// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'debt_transaction_local.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetDebtTransactionLocalCollection on Isar {
  IsarCollection<DebtTransactionLocal> get debtTransactionLocals =>
      this.collection();
}

const DebtTransactionLocalSchema = CollectionSchema(
  name: r'DebtTransactionLocal',
  id: -6285425987487239558,
  properties: {
    r'amount': PropertySchema(id: 0, name: r'amount', type: IsarType.double),
    r'date': PropertySchema(id: 1, name: r'date', type: IsarType.dateTime),
    r'debtorId': PropertySchema(id: 2, name: r'debtorId', type: IsarType.long),
    r'note': PropertySchema(id: 3, name: r'note', type: IsarType.string),
    r'type': PropertySchema(
      id: 4,
      name: r'type',
      type: IsarType.byte,
      enumMap: _DebtTransactionLocaltypeEnumValueMap,
    ),
  },

  estimateSize: _debtTransactionLocalEstimateSize,
  serialize: _debtTransactionLocalSerialize,
  deserialize: _debtTransactionLocalDeserialize,
  deserializeProp: _debtTransactionLocalDeserializeProp,
  idName: r'id',
  indexes: {
    r'debtorId': IndexSchema(
      id: -6147012866228004515,
      name: r'debtorId',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'debtorId',
          type: IndexType.value,
          caseSensitive: false,
        ),
      ],
    ),
  },
  links: {},
  embeddedSchemas: {},

  getId: _debtTransactionLocalGetId,
  getLinks: _debtTransactionLocalGetLinks,
  attach: _debtTransactionLocalAttach,
  version: '3.3.2',
);

int _debtTransactionLocalEstimateSize(
  DebtTransactionLocal object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  {
    final value = object.note;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  return bytesCount;
}

void _debtTransactionLocalSerialize(
  DebtTransactionLocal object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeDouble(offsets[0], object.amount);
  writer.writeDateTime(offsets[1], object.date);
  writer.writeLong(offsets[2], object.debtorId);
  writer.writeString(offsets[3], object.note);
  writer.writeByte(offsets[4], object.type.index);
}

DebtTransactionLocal _debtTransactionLocalDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = DebtTransactionLocal();
  object.amount = reader.readDouble(offsets[0]);
  object.date = reader.readDateTime(offsets[1]);
  object.debtorId = reader.readLong(offsets[2]);
  object.id = id;
  object.note = reader.readStringOrNull(offsets[3]);
  object.type =
      _DebtTransactionLocaltypeValueEnumMap[reader.readByteOrNull(
        offsets[4],
      )] ??
      DebtTransactionType.debt;
  return object;
}

P _debtTransactionLocalDeserializeProp<P>(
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
      return (reader.readLong(offset)) as P;
    case 3:
      return (reader.readStringOrNull(offset)) as P;
    case 4:
      return (_DebtTransactionLocaltypeValueEnumMap[reader.readByteOrNull(
                offset,
              )] ??
              DebtTransactionType.debt)
          as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

const _DebtTransactionLocaltypeEnumValueMap = {'debt': 0, 'payment': 1};
const _DebtTransactionLocaltypeValueEnumMap = {
  0: DebtTransactionType.debt,
  1: DebtTransactionType.payment,
};

Id _debtTransactionLocalGetId(DebtTransactionLocal object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _debtTransactionLocalGetLinks(
  DebtTransactionLocal object,
) {
  return [];
}

void _debtTransactionLocalAttach(
  IsarCollection<dynamic> col,
  Id id,
  DebtTransactionLocal object,
) {
  object.id = id;
}

extension DebtTransactionLocalQueryWhereSort
    on QueryBuilder<DebtTransactionLocal, DebtTransactionLocal, QWhere> {
  QueryBuilder<DebtTransactionLocal, DebtTransactionLocal, QAfterWhere>
  anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<DebtTransactionLocal, DebtTransactionLocal, QAfterWhere>
  anyDebtorId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'debtorId'),
      );
    });
  }
}

extension DebtTransactionLocalQueryWhere
    on QueryBuilder<DebtTransactionLocal, DebtTransactionLocal, QWhereClause> {
  QueryBuilder<DebtTransactionLocal, DebtTransactionLocal, QAfterWhereClause>
  idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<DebtTransactionLocal, DebtTransactionLocal, QAfterWhereClause>
  idNotEqualTo(Id id) {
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

  QueryBuilder<DebtTransactionLocal, DebtTransactionLocal, QAfterWhereClause>
  idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<DebtTransactionLocal, DebtTransactionLocal, QAfterWhereClause>
  idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<DebtTransactionLocal, DebtTransactionLocal, QAfterWhereClause>
  idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.between(
          lower: lowerId,
          includeLower: includeLower,
          upper: upperId,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<DebtTransactionLocal, DebtTransactionLocal, QAfterWhereClause>
  debtorIdEqualTo(int debtorId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'debtorId', value: [debtorId]),
      );
    });
  }

  QueryBuilder<DebtTransactionLocal, DebtTransactionLocal, QAfterWhereClause>
  debtorIdNotEqualTo(int debtorId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'debtorId',
                lower: [],
                upper: [debtorId],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'debtorId',
                lower: [debtorId],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'debtorId',
                lower: [debtorId],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'debtorId',
                lower: [],
                upper: [debtorId],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<DebtTransactionLocal, DebtTransactionLocal, QAfterWhereClause>
  debtorIdGreaterThan(int debtorId, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'debtorId',
          lower: [debtorId],
          includeLower: include,
          upper: [],
        ),
      );
    });
  }

  QueryBuilder<DebtTransactionLocal, DebtTransactionLocal, QAfterWhereClause>
  debtorIdLessThan(int debtorId, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'debtorId',
          lower: [],
          upper: [debtorId],
          includeUpper: include,
        ),
      );
    });
  }

  QueryBuilder<DebtTransactionLocal, DebtTransactionLocal, QAfterWhereClause>
  debtorIdBetween(
    int lowerDebtorId,
    int upperDebtorId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'debtorId',
          lower: [lowerDebtorId],
          includeLower: includeLower,
          upper: [upperDebtorId],
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension DebtTransactionLocalQueryFilter
    on
        QueryBuilder<
          DebtTransactionLocal,
          DebtTransactionLocal,
          QFilterCondition
        > {
  QueryBuilder<
    DebtTransactionLocal,
    DebtTransactionLocal,
    QAfterFilterCondition
  >
  amountEqualTo(double value, {double epsilon = Query.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'amount',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<
    DebtTransactionLocal,
    DebtTransactionLocal,
    QAfterFilterCondition
  >
  amountGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'amount',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<
    DebtTransactionLocal,
    DebtTransactionLocal,
    QAfterFilterCondition
  >
  amountLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'amount',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<
    DebtTransactionLocal,
    DebtTransactionLocal,
    QAfterFilterCondition
  >
  amountBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'amount',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<
    DebtTransactionLocal,
    DebtTransactionLocal,
    QAfterFilterCondition
  >
  dateEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'date', value: value),
      );
    });
  }

  QueryBuilder<
    DebtTransactionLocal,
    DebtTransactionLocal,
    QAfterFilterCondition
  >
  dateGreaterThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'date',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    DebtTransactionLocal,
    DebtTransactionLocal,
    QAfterFilterCondition
  >
  dateLessThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'date',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    DebtTransactionLocal,
    DebtTransactionLocal,
    QAfterFilterCondition
  >
  dateBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'date',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<
    DebtTransactionLocal,
    DebtTransactionLocal,
    QAfterFilterCondition
  >
  debtorIdEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'debtorId', value: value),
      );
    });
  }

  QueryBuilder<
    DebtTransactionLocal,
    DebtTransactionLocal,
    QAfterFilterCondition
  >
  debtorIdGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'debtorId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    DebtTransactionLocal,
    DebtTransactionLocal,
    QAfterFilterCondition
  >
  debtorIdLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'debtorId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    DebtTransactionLocal,
    DebtTransactionLocal,
    QAfterFilterCondition
  >
  debtorIdBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'debtorId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<
    DebtTransactionLocal,
    DebtTransactionLocal,
    QAfterFilterCondition
  >
  idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: value),
      );
    });
  }

  QueryBuilder<
    DebtTransactionLocal,
    DebtTransactionLocal,
    QAfterFilterCondition
  >
  idGreaterThan(Id value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    DebtTransactionLocal,
    DebtTransactionLocal,
    QAfterFilterCondition
  >
  idLessThan(Id value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    DebtTransactionLocal,
    DebtTransactionLocal,
    QAfterFilterCondition
  >
  idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'id',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<
    DebtTransactionLocal,
    DebtTransactionLocal,
    QAfterFilterCondition
  >
  noteIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'note'),
      );
    });
  }

  QueryBuilder<
    DebtTransactionLocal,
    DebtTransactionLocal,
    QAfterFilterCondition
  >
  noteIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'note'),
      );
    });
  }

  QueryBuilder<
    DebtTransactionLocal,
    DebtTransactionLocal,
    QAfterFilterCondition
  >
  noteEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'note',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    DebtTransactionLocal,
    DebtTransactionLocal,
    QAfterFilterCondition
  >
  noteGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'note',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    DebtTransactionLocal,
    DebtTransactionLocal,
    QAfterFilterCondition
  >
  noteLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'note',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    DebtTransactionLocal,
    DebtTransactionLocal,
    QAfterFilterCondition
  >
  noteBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'note',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    DebtTransactionLocal,
    DebtTransactionLocal,
    QAfterFilterCondition
  >
  noteStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'note',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    DebtTransactionLocal,
    DebtTransactionLocal,
    QAfterFilterCondition
  >
  noteEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'note',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    DebtTransactionLocal,
    DebtTransactionLocal,
    QAfterFilterCondition
  >
  noteContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'note',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    DebtTransactionLocal,
    DebtTransactionLocal,
    QAfterFilterCondition
  >
  noteMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'note',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    DebtTransactionLocal,
    DebtTransactionLocal,
    QAfterFilterCondition
  >
  noteIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'note', value: ''),
      );
    });
  }

  QueryBuilder<
    DebtTransactionLocal,
    DebtTransactionLocal,
    QAfterFilterCondition
  >
  noteIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'note', value: ''),
      );
    });
  }

  QueryBuilder<
    DebtTransactionLocal,
    DebtTransactionLocal,
    QAfterFilterCondition
  >
  typeEqualTo(DebtTransactionType value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'type', value: value),
      );
    });
  }

  QueryBuilder<
    DebtTransactionLocal,
    DebtTransactionLocal,
    QAfterFilterCondition
  >
  typeGreaterThan(DebtTransactionType value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'type',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    DebtTransactionLocal,
    DebtTransactionLocal,
    QAfterFilterCondition
  >
  typeLessThan(DebtTransactionType value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'type',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    DebtTransactionLocal,
    DebtTransactionLocal,
    QAfterFilterCondition
  >
  typeBetween(
    DebtTransactionType lower,
    DebtTransactionType upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'type',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension DebtTransactionLocalQueryObject
    on
        QueryBuilder<
          DebtTransactionLocal,
          DebtTransactionLocal,
          QFilterCondition
        > {}

extension DebtTransactionLocalQueryLinks
    on
        QueryBuilder<
          DebtTransactionLocal,
          DebtTransactionLocal,
          QFilterCondition
        > {}

extension DebtTransactionLocalQuerySortBy
    on QueryBuilder<DebtTransactionLocal, DebtTransactionLocal, QSortBy> {
  QueryBuilder<DebtTransactionLocal, DebtTransactionLocal, QAfterSortBy>
  sortByAmount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'amount', Sort.asc);
    });
  }

  QueryBuilder<DebtTransactionLocal, DebtTransactionLocal, QAfterSortBy>
  sortByAmountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'amount', Sort.desc);
    });
  }

  QueryBuilder<DebtTransactionLocal, DebtTransactionLocal, QAfterSortBy>
  sortByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.asc);
    });
  }

  QueryBuilder<DebtTransactionLocal, DebtTransactionLocal, QAfterSortBy>
  sortByDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.desc);
    });
  }

  QueryBuilder<DebtTransactionLocal, DebtTransactionLocal, QAfterSortBy>
  sortByDebtorId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'debtorId', Sort.asc);
    });
  }

  QueryBuilder<DebtTransactionLocal, DebtTransactionLocal, QAfterSortBy>
  sortByDebtorIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'debtorId', Sort.desc);
    });
  }

  QueryBuilder<DebtTransactionLocal, DebtTransactionLocal, QAfterSortBy>
  sortByNote() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'note', Sort.asc);
    });
  }

  QueryBuilder<DebtTransactionLocal, DebtTransactionLocal, QAfterSortBy>
  sortByNoteDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'note', Sort.desc);
    });
  }

  QueryBuilder<DebtTransactionLocal, DebtTransactionLocal, QAfterSortBy>
  sortByType() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'type', Sort.asc);
    });
  }

  QueryBuilder<DebtTransactionLocal, DebtTransactionLocal, QAfterSortBy>
  sortByTypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'type', Sort.desc);
    });
  }
}

extension DebtTransactionLocalQuerySortThenBy
    on QueryBuilder<DebtTransactionLocal, DebtTransactionLocal, QSortThenBy> {
  QueryBuilder<DebtTransactionLocal, DebtTransactionLocal, QAfterSortBy>
  thenByAmount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'amount', Sort.asc);
    });
  }

  QueryBuilder<DebtTransactionLocal, DebtTransactionLocal, QAfterSortBy>
  thenByAmountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'amount', Sort.desc);
    });
  }

  QueryBuilder<DebtTransactionLocal, DebtTransactionLocal, QAfterSortBy>
  thenByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.asc);
    });
  }

  QueryBuilder<DebtTransactionLocal, DebtTransactionLocal, QAfterSortBy>
  thenByDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.desc);
    });
  }

  QueryBuilder<DebtTransactionLocal, DebtTransactionLocal, QAfterSortBy>
  thenByDebtorId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'debtorId', Sort.asc);
    });
  }

  QueryBuilder<DebtTransactionLocal, DebtTransactionLocal, QAfterSortBy>
  thenByDebtorIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'debtorId', Sort.desc);
    });
  }

  QueryBuilder<DebtTransactionLocal, DebtTransactionLocal, QAfterSortBy>
  thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<DebtTransactionLocal, DebtTransactionLocal, QAfterSortBy>
  thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<DebtTransactionLocal, DebtTransactionLocal, QAfterSortBy>
  thenByNote() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'note', Sort.asc);
    });
  }

  QueryBuilder<DebtTransactionLocal, DebtTransactionLocal, QAfterSortBy>
  thenByNoteDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'note', Sort.desc);
    });
  }

  QueryBuilder<DebtTransactionLocal, DebtTransactionLocal, QAfterSortBy>
  thenByType() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'type', Sort.asc);
    });
  }

  QueryBuilder<DebtTransactionLocal, DebtTransactionLocal, QAfterSortBy>
  thenByTypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'type', Sort.desc);
    });
  }
}

extension DebtTransactionLocalQueryWhereDistinct
    on QueryBuilder<DebtTransactionLocal, DebtTransactionLocal, QDistinct> {
  QueryBuilder<DebtTransactionLocal, DebtTransactionLocal, QDistinct>
  distinctByAmount() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'amount');
    });
  }

  QueryBuilder<DebtTransactionLocal, DebtTransactionLocal, QDistinct>
  distinctByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'date');
    });
  }

  QueryBuilder<DebtTransactionLocal, DebtTransactionLocal, QDistinct>
  distinctByDebtorId() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'debtorId');
    });
  }

  QueryBuilder<DebtTransactionLocal, DebtTransactionLocal, QDistinct>
  distinctByNote({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'note', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<DebtTransactionLocal, DebtTransactionLocal, QDistinct>
  distinctByType() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'type');
    });
  }
}

extension DebtTransactionLocalQueryProperty
    on
        QueryBuilder<
          DebtTransactionLocal,
          DebtTransactionLocal,
          QQueryProperty
        > {
  QueryBuilder<DebtTransactionLocal, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<DebtTransactionLocal, double, QQueryOperations>
  amountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'amount');
    });
  }

  QueryBuilder<DebtTransactionLocal, DateTime, QQueryOperations>
  dateProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'date');
    });
  }

  QueryBuilder<DebtTransactionLocal, int, QQueryOperations> debtorIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'debtorId');
    });
  }

  QueryBuilder<DebtTransactionLocal, String?, QQueryOperations> noteProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'note');
    });
  }

  QueryBuilder<DebtTransactionLocal, DebtTransactionType, QQueryOperations>
  typeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'type');
    });
  }
}
