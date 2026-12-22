// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $CategoriesTable extends Categories
    with TableInfo<$CategoriesTable, Category> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconCodeMeta = const VerificationMeta(
    'iconCode',
  );
  @override
  late final GeneratedColumn<int> iconCode = GeneratedColumn<int>(
    'icon_code',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorHexMeta = const VerificationMeta(
    'colorHex',
  );
  @override
  late final GeneratedColumn<int> colorHex = GeneratedColumn<int>(
    'color_hex',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _colorSlotMeta = const VerificationMeta(
    'colorSlot',
  );
  @override
  late final GeneratedColumn<int> colorSlot = GeneratedColumn<int>(
    'color_slot',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isDeletedMeta = const VerificationMeta(
    'isDeleted',
  );
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
    'is_deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lastUpdatedMeta = const VerificationMeta(
    'lastUpdated',
  );
  @override
  late final GeneratedColumn<DateTime> lastUpdated = GeneratedColumn<DateTime>(
    'last_updated',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    name,
    iconCode,
    colorHex,
    type,
    description,
    colorSlot,
    isDeleted,
    lastUpdated,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<Category> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('icon_code')) {
      context.handle(
        _iconCodeMeta,
        iconCode.isAcceptableOrUnknown(data['icon_code']!, _iconCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_iconCodeMeta);
    }
    if (data.containsKey('color_hex')) {
      context.handle(
        _colorHexMeta,
        colorHex.isAcceptableOrUnknown(data['color_hex']!, _colorHexMeta),
      );
    } else if (isInserting) {
      context.missing(_colorHexMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('color_slot')) {
      context.handle(
        _colorSlotMeta,
        colorSlot.isAcceptableOrUnknown(data['color_slot']!, _colorSlotMeta),
      );
    }
    if (data.containsKey('is_deleted')) {
      context.handle(
        _isDeletedMeta,
        isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta),
      );
    }
    if (data.containsKey('last_updated')) {
      context.handle(
        _lastUpdatedMeta,
        lastUpdated.isAcceptableOrUnknown(
          data['last_updated']!,
          _lastUpdatedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Category map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Category(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      iconCode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}icon_code'],
      )!,
      colorHex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color_hex'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      colorSlot: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color_slot'],
      ),
      isDeleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_deleted'],
      )!,
      lastUpdated: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_updated'],
      ),
    );
  }

  @override
  $CategoriesTable createAlias(String alias) {
    return $CategoriesTable(attachedDatabase, alias);
  }
}

class Category extends DataClass implements Insertable<Category> {
  final String id;
  final String? userId;
  final String name;
  final int iconCode;
  final int colorHex;
  final String type;
  final String? description;

  /// The palette slot (0–7) the category was given once and keeps: its colour is
  /// stored, not recomputed from its neighbours. NULL = not assigned (or not
  /// synced) yet; rendering then falls back to the id hash. Only expense rows get
  /// one. On the wire it is `colorSlot` = slot + 1, 0 meaning unset (PocketBase
  /// number fields have no null).
  final int? colorSlot;
  final bool isDeleted;
  final DateTime? lastUpdated;
  const Category({
    required this.id,
    this.userId,
    required this.name,
    required this.iconCode,
    required this.colorHex,
    required this.type,
    this.description,
    this.colorSlot,
    required this.isDeleted,
    this.lastUpdated,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || userId != null) {
      map['user_id'] = Variable<String>(userId);
    }
    map['name'] = Variable<String>(name);
    map['icon_code'] = Variable<int>(iconCode);
    map['color_hex'] = Variable<int>(colorHex);
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || colorSlot != null) {
      map['color_slot'] = Variable<int>(colorSlot);
    }
    map['is_deleted'] = Variable<bool>(isDeleted);
    if (!nullToAbsent || lastUpdated != null) {
      map['last_updated'] = Variable<DateTime>(lastUpdated);
    }
    return map;
  }

  CategoriesCompanion toCompanion(bool nullToAbsent) {
    return CategoriesCompanion(
      id: Value(id),
      userId: userId == null && nullToAbsent
          ? const Value.absent()
          : Value(userId),
      name: Value(name),
      iconCode: Value(iconCode),
      colorHex: Value(colorHex),
      type: Value(type),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      colorSlot: colorSlot == null && nullToAbsent
          ? const Value.absent()
          : Value(colorSlot),
      isDeleted: Value(isDeleted),
      lastUpdated: lastUpdated == null && nullToAbsent
          ? const Value.absent()
          : Value(lastUpdated),
    );
  }

  factory Category.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Category(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String?>(json['userId']),
      name: serializer.fromJson<String>(json['name']),
      iconCode: serializer.fromJson<int>(json['iconCode']),
      colorHex: serializer.fromJson<int>(json['colorHex']),
      type: serializer.fromJson<String>(json['type']),
      description: serializer.fromJson<String?>(json['description']),
      colorSlot: serializer.fromJson<int?>(json['colorSlot']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      lastUpdated: serializer.fromJson<DateTime?>(json['lastUpdated']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String?>(userId),
      'name': serializer.toJson<String>(name),
      'iconCode': serializer.toJson<int>(iconCode),
      'colorHex': serializer.toJson<int>(colorHex),
      'type': serializer.toJson<String>(type),
      'description': serializer.toJson<String?>(description),
      'colorSlot': serializer.toJson<int?>(colorSlot),
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'lastUpdated': serializer.toJson<DateTime?>(lastUpdated),
    };
  }

  Category copyWith({
    String? id,
    Value<String?> userId = const Value.absent(),
    String? name,
    int? iconCode,
    int? colorHex,
    String? type,
    Value<String?> description = const Value.absent(),
    Value<int?> colorSlot = const Value.absent(),
    bool? isDeleted,
    Value<DateTime?> lastUpdated = const Value.absent(),
  }) => Category(
    id: id ?? this.id,
    userId: userId.present ? userId.value : this.userId,
    name: name ?? this.name,
    iconCode: iconCode ?? this.iconCode,
    colorHex: colorHex ?? this.colorHex,
    type: type ?? this.type,
    description: description.present ? description.value : this.description,
    colorSlot: colorSlot.present ? colorSlot.value : this.colorSlot,
    isDeleted: isDeleted ?? this.isDeleted,
    lastUpdated: lastUpdated.present ? lastUpdated.value : this.lastUpdated,
  );
  Category copyWithCompanion(CategoriesCompanion data) {
    return Category(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      name: data.name.present ? data.name.value : this.name,
      iconCode: data.iconCode.present ? data.iconCode.value : this.iconCode,
      colorHex: data.colorHex.present ? data.colorHex.value : this.colorHex,
      type: data.type.present ? data.type.value : this.type,
      description: data.description.present
          ? data.description.value
          : this.description,
      colorSlot: data.colorSlot.present ? data.colorSlot.value : this.colorSlot,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      lastUpdated: data.lastUpdated.present
          ? data.lastUpdated.value
          : this.lastUpdated,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Category(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('name: $name, ')
          ..write('iconCode: $iconCode, ')
          ..write('colorHex: $colorHex, ')
          ..write('type: $type, ')
          ..write('description: $description, ')
          ..write('colorSlot: $colorSlot, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('lastUpdated: $lastUpdated')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    name,
    iconCode,
    colorHex,
    type,
    description,
    colorSlot,
    isDeleted,
    lastUpdated,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Category &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.name == this.name &&
          other.iconCode == this.iconCode &&
          other.colorHex == this.colorHex &&
          other.type == this.type &&
          other.description == this.description &&
          other.colorSlot == this.colorSlot &&
          other.isDeleted == this.isDeleted &&
          other.lastUpdated == this.lastUpdated);
}

class CategoriesCompanion extends UpdateCompanion<Category> {
  final Value<String> id;
  final Value<String?> userId;
  final Value<String> name;
  final Value<int> iconCode;
  final Value<int> colorHex;
  final Value<String> type;
  final Value<String?> description;
  final Value<int?> colorSlot;
  final Value<bool> isDeleted;
  final Value<DateTime?> lastUpdated;
  final Value<int> rowid;
  const CategoriesCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.name = const Value.absent(),
    this.iconCode = const Value.absent(),
    this.colorHex = const Value.absent(),
    this.type = const Value.absent(),
    this.description = const Value.absent(),
    this.colorSlot = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.lastUpdated = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoriesCompanion.insert({
    required String id,
    this.userId = const Value.absent(),
    required String name,
    required int iconCode,
    required int colorHex,
    required String type,
    this.description = const Value.absent(),
    this.colorSlot = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.lastUpdated = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       iconCode = Value(iconCode),
       colorHex = Value(colorHex),
       type = Value(type);
  static Insertable<Category> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? name,
    Expression<int>? iconCode,
    Expression<int>? colorHex,
    Expression<String>? type,
    Expression<String>? description,
    Expression<int>? colorSlot,
    Expression<bool>? isDeleted,
    Expression<DateTime>? lastUpdated,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (name != null) 'name': name,
      if (iconCode != null) 'icon_code': iconCode,
      if (colorHex != null) 'color_hex': colorHex,
      if (type != null) 'type': type,
      if (description != null) 'description': description,
      if (colorSlot != null) 'color_slot': colorSlot,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (lastUpdated != null) 'last_updated': lastUpdated,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoriesCompanion copyWith({
    Value<String>? id,
    Value<String?>? userId,
    Value<String>? name,
    Value<int>? iconCode,
    Value<int>? colorHex,
    Value<String>? type,
    Value<String?>? description,
    Value<int?>? colorSlot,
    Value<bool>? isDeleted,
    Value<DateTime?>? lastUpdated,
    Value<int>? rowid,
  }) {
    return CategoriesCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      iconCode: iconCode ?? this.iconCode,
      colorHex: colorHex ?? this.colorHex,
      type: type ?? this.type,
      description: description ?? this.description,
      colorSlot: colorSlot ?? this.colorSlot,
      isDeleted: isDeleted ?? this.isDeleted,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (iconCode.present) {
      map['icon_code'] = Variable<int>(iconCode.value);
    }
    if (colorHex.present) {
      map['color_hex'] = Variable<int>(colorHex.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (colorSlot.present) {
      map['color_slot'] = Variable<int>(colorSlot.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (lastUpdated.present) {
      map['last_updated'] = Variable<DateTime>(lastUpdated.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('name: $name, ')
          ..write('iconCode: $iconCode, ')
          ..write('colorHex: $colorHex, ')
          ..write('type: $type, ')
          ..write('description: $description, ')
          ..write('colorSlot: $colorSlot, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('lastUpdated: $lastUpdated, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TagsTable extends Tags with TableInfo<$TagsTable, Tag> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TagsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorHexMeta = const VerificationMeta(
    'colorHex',
  );
  @override
  late final GeneratedColumn<int> colorHex = GeneratedColumn<int>(
    'color_hex',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isDeletedMeta = const VerificationMeta(
    'isDeleted',
  );
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
    'is_deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lastUpdatedMeta = const VerificationMeta(
    'lastUpdated',
  );
  @override
  late final GeneratedColumn<DateTime> lastUpdated = GeneratedColumn<DateTime>(
    'last_updated',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    name,
    colorHex,
    isDeleted,
    lastUpdated,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tags';
  @override
  VerificationContext validateIntegrity(
    Insertable<Tag> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('color_hex')) {
      context.handle(
        _colorHexMeta,
        colorHex.isAcceptableOrUnknown(data['color_hex']!, _colorHexMeta),
      );
    } else if (isInserting) {
      context.missing(_colorHexMeta);
    }
    if (data.containsKey('is_deleted')) {
      context.handle(
        _isDeletedMeta,
        isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta),
      );
    }
    if (data.containsKey('last_updated')) {
      context.handle(
        _lastUpdatedMeta,
        lastUpdated.isAcceptableOrUnknown(
          data['last_updated']!,
          _lastUpdatedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Tag map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Tag(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      colorHex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color_hex'],
      )!,
      isDeleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_deleted'],
      )!,
      lastUpdated: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_updated'],
      ),
    );
  }

  @override
  $TagsTable createAlias(String alias) {
    return $TagsTable(attachedDatabase, alias);
  }
}

class Tag extends DataClass implements Insertable<Tag> {
  final String id;
  final String? userId;
  final String name;
  final int colorHex;
  final bool isDeleted;
  final DateTime? lastUpdated;
  const Tag({
    required this.id,
    this.userId,
    required this.name,
    required this.colorHex,
    required this.isDeleted,
    this.lastUpdated,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || userId != null) {
      map['user_id'] = Variable<String>(userId);
    }
    map['name'] = Variable<String>(name);
    map['color_hex'] = Variable<int>(colorHex);
    map['is_deleted'] = Variable<bool>(isDeleted);
    if (!nullToAbsent || lastUpdated != null) {
      map['last_updated'] = Variable<DateTime>(lastUpdated);
    }
    return map;
  }

  TagsCompanion toCompanion(bool nullToAbsent) {
    return TagsCompanion(
      id: Value(id),
      userId: userId == null && nullToAbsent
          ? const Value.absent()
          : Value(userId),
      name: Value(name),
      colorHex: Value(colorHex),
      isDeleted: Value(isDeleted),
      lastUpdated: lastUpdated == null && nullToAbsent
          ? const Value.absent()
          : Value(lastUpdated),
    );
  }

  factory Tag.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Tag(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String?>(json['userId']),
      name: serializer.fromJson<String>(json['name']),
      colorHex: serializer.fromJson<int>(json['colorHex']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      lastUpdated: serializer.fromJson<DateTime?>(json['lastUpdated']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String?>(userId),
      'name': serializer.toJson<String>(name),
      'colorHex': serializer.toJson<int>(colorHex),
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'lastUpdated': serializer.toJson<DateTime?>(lastUpdated),
    };
  }

  Tag copyWith({
    String? id,
    Value<String?> userId = const Value.absent(),
    String? name,
    int? colorHex,
    bool? isDeleted,
    Value<DateTime?> lastUpdated = const Value.absent(),
  }) => Tag(
    id: id ?? this.id,
    userId: userId.present ? userId.value : this.userId,
    name: name ?? this.name,
    colorHex: colorHex ?? this.colorHex,
    isDeleted: isDeleted ?? this.isDeleted,
    lastUpdated: lastUpdated.present ? lastUpdated.value : this.lastUpdated,
  );
  Tag copyWithCompanion(TagsCompanion data) {
    return Tag(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      name: data.name.present ? data.name.value : this.name,
      colorHex: data.colorHex.present ? data.colorHex.value : this.colorHex,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      lastUpdated: data.lastUpdated.present
          ? data.lastUpdated.value
          : this.lastUpdated,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Tag(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('name: $name, ')
          ..write('colorHex: $colorHex, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('lastUpdated: $lastUpdated')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, userId, name, colorHex, isDeleted, lastUpdated);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Tag &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.name == this.name &&
          other.colorHex == this.colorHex &&
          other.isDeleted == this.isDeleted &&
          other.lastUpdated == this.lastUpdated);
}

class TagsCompanion extends UpdateCompanion<Tag> {
  final Value<String> id;
  final Value<String?> userId;
  final Value<String> name;
  final Value<int> colorHex;
  final Value<bool> isDeleted;
  final Value<DateTime?> lastUpdated;
  final Value<int> rowid;
  const TagsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.name = const Value.absent(),
    this.colorHex = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.lastUpdated = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TagsCompanion.insert({
    required String id,
    this.userId = const Value.absent(),
    required String name,
    required int colorHex,
    this.isDeleted = const Value.absent(),
    this.lastUpdated = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       colorHex = Value(colorHex);
  static Insertable<Tag> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? name,
    Expression<int>? colorHex,
    Expression<bool>? isDeleted,
    Expression<DateTime>? lastUpdated,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (name != null) 'name': name,
      if (colorHex != null) 'color_hex': colorHex,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (lastUpdated != null) 'last_updated': lastUpdated,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TagsCompanion copyWith({
    Value<String>? id,
    Value<String?>? userId,
    Value<String>? name,
    Value<int>? colorHex,
    Value<bool>? isDeleted,
    Value<DateTime?>? lastUpdated,
    Value<int>? rowid,
  }) {
    return TagsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      colorHex: colorHex ?? this.colorHex,
      isDeleted: isDeleted ?? this.isDeleted,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (colorHex.present) {
      map['color_hex'] = Variable<int>(colorHex.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (lastUpdated.present) {
      map['last_updated'] = Variable<DateTime>(lastUpdated.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TagsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('name: $name, ')
          ..write('colorHex: $colorHex, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('lastUpdated: $lastUpdated, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AccountsTable extends Accounts with TableInfo<$AccountsTable, Account> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AccountsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _balanceMeta = const VerificationMeta(
    'balance',
  );
  @override
  late final GeneratedColumn<double> balance = GeneratedColumn<double>(
    'balance',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('EUR'),
  );
  static const VerificationMeta _providerNameMeta = const VerificationMeta(
    'providerName',
  );
  @override
  late final GeneratedColumn<String> providerName = GeneratedColumn<String>(
    'provider_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isDefaultMeta = const VerificationMeta(
    'isDefault',
  );
  @override
  late final GeneratedColumn<bool> isDefault = GeneratedColumn<bool>(
    'is_default',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_default" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _initialBalanceDateMeta =
      const VerificationMeta('initialBalanceDate');
  @override
  late final GeneratedColumn<DateTime> initialBalanceDate =
      GeneratedColumn<DateTime>(
        'initial_balance_date',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _isDeletedMeta = const VerificationMeta(
    'isDeleted',
  );
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
    'is_deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lastUpdatedMeta = const VerificationMeta(
    'lastUpdated',
  );
  @override
  late final GeneratedColumn<DateTime> lastUpdated = GeneratedColumn<DateTime>(
    'last_updated',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    name,
    balance,
    currency,
    providerName,
    isDefault,
    initialBalanceDate,
    isDeleted,
    lastUpdated,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'accounts';
  @override
  VerificationContext validateIntegrity(
    Insertable<Account> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('balance')) {
      context.handle(
        _balanceMeta,
        balance.isAcceptableOrUnknown(data['balance']!, _balanceMeta),
      );
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('provider_name')) {
      context.handle(
        _providerNameMeta,
        providerName.isAcceptableOrUnknown(
          data['provider_name']!,
          _providerNameMeta,
        ),
      );
    }
    if (data.containsKey('is_default')) {
      context.handle(
        _isDefaultMeta,
        isDefault.isAcceptableOrUnknown(data['is_default']!, _isDefaultMeta),
      );
    }
    if (data.containsKey('initial_balance_date')) {
      context.handle(
        _initialBalanceDateMeta,
        initialBalanceDate.isAcceptableOrUnknown(
          data['initial_balance_date']!,
          _initialBalanceDateMeta,
        ),
      );
    }
    if (data.containsKey('is_deleted')) {
      context.handle(
        _isDeletedMeta,
        isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta),
      );
    }
    if (data.containsKey('last_updated')) {
      context.handle(
        _lastUpdatedMeta,
        lastUpdated.isAcceptableOrUnknown(
          data['last_updated']!,
          _lastUpdatedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Account map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Account(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      balance: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}balance'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      providerName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provider_name'],
      ),
      isDefault: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_default'],
      )!,
      initialBalanceDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}initial_balance_date'],
      ),
      isDeleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_deleted'],
      )!,
      lastUpdated: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_updated'],
      ),
    );
  }

  @override
  $AccountsTable createAlias(String alias) {
    return $AccountsTable(attachedDatabase, alias);
  }
}

class Account extends DataClass implements Insertable<Account> {
  final String id;
  final String? userId;
  final String name;
  final double balance;
  final String currency;
  final String? providerName;
  final bool isDefault;
  final DateTime? initialBalanceDate;
  final bool isDeleted;
  final DateTime? lastUpdated;
  const Account({
    required this.id,
    this.userId,
    required this.name,
    required this.balance,
    required this.currency,
    this.providerName,
    required this.isDefault,
    this.initialBalanceDate,
    required this.isDeleted,
    this.lastUpdated,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || userId != null) {
      map['user_id'] = Variable<String>(userId);
    }
    map['name'] = Variable<String>(name);
    map['balance'] = Variable<double>(balance);
    map['currency'] = Variable<String>(currency);
    if (!nullToAbsent || providerName != null) {
      map['provider_name'] = Variable<String>(providerName);
    }
    map['is_default'] = Variable<bool>(isDefault);
    if (!nullToAbsent || initialBalanceDate != null) {
      map['initial_balance_date'] = Variable<DateTime>(initialBalanceDate);
    }
    map['is_deleted'] = Variable<bool>(isDeleted);
    if (!nullToAbsent || lastUpdated != null) {
      map['last_updated'] = Variable<DateTime>(lastUpdated);
    }
    return map;
  }

  AccountsCompanion toCompanion(bool nullToAbsent) {
    return AccountsCompanion(
      id: Value(id),
      userId: userId == null && nullToAbsent
          ? const Value.absent()
          : Value(userId),
      name: Value(name),
      balance: Value(balance),
      currency: Value(currency),
      providerName: providerName == null && nullToAbsent
          ? const Value.absent()
          : Value(providerName),
      isDefault: Value(isDefault),
      initialBalanceDate: initialBalanceDate == null && nullToAbsent
          ? const Value.absent()
          : Value(initialBalanceDate),
      isDeleted: Value(isDeleted),
      lastUpdated: lastUpdated == null && nullToAbsent
          ? const Value.absent()
          : Value(lastUpdated),
    );
  }

  factory Account.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Account(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String?>(json['userId']),
      name: serializer.fromJson<String>(json['name']),
      balance: serializer.fromJson<double>(json['balance']),
      currency: serializer.fromJson<String>(json['currency']),
      providerName: serializer.fromJson<String?>(json['providerName']),
      isDefault: serializer.fromJson<bool>(json['isDefault']),
      initialBalanceDate: serializer.fromJson<DateTime?>(
        json['initialBalanceDate'],
      ),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      lastUpdated: serializer.fromJson<DateTime?>(json['lastUpdated']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String?>(userId),
      'name': serializer.toJson<String>(name),
      'balance': serializer.toJson<double>(balance),
      'currency': serializer.toJson<String>(currency),
      'providerName': serializer.toJson<String?>(providerName),
      'isDefault': serializer.toJson<bool>(isDefault),
      'initialBalanceDate': serializer.toJson<DateTime?>(initialBalanceDate),
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'lastUpdated': serializer.toJson<DateTime?>(lastUpdated),
    };
  }

  Account copyWith({
    String? id,
    Value<String?> userId = const Value.absent(),
    String? name,
    double? balance,
    String? currency,
    Value<String?> providerName = const Value.absent(),
    bool? isDefault,
    Value<DateTime?> initialBalanceDate = const Value.absent(),
    bool? isDeleted,
    Value<DateTime?> lastUpdated = const Value.absent(),
  }) => Account(
    id: id ?? this.id,
    userId: userId.present ? userId.value : this.userId,
    name: name ?? this.name,
    balance: balance ?? this.balance,
    currency: currency ?? this.currency,
    providerName: providerName.present ? providerName.value : this.providerName,
    isDefault: isDefault ?? this.isDefault,
    initialBalanceDate: initialBalanceDate.present
        ? initialBalanceDate.value
        : this.initialBalanceDate,
    isDeleted: isDeleted ?? this.isDeleted,
    lastUpdated: lastUpdated.present ? lastUpdated.value : this.lastUpdated,
  );
  Account copyWithCompanion(AccountsCompanion data) {
    return Account(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      name: data.name.present ? data.name.value : this.name,
      balance: data.balance.present ? data.balance.value : this.balance,
      currency: data.currency.present ? data.currency.value : this.currency,
      providerName: data.providerName.present
          ? data.providerName.value
          : this.providerName,
      isDefault: data.isDefault.present ? data.isDefault.value : this.isDefault,
      initialBalanceDate: data.initialBalanceDate.present
          ? data.initialBalanceDate.value
          : this.initialBalanceDate,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      lastUpdated: data.lastUpdated.present
          ? data.lastUpdated.value
          : this.lastUpdated,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Account(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('name: $name, ')
          ..write('balance: $balance, ')
          ..write('currency: $currency, ')
          ..write('providerName: $providerName, ')
          ..write('isDefault: $isDefault, ')
          ..write('initialBalanceDate: $initialBalanceDate, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('lastUpdated: $lastUpdated')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    name,
    balance,
    currency,
    providerName,
    isDefault,
    initialBalanceDate,
    isDeleted,
    lastUpdated,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Account &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.name == this.name &&
          other.balance == this.balance &&
          other.currency == this.currency &&
          other.providerName == this.providerName &&
          other.isDefault == this.isDefault &&
          other.initialBalanceDate == this.initialBalanceDate &&
          other.isDeleted == this.isDeleted &&
          other.lastUpdated == this.lastUpdated);
}

class AccountsCompanion extends UpdateCompanion<Account> {
  final Value<String> id;
  final Value<String?> userId;
  final Value<String> name;
  final Value<double> balance;
  final Value<String> currency;
  final Value<String?> providerName;
  final Value<bool> isDefault;
  final Value<DateTime?> initialBalanceDate;
  final Value<bool> isDeleted;
  final Value<DateTime?> lastUpdated;
  final Value<int> rowid;
  const AccountsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.name = const Value.absent(),
    this.balance = const Value.absent(),
    this.currency = const Value.absent(),
    this.providerName = const Value.absent(),
    this.isDefault = const Value.absent(),
    this.initialBalanceDate = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.lastUpdated = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AccountsCompanion.insert({
    required String id,
    this.userId = const Value.absent(),
    required String name,
    this.balance = const Value.absent(),
    this.currency = const Value.absent(),
    this.providerName = const Value.absent(),
    this.isDefault = const Value.absent(),
    this.initialBalanceDate = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.lastUpdated = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name);
  static Insertable<Account> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? name,
    Expression<double>? balance,
    Expression<String>? currency,
    Expression<String>? providerName,
    Expression<bool>? isDefault,
    Expression<DateTime>? initialBalanceDate,
    Expression<bool>? isDeleted,
    Expression<DateTime>? lastUpdated,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (name != null) 'name': name,
      if (balance != null) 'balance': balance,
      if (currency != null) 'currency': currency,
      if (providerName != null) 'provider_name': providerName,
      if (isDefault != null) 'is_default': isDefault,
      if (initialBalanceDate != null)
        'initial_balance_date': initialBalanceDate,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (lastUpdated != null) 'last_updated': lastUpdated,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AccountsCompanion copyWith({
    Value<String>? id,
    Value<String?>? userId,
    Value<String>? name,
    Value<double>? balance,
    Value<String>? currency,
    Value<String?>? providerName,
    Value<bool>? isDefault,
    Value<DateTime?>? initialBalanceDate,
    Value<bool>? isDeleted,
    Value<DateTime?>? lastUpdated,
    Value<int>? rowid,
  }) {
    return AccountsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      balance: balance ?? this.balance,
      currency: currency ?? this.currency,
      providerName: providerName ?? this.providerName,
      isDefault: isDefault ?? this.isDefault,
      initialBalanceDate: initialBalanceDate ?? this.initialBalanceDate,
      isDeleted: isDeleted ?? this.isDeleted,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (balance.present) {
      map['balance'] = Variable<double>(balance.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (providerName.present) {
      map['provider_name'] = Variable<String>(providerName.value);
    }
    if (isDefault.present) {
      map['is_default'] = Variable<bool>(isDefault.value);
    }
    if (initialBalanceDate.present) {
      map['initial_balance_date'] = Variable<DateTime>(
        initialBalanceDate.value,
      );
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (lastUpdated.present) {
      map['last_updated'] = Variable<DateTime>(lastUpdated.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AccountsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('name: $name, ')
          ..write('balance: $balance, ')
          ..write('currency: $currency, ')
          ..write('providerName: $providerName, ')
          ..write('isDefault: $isDefault, ')
          ..write('initialBalanceDate: $initialBalanceDate, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('lastUpdated: $lastUpdated, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TransactionsTable extends Transactions
    with TableInfo<$TransactionsTable, Transaction> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransactionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _toAccountIdMeta = const VerificationMeta(
    'toAccountId',
  );
  @override
  late final GeneratedColumn<String> toAccountId = GeneratedColumn<String>(
    'to_account_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('expense'),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>?, String> tags =
      GeneratedColumn<String>(
        'tags',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<List<String>?>($TransactionsTable.$convertertagsn);
  static const VerificationMeta _installmentIdMeta = const VerificationMeta(
    'installmentId',
  );
  @override
  late final GeneratedColumn<String> installmentId = GeneratedColumn<String>(
    'installment_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _othersShareMeta = const VerificationMeta(
    'othersShare',
  );
  @override
  late final GeneratedColumn<double> othersShare = GeneratedColumn<double>(
    'others_share',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _reimbursesIdMeta = const VerificationMeta(
    'reimbursesId',
  );
  @override
  late final GeneratedColumn<String> reimbursesId = GeneratedColumn<String>(
    'reimburses_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _taxCommitmentIdMeta = const VerificationMeta(
    'taxCommitmentId',
  );
  @override
  late final GeneratedColumn<String> taxCommitmentId = GeneratedColumn<String>(
    'tax_commitment_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isDeletedMeta = const VerificationMeta(
    'isDeleted',
  );
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
    'is_deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lastUpdatedMeta = const VerificationMeta(
    'lastUpdated',
  );
  @override
  late final GeneratedColumn<DateTime> lastUpdated = GeneratedColumn<DateTime>(
    'last_updated',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    accountId,
    toAccountId,
    amount,
    description,
    category,
    type,
    date,
    tags,
    installmentId,
    othersShare,
    reimbursesId,
    taxCommitmentId,
    isDeleted,
    lastUpdated,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transactions';
  @override
  VerificationContext validateIntegrity(
    Insertable<Transaction> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    }
    if (data.containsKey('to_account_id')) {
      context.handle(
        _toAccountIdMeta,
        toAccountId.isAcceptableOrUnknown(
          data['to_account_id']!,
          _toAccountIdMeta,
        ),
      );
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('installment_id')) {
      context.handle(
        _installmentIdMeta,
        installmentId.isAcceptableOrUnknown(
          data['installment_id']!,
          _installmentIdMeta,
        ),
      );
    }
    if (data.containsKey('others_share')) {
      context.handle(
        _othersShareMeta,
        othersShare.isAcceptableOrUnknown(
          data['others_share']!,
          _othersShareMeta,
        ),
      );
    }
    if (data.containsKey('reimburses_id')) {
      context.handle(
        _reimbursesIdMeta,
        reimbursesId.isAcceptableOrUnknown(
          data['reimburses_id']!,
          _reimbursesIdMeta,
        ),
      );
    }
    if (data.containsKey('tax_commitment_id')) {
      context.handle(
        _taxCommitmentIdMeta,
        taxCommitmentId.isAcceptableOrUnknown(
          data['tax_commitment_id']!,
          _taxCommitmentIdMeta,
        ),
      );
    }
    if (data.containsKey('is_deleted')) {
      context.handle(
        _isDeletedMeta,
        isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta),
      );
    }
    if (data.containsKey('last_updated')) {
      context.handle(
        _lastUpdatedMeta,
        lastUpdated.isAcceptableOrUnknown(
          data['last_updated']!,
          _lastUpdatedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Transaction map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Transaction(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      ),
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      ),
      toAccountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}to_account_id'],
      ),
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      tags: $TransactionsTable.$convertertagsn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}tags'],
        ),
      ),
      installmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}installment_id'],
      ),
      othersShare: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}others_share'],
      )!,
      reimbursesId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reimburses_id'],
      ),
      taxCommitmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tax_commitment_id'],
      ),
      isDeleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_deleted'],
      )!,
      lastUpdated: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_updated'],
      ),
    );
  }

  @override
  $TransactionsTable createAlias(String alias) {
    return $TransactionsTable(attachedDatabase, alias);
  }

  static TypeConverter<List<String>, String> $convertertags =
      const ListStringConverter();
  static TypeConverter<List<String>?, String?> $convertertagsn =
      NullAwareTypeConverter.wrap($convertertags);
}

class Transaction extends DataClass implements Insertable<Transaction> {
  final String id;
  final String? userId;
  final String? accountId;
  final String? toAccountId;
  final double amount;
  final String description;
  final String category;
  final String type;
  final DateTime date;
  final List<String>? tags;

  /// Id of the [Installments] plan this charge pays a rate of, null otherwise.
  /// Not a real FK: rows arrive from sync in any order, so referential
  /// integrity is enforced nowhere and a dangling id just reads as unlinked.
  final String? installmentId;

  /// Euros the others owe on this expense (a shared bill the owner paid in
  /// full), positive; `0` = not shared. Meaningful only on `type = 'expense'`,
  /// 0 on every other type. The analytics count `|amount| − othersShare`.
  final double othersShare;

  /// Id of the shared expense this income pays back, null = not a
  /// reimbursement. Meaningful only on an income. Not a real FK, for the same
  /// reason as [installmentId]: rows arrive from sync in any order.
  final String? reimbursesId;

  /// The tax commitment this expense pays (`commitmentId` in models/piva.dart,
  /// `<year>:<slot>` or the id of a deadline added by hand), null = none.
  /// Meaningful only on an expense. Not a real FK: a commitment is derived.
  final String? taxCommitmentId;
  final bool isDeleted;
  final DateTime? lastUpdated;
  const Transaction({
    required this.id,
    this.userId,
    this.accountId,
    this.toAccountId,
    required this.amount,
    required this.description,
    required this.category,
    required this.type,
    required this.date,
    this.tags,
    this.installmentId,
    required this.othersShare,
    this.reimbursesId,
    this.taxCommitmentId,
    required this.isDeleted,
    this.lastUpdated,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || userId != null) {
      map['user_id'] = Variable<String>(userId);
    }
    if (!nullToAbsent || accountId != null) {
      map['account_id'] = Variable<String>(accountId);
    }
    if (!nullToAbsent || toAccountId != null) {
      map['to_account_id'] = Variable<String>(toAccountId);
    }
    map['amount'] = Variable<double>(amount);
    map['description'] = Variable<String>(description);
    map['category'] = Variable<String>(category);
    map['type'] = Variable<String>(type);
    map['date'] = Variable<DateTime>(date);
    if (!nullToAbsent || tags != null) {
      map['tags'] = Variable<String>(
        $TransactionsTable.$convertertagsn.toSql(tags),
      );
    }
    if (!nullToAbsent || installmentId != null) {
      map['installment_id'] = Variable<String>(installmentId);
    }
    map['others_share'] = Variable<double>(othersShare);
    if (!nullToAbsent || reimbursesId != null) {
      map['reimburses_id'] = Variable<String>(reimbursesId);
    }
    if (!nullToAbsent || taxCommitmentId != null) {
      map['tax_commitment_id'] = Variable<String>(taxCommitmentId);
    }
    map['is_deleted'] = Variable<bool>(isDeleted);
    if (!nullToAbsent || lastUpdated != null) {
      map['last_updated'] = Variable<DateTime>(lastUpdated);
    }
    return map;
  }

  TransactionsCompanion toCompanion(bool nullToAbsent) {
    return TransactionsCompanion(
      id: Value(id),
      userId: userId == null && nullToAbsent
          ? const Value.absent()
          : Value(userId),
      accountId: accountId == null && nullToAbsent
          ? const Value.absent()
          : Value(accountId),
      toAccountId: toAccountId == null && nullToAbsent
          ? const Value.absent()
          : Value(toAccountId),
      amount: Value(amount),
      description: Value(description),
      category: Value(category),
      type: Value(type),
      date: Value(date),
      tags: tags == null && nullToAbsent ? const Value.absent() : Value(tags),
      installmentId: installmentId == null && nullToAbsent
          ? const Value.absent()
          : Value(installmentId),
      othersShare: Value(othersShare),
      reimbursesId: reimbursesId == null && nullToAbsent
          ? const Value.absent()
          : Value(reimbursesId),
      taxCommitmentId: taxCommitmentId == null && nullToAbsent
          ? const Value.absent()
          : Value(taxCommitmentId),
      isDeleted: Value(isDeleted),
      lastUpdated: lastUpdated == null && nullToAbsent
          ? const Value.absent()
          : Value(lastUpdated),
    );
  }

  factory Transaction.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Transaction(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String?>(json['userId']),
      accountId: serializer.fromJson<String?>(json['accountId']),
      toAccountId: serializer.fromJson<String?>(json['toAccountId']),
      amount: serializer.fromJson<double>(json['amount']),
      description: serializer.fromJson<String>(json['description']),
      category: serializer.fromJson<String>(json['category']),
      type: serializer.fromJson<String>(json['type']),
      date: serializer.fromJson<DateTime>(json['date']),
      tags: serializer.fromJson<List<String>?>(json['tags']),
      installmentId: serializer.fromJson<String?>(json['installmentId']),
      othersShare: serializer.fromJson<double>(json['othersShare']),
      reimbursesId: serializer.fromJson<String?>(json['reimbursesId']),
      taxCommitmentId: serializer.fromJson<String?>(json['taxCommitmentId']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      lastUpdated: serializer.fromJson<DateTime?>(json['lastUpdated']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String?>(userId),
      'accountId': serializer.toJson<String?>(accountId),
      'toAccountId': serializer.toJson<String?>(toAccountId),
      'amount': serializer.toJson<double>(amount),
      'description': serializer.toJson<String>(description),
      'category': serializer.toJson<String>(category),
      'type': serializer.toJson<String>(type),
      'date': serializer.toJson<DateTime>(date),
      'tags': serializer.toJson<List<String>?>(tags),
      'installmentId': serializer.toJson<String?>(installmentId),
      'othersShare': serializer.toJson<double>(othersShare),
      'reimbursesId': serializer.toJson<String?>(reimbursesId),
      'taxCommitmentId': serializer.toJson<String?>(taxCommitmentId),
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'lastUpdated': serializer.toJson<DateTime?>(lastUpdated),
    };
  }

  Transaction copyWith({
    String? id,
    Value<String?> userId = const Value.absent(),
    Value<String?> accountId = const Value.absent(),
    Value<String?> toAccountId = const Value.absent(),
    double? amount,
    String? description,
    String? category,
    String? type,
    DateTime? date,
    Value<List<String>?> tags = const Value.absent(),
    Value<String?> installmentId = const Value.absent(),
    double? othersShare,
    Value<String?> reimbursesId = const Value.absent(),
    Value<String?> taxCommitmentId = const Value.absent(),
    bool? isDeleted,
    Value<DateTime?> lastUpdated = const Value.absent(),
  }) => Transaction(
    id: id ?? this.id,
    userId: userId.present ? userId.value : this.userId,
    accountId: accountId.present ? accountId.value : this.accountId,
    toAccountId: toAccountId.present ? toAccountId.value : this.toAccountId,
    amount: amount ?? this.amount,
    description: description ?? this.description,
    category: category ?? this.category,
    type: type ?? this.type,
    date: date ?? this.date,
    tags: tags.present ? tags.value : this.tags,
    installmentId: installmentId.present
        ? installmentId.value
        : this.installmentId,
    othersShare: othersShare ?? this.othersShare,
    reimbursesId: reimbursesId.present ? reimbursesId.value : this.reimbursesId,
    taxCommitmentId: taxCommitmentId.present
        ? taxCommitmentId.value
        : this.taxCommitmentId,
    isDeleted: isDeleted ?? this.isDeleted,
    lastUpdated: lastUpdated.present ? lastUpdated.value : this.lastUpdated,
  );
  Transaction copyWithCompanion(TransactionsCompanion data) {
    return Transaction(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      toAccountId: data.toAccountId.present
          ? data.toAccountId.value
          : this.toAccountId,
      amount: data.amount.present ? data.amount.value : this.amount,
      description: data.description.present
          ? data.description.value
          : this.description,
      category: data.category.present ? data.category.value : this.category,
      type: data.type.present ? data.type.value : this.type,
      date: data.date.present ? data.date.value : this.date,
      tags: data.tags.present ? data.tags.value : this.tags,
      installmentId: data.installmentId.present
          ? data.installmentId.value
          : this.installmentId,
      othersShare: data.othersShare.present
          ? data.othersShare.value
          : this.othersShare,
      reimbursesId: data.reimbursesId.present
          ? data.reimbursesId.value
          : this.reimbursesId,
      taxCommitmentId: data.taxCommitmentId.present
          ? data.taxCommitmentId.value
          : this.taxCommitmentId,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      lastUpdated: data.lastUpdated.present
          ? data.lastUpdated.value
          : this.lastUpdated,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Transaction(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('accountId: $accountId, ')
          ..write('toAccountId: $toAccountId, ')
          ..write('amount: $amount, ')
          ..write('description: $description, ')
          ..write('category: $category, ')
          ..write('type: $type, ')
          ..write('date: $date, ')
          ..write('tags: $tags, ')
          ..write('installmentId: $installmentId, ')
          ..write('othersShare: $othersShare, ')
          ..write('reimbursesId: $reimbursesId, ')
          ..write('taxCommitmentId: $taxCommitmentId, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('lastUpdated: $lastUpdated')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    accountId,
    toAccountId,
    amount,
    description,
    category,
    type,
    date,
    tags,
    installmentId,
    othersShare,
    reimbursesId,
    taxCommitmentId,
    isDeleted,
    lastUpdated,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Transaction &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.accountId == this.accountId &&
          other.toAccountId == this.toAccountId &&
          other.amount == this.amount &&
          other.description == this.description &&
          other.category == this.category &&
          other.type == this.type &&
          other.date == this.date &&
          other.tags == this.tags &&
          other.installmentId == this.installmentId &&
          other.othersShare == this.othersShare &&
          other.reimbursesId == this.reimbursesId &&
          other.taxCommitmentId == this.taxCommitmentId &&
          other.isDeleted == this.isDeleted &&
          other.lastUpdated == this.lastUpdated);
}

class TransactionsCompanion extends UpdateCompanion<Transaction> {
  final Value<String> id;
  final Value<String?> userId;
  final Value<String?> accountId;
  final Value<String?> toAccountId;
  final Value<double> amount;
  final Value<String> description;
  final Value<String> category;
  final Value<String> type;
  final Value<DateTime> date;
  final Value<List<String>?> tags;
  final Value<String?> installmentId;
  final Value<double> othersShare;
  final Value<String?> reimbursesId;
  final Value<String?> taxCommitmentId;
  final Value<bool> isDeleted;
  final Value<DateTime?> lastUpdated;
  final Value<int> rowid;
  const TransactionsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.accountId = const Value.absent(),
    this.toAccountId = const Value.absent(),
    this.amount = const Value.absent(),
    this.description = const Value.absent(),
    this.category = const Value.absent(),
    this.type = const Value.absent(),
    this.date = const Value.absent(),
    this.tags = const Value.absent(),
    this.installmentId = const Value.absent(),
    this.othersShare = const Value.absent(),
    this.reimbursesId = const Value.absent(),
    this.taxCommitmentId = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.lastUpdated = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TransactionsCompanion.insert({
    required String id,
    this.userId = const Value.absent(),
    this.accountId = const Value.absent(),
    this.toAccountId = const Value.absent(),
    required double amount,
    required String description,
    required String category,
    this.type = const Value.absent(),
    required DateTime date,
    this.tags = const Value.absent(),
    this.installmentId = const Value.absent(),
    this.othersShare = const Value.absent(),
    this.reimbursesId = const Value.absent(),
    this.taxCommitmentId = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.lastUpdated = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       amount = Value(amount),
       description = Value(description),
       category = Value(category),
       date = Value(date);
  static Insertable<Transaction> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? accountId,
    Expression<String>? toAccountId,
    Expression<double>? amount,
    Expression<String>? description,
    Expression<String>? category,
    Expression<String>? type,
    Expression<DateTime>? date,
    Expression<String>? tags,
    Expression<String>? installmentId,
    Expression<double>? othersShare,
    Expression<String>? reimbursesId,
    Expression<String>? taxCommitmentId,
    Expression<bool>? isDeleted,
    Expression<DateTime>? lastUpdated,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (accountId != null) 'account_id': accountId,
      if (toAccountId != null) 'to_account_id': toAccountId,
      if (amount != null) 'amount': amount,
      if (description != null) 'description': description,
      if (category != null) 'category': category,
      if (type != null) 'type': type,
      if (date != null) 'date': date,
      if (tags != null) 'tags': tags,
      if (installmentId != null) 'installment_id': installmentId,
      if (othersShare != null) 'others_share': othersShare,
      if (reimbursesId != null) 'reimburses_id': reimbursesId,
      if (taxCommitmentId != null) 'tax_commitment_id': taxCommitmentId,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (lastUpdated != null) 'last_updated': lastUpdated,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TransactionsCompanion copyWith({
    Value<String>? id,
    Value<String?>? userId,
    Value<String?>? accountId,
    Value<String?>? toAccountId,
    Value<double>? amount,
    Value<String>? description,
    Value<String>? category,
    Value<String>? type,
    Value<DateTime>? date,
    Value<List<String>?>? tags,
    Value<String?>? installmentId,
    Value<double>? othersShare,
    Value<String?>? reimbursesId,
    Value<String?>? taxCommitmentId,
    Value<bool>? isDeleted,
    Value<DateTime?>? lastUpdated,
    Value<int>? rowid,
  }) {
    return TransactionsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      accountId: accountId ?? this.accountId,
      toAccountId: toAccountId ?? this.toAccountId,
      amount: amount ?? this.amount,
      description: description ?? this.description,
      category: category ?? this.category,
      type: type ?? this.type,
      date: date ?? this.date,
      tags: tags ?? this.tags,
      installmentId: installmentId ?? this.installmentId,
      othersShare: othersShare ?? this.othersShare,
      reimbursesId: reimbursesId ?? this.reimbursesId,
      taxCommitmentId: taxCommitmentId ?? this.taxCommitmentId,
      isDeleted: isDeleted ?? this.isDeleted,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (toAccountId.present) {
      map['to_account_id'] = Variable<String>(toAccountId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (tags.present) {
      map['tags'] = Variable<String>(
        $TransactionsTable.$convertertagsn.toSql(tags.value),
      );
    }
    if (installmentId.present) {
      map['installment_id'] = Variable<String>(installmentId.value);
    }
    if (othersShare.present) {
      map['others_share'] = Variable<double>(othersShare.value);
    }
    if (reimbursesId.present) {
      map['reimburses_id'] = Variable<String>(reimbursesId.value);
    }
    if (taxCommitmentId.present) {
      map['tax_commitment_id'] = Variable<String>(taxCommitmentId.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (lastUpdated.present) {
      map['last_updated'] = Variable<DateTime>(lastUpdated.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('accountId: $accountId, ')
          ..write('toAccountId: $toAccountId, ')
          ..write('amount: $amount, ')
          ..write('description: $description, ')
          ..write('category: $category, ')
          ..write('type: $type, ')
          ..write('date: $date, ')
          ..write('tags: $tags, ')
          ..write('installmentId: $installmentId, ')
          ..write('othersShare: $othersShare, ')
          ..write('reimbursesId: $reimbursesId, ')
          ..write('taxCommitmentId: $taxCommitmentId, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('lastUpdated: $lastUpdated, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BudgetsTable extends Budgets with TableInfo<$BudgetsTable, Budget> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BudgetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _limitAmountMeta = const VerificationMeta(
    'limitAmount',
  );
  @override
  late final GeneratedColumn<double> limitAmount = GeneratedColumn<double>(
    'limit_amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _periodMeta = const VerificationMeta('period');
  @override
  late final GeneratedColumn<String> period = GeneratedColumn<String>(
    'period',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isDeletedMeta = const VerificationMeta(
    'isDeleted',
  );
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
    'is_deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lastUpdatedMeta = const VerificationMeta(
    'lastUpdated',
  );
  @override
  late final GeneratedColumn<DateTime> lastUpdated = GeneratedColumn<DateTime>(
    'last_updated',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    category,
    limitAmount,
    period,
    isDeleted,
    lastUpdated,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'budgets';
  @override
  VerificationContext validateIntegrity(
    Insertable<Budget> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('limit_amount')) {
      context.handle(
        _limitAmountMeta,
        limitAmount.isAcceptableOrUnknown(
          data['limit_amount']!,
          _limitAmountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_limitAmountMeta);
    }
    if (data.containsKey('period')) {
      context.handle(
        _periodMeta,
        period.isAcceptableOrUnknown(data['period']!, _periodMeta),
      );
    } else if (isInserting) {
      context.missing(_periodMeta);
    }
    if (data.containsKey('is_deleted')) {
      context.handle(
        _isDeletedMeta,
        isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta),
      );
    }
    if (data.containsKey('last_updated')) {
      context.handle(
        _lastUpdatedMeta,
        lastUpdated.isAcceptableOrUnknown(
          data['last_updated']!,
          _lastUpdatedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Budget map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Budget(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      ),
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      limitAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}limit_amount'],
      )!,
      period: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}period'],
      )!,
      isDeleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_deleted'],
      )!,
      lastUpdated: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_updated'],
      ),
    );
  }

  @override
  $BudgetsTable createAlias(String alias) {
    return $BudgetsTable(attachedDatabase, alias);
  }
}

class Budget extends DataClass implements Insertable<Budget> {
  final String id;
  final String? userId;
  final String category;
  final double limitAmount;
  final String period;
  final bool isDeleted;
  final DateTime? lastUpdated;
  const Budget({
    required this.id,
    this.userId,
    required this.category,
    required this.limitAmount,
    required this.period,
    required this.isDeleted,
    this.lastUpdated,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || userId != null) {
      map['user_id'] = Variable<String>(userId);
    }
    map['category'] = Variable<String>(category);
    map['limit_amount'] = Variable<double>(limitAmount);
    map['period'] = Variable<String>(period);
    map['is_deleted'] = Variable<bool>(isDeleted);
    if (!nullToAbsent || lastUpdated != null) {
      map['last_updated'] = Variable<DateTime>(lastUpdated);
    }
    return map;
  }

  BudgetsCompanion toCompanion(bool nullToAbsent) {
    return BudgetsCompanion(
      id: Value(id),
      userId: userId == null && nullToAbsent
          ? const Value.absent()
          : Value(userId),
      category: Value(category),
      limitAmount: Value(limitAmount),
      period: Value(period),
      isDeleted: Value(isDeleted),
      lastUpdated: lastUpdated == null && nullToAbsent
          ? const Value.absent()
          : Value(lastUpdated),
    );
  }

  factory Budget.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Budget(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String?>(json['userId']),
      category: serializer.fromJson<String>(json['category']),
      limitAmount: serializer.fromJson<double>(json['limitAmount']),
      period: serializer.fromJson<String>(json['period']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      lastUpdated: serializer.fromJson<DateTime?>(json['lastUpdated']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String?>(userId),
      'category': serializer.toJson<String>(category),
      'limitAmount': serializer.toJson<double>(limitAmount),
      'period': serializer.toJson<String>(period),
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'lastUpdated': serializer.toJson<DateTime?>(lastUpdated),
    };
  }

  Budget copyWith({
    String? id,
    Value<String?> userId = const Value.absent(),
    String? category,
    double? limitAmount,
    String? period,
    bool? isDeleted,
    Value<DateTime?> lastUpdated = const Value.absent(),
  }) => Budget(
    id: id ?? this.id,
    userId: userId.present ? userId.value : this.userId,
    category: category ?? this.category,
    limitAmount: limitAmount ?? this.limitAmount,
    period: period ?? this.period,
    isDeleted: isDeleted ?? this.isDeleted,
    lastUpdated: lastUpdated.present ? lastUpdated.value : this.lastUpdated,
  );
  Budget copyWithCompanion(BudgetsCompanion data) {
    return Budget(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      category: data.category.present ? data.category.value : this.category,
      limitAmount: data.limitAmount.present
          ? data.limitAmount.value
          : this.limitAmount,
      period: data.period.present ? data.period.value : this.period,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      lastUpdated: data.lastUpdated.present
          ? data.lastUpdated.value
          : this.lastUpdated,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Budget(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('category: $category, ')
          ..write('limitAmount: $limitAmount, ')
          ..write('period: $period, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('lastUpdated: $lastUpdated')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    category,
    limitAmount,
    period,
    isDeleted,
    lastUpdated,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Budget &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.category == this.category &&
          other.limitAmount == this.limitAmount &&
          other.period == this.period &&
          other.isDeleted == this.isDeleted &&
          other.lastUpdated == this.lastUpdated);
}

class BudgetsCompanion extends UpdateCompanion<Budget> {
  final Value<String> id;
  final Value<String?> userId;
  final Value<String> category;
  final Value<double> limitAmount;
  final Value<String> period;
  final Value<bool> isDeleted;
  final Value<DateTime?> lastUpdated;
  final Value<int> rowid;
  const BudgetsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.category = const Value.absent(),
    this.limitAmount = const Value.absent(),
    this.period = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.lastUpdated = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BudgetsCompanion.insert({
    required String id,
    this.userId = const Value.absent(),
    required String category,
    required double limitAmount,
    required String period,
    this.isDeleted = const Value.absent(),
    this.lastUpdated = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       category = Value(category),
       limitAmount = Value(limitAmount),
       period = Value(period);
  static Insertable<Budget> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? category,
    Expression<double>? limitAmount,
    Expression<String>? period,
    Expression<bool>? isDeleted,
    Expression<DateTime>? lastUpdated,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (category != null) 'category': category,
      if (limitAmount != null) 'limit_amount': limitAmount,
      if (period != null) 'period': period,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (lastUpdated != null) 'last_updated': lastUpdated,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BudgetsCompanion copyWith({
    Value<String>? id,
    Value<String?>? userId,
    Value<String>? category,
    Value<double>? limitAmount,
    Value<String>? period,
    Value<bool>? isDeleted,
    Value<DateTime?>? lastUpdated,
    Value<int>? rowid,
  }) {
    return BudgetsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      category: category ?? this.category,
      limitAmount: limitAmount ?? this.limitAmount,
      period: period ?? this.period,
      isDeleted: isDeleted ?? this.isDeleted,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (limitAmount.present) {
      map['limit_amount'] = Variable<double>(limitAmount.value);
    }
    if (period.present) {
      map['period'] = Variable<String>(period.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (lastUpdated.present) {
      map['last_updated'] = Variable<DateTime>(lastUpdated.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BudgetsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('category: $category, ')
          ..write('limitAmount: $limitAmount, ')
          ..write('period: $period, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('lastUpdated: $lastUpdated, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InstallmentsTable extends Installments
    with TableInfo<$InstallmentsTable, Installment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InstallmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalAmountMeta = const VerificationMeta(
    'totalAmount',
  );
  @override
  late final GeneratedColumn<double> totalAmount = GeneratedColumn<double>(
    'total_amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _installmentCountMeta = const VerificationMeta(
    'installmentCount',
  );
  @override
  late final GeneratedColumn<int> installmentCount = GeneratedColumn<int>(
    'installment_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<DateTime> startDate = GeneratedColumn<DateTime>(
    'start_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _downPaymentMeta = const VerificationMeta(
    'downPayment',
  );
  @override
  late final GeneratedColumn<double> downPayment = GeneratedColumn<double>(
    'down_payment',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<Rate>?, String> schedule =
      GeneratedColumn<String>(
        'schedule',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<List<Rate>?>($InstallmentsTable.$converterschedulen);
  static const VerificationMeta _isDeletedMeta = const VerificationMeta(
    'isDeleted',
  );
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
    'is_deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lastUpdatedMeta = const VerificationMeta(
    'lastUpdated',
  );
  @override
  late final GeneratedColumn<DateTime> lastUpdated = GeneratedColumn<DateTime>(
    'last_updated',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    description,
    totalAmount,
    installmentCount,
    startDate,
    category,
    accountId,
    downPayment,
    schedule,
    isDeleted,
    lastUpdated,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'installments';
  @override
  VerificationContext validateIntegrity(
    Insertable<Installment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('total_amount')) {
      context.handle(
        _totalAmountMeta,
        totalAmount.isAcceptableOrUnknown(
          data['total_amount']!,
          _totalAmountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalAmountMeta);
    }
    if (data.containsKey('installment_count')) {
      context.handle(
        _installmentCountMeta,
        installmentCount.isAcceptableOrUnknown(
          data['installment_count']!,
          _installmentCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_installmentCountMeta);
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    }
    if (data.containsKey('down_payment')) {
      context.handle(
        _downPaymentMeta,
        downPayment.isAcceptableOrUnknown(
          data['down_payment']!,
          _downPaymentMeta,
        ),
      );
    }
    if (data.containsKey('is_deleted')) {
      context.handle(
        _isDeletedMeta,
        isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta),
      );
    }
    if (data.containsKey('last_updated')) {
      context.handle(
        _lastUpdatedMeta,
        lastUpdated.isAcceptableOrUnknown(
          data['last_updated']!,
          _lastUpdatedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Installment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Installment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      ),
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      totalAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total_amount'],
      )!,
      installmentCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}installment_count'],
      )!,
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start_date'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      ),
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      ),
      downPayment: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}down_payment'],
      )!,
      schedule: $InstallmentsTable.$converterschedulen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}schedule'],
        ),
      ),
      isDeleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_deleted'],
      )!,
      lastUpdated: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_updated'],
      ),
    );
  }

  @override
  $InstallmentsTable createAlias(String alias) {
    return $InstallmentsTable(attachedDatabase, alias);
  }

  static TypeConverter<List<Rate>, String> $converterschedule =
      const RateScheduleConverter();
  static TypeConverter<List<Rate>?, String?> $converterschedulen =
      NullAwareTypeConverter.wrap($converterschedule);
}

class Installment extends DataClass implements Insertable<Installment> {
  final String id;
  final String? userId;
  final String description;
  final double totalAmount;
  final int installmentCount;
  final DateTime startDate;
  final String? category;
  final String? accountId;

  /// Paid at the purchase, never a rate; `0` = none.
  final double downPayment;

  /// The rates typed by hand; NULL (never known here) or empty = equal monthly
  /// rates.
  final List<Rate>? schedule;
  final bool isDeleted;
  final DateTime? lastUpdated;
  const Installment({
    required this.id,
    this.userId,
    required this.description,
    required this.totalAmount,
    required this.installmentCount,
    required this.startDate,
    this.category,
    this.accountId,
    required this.downPayment,
    this.schedule,
    required this.isDeleted,
    this.lastUpdated,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || userId != null) {
      map['user_id'] = Variable<String>(userId);
    }
    map['description'] = Variable<String>(description);
    map['total_amount'] = Variable<double>(totalAmount);
    map['installment_count'] = Variable<int>(installmentCount);
    map['start_date'] = Variable<DateTime>(startDate);
    if (!nullToAbsent || category != null) {
      map['category'] = Variable<String>(category);
    }
    if (!nullToAbsent || accountId != null) {
      map['account_id'] = Variable<String>(accountId);
    }
    map['down_payment'] = Variable<double>(downPayment);
    if (!nullToAbsent || schedule != null) {
      map['schedule'] = Variable<String>(
        $InstallmentsTable.$converterschedulen.toSql(schedule),
      );
    }
    map['is_deleted'] = Variable<bool>(isDeleted);
    if (!nullToAbsent || lastUpdated != null) {
      map['last_updated'] = Variable<DateTime>(lastUpdated);
    }
    return map;
  }

  InstallmentsCompanion toCompanion(bool nullToAbsent) {
    return InstallmentsCompanion(
      id: Value(id),
      userId: userId == null && nullToAbsent
          ? const Value.absent()
          : Value(userId),
      description: Value(description),
      totalAmount: Value(totalAmount),
      installmentCount: Value(installmentCount),
      startDate: Value(startDate),
      category: category == null && nullToAbsent
          ? const Value.absent()
          : Value(category),
      accountId: accountId == null && nullToAbsent
          ? const Value.absent()
          : Value(accountId),
      downPayment: Value(downPayment),
      schedule: schedule == null && nullToAbsent
          ? const Value.absent()
          : Value(schedule),
      isDeleted: Value(isDeleted),
      lastUpdated: lastUpdated == null && nullToAbsent
          ? const Value.absent()
          : Value(lastUpdated),
    );
  }

  factory Installment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Installment(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String?>(json['userId']),
      description: serializer.fromJson<String>(json['description']),
      totalAmount: serializer.fromJson<double>(json['totalAmount']),
      installmentCount: serializer.fromJson<int>(json['installmentCount']),
      startDate: serializer.fromJson<DateTime>(json['startDate']),
      category: serializer.fromJson<String?>(json['category']),
      accountId: serializer.fromJson<String?>(json['accountId']),
      downPayment: serializer.fromJson<double>(json['downPayment']),
      schedule: serializer.fromJson<List<Rate>?>(json['schedule']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      lastUpdated: serializer.fromJson<DateTime?>(json['lastUpdated']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String?>(userId),
      'description': serializer.toJson<String>(description),
      'totalAmount': serializer.toJson<double>(totalAmount),
      'installmentCount': serializer.toJson<int>(installmentCount),
      'startDate': serializer.toJson<DateTime>(startDate),
      'category': serializer.toJson<String?>(category),
      'accountId': serializer.toJson<String?>(accountId),
      'downPayment': serializer.toJson<double>(downPayment),
      'schedule': serializer.toJson<List<Rate>?>(schedule),
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'lastUpdated': serializer.toJson<DateTime?>(lastUpdated),
    };
  }

  Installment copyWith({
    String? id,
    Value<String?> userId = const Value.absent(),
    String? description,
    double? totalAmount,
    int? installmentCount,
    DateTime? startDate,
    Value<String?> category = const Value.absent(),
    Value<String?> accountId = const Value.absent(),
    double? downPayment,
    Value<List<Rate>?> schedule = const Value.absent(),
    bool? isDeleted,
    Value<DateTime?> lastUpdated = const Value.absent(),
  }) => Installment(
    id: id ?? this.id,
    userId: userId.present ? userId.value : this.userId,
    description: description ?? this.description,
    totalAmount: totalAmount ?? this.totalAmount,
    installmentCount: installmentCount ?? this.installmentCount,
    startDate: startDate ?? this.startDate,
    category: category.present ? category.value : this.category,
    accountId: accountId.present ? accountId.value : this.accountId,
    downPayment: downPayment ?? this.downPayment,
    schedule: schedule.present ? schedule.value : this.schedule,
    isDeleted: isDeleted ?? this.isDeleted,
    lastUpdated: lastUpdated.present ? lastUpdated.value : this.lastUpdated,
  );
  Installment copyWithCompanion(InstallmentsCompanion data) {
    return Installment(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      description: data.description.present
          ? data.description.value
          : this.description,
      totalAmount: data.totalAmount.present
          ? data.totalAmount.value
          : this.totalAmount,
      installmentCount: data.installmentCount.present
          ? data.installmentCount.value
          : this.installmentCount,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      category: data.category.present ? data.category.value : this.category,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      downPayment: data.downPayment.present
          ? data.downPayment.value
          : this.downPayment,
      schedule: data.schedule.present ? data.schedule.value : this.schedule,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      lastUpdated: data.lastUpdated.present
          ? data.lastUpdated.value
          : this.lastUpdated,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Installment(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('description: $description, ')
          ..write('totalAmount: $totalAmount, ')
          ..write('installmentCount: $installmentCount, ')
          ..write('startDate: $startDate, ')
          ..write('category: $category, ')
          ..write('accountId: $accountId, ')
          ..write('downPayment: $downPayment, ')
          ..write('schedule: $schedule, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('lastUpdated: $lastUpdated')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    description,
    totalAmount,
    installmentCount,
    startDate,
    category,
    accountId,
    downPayment,
    schedule,
    isDeleted,
    lastUpdated,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Installment &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.description == this.description &&
          other.totalAmount == this.totalAmount &&
          other.installmentCount == this.installmentCount &&
          other.startDate == this.startDate &&
          other.category == this.category &&
          other.accountId == this.accountId &&
          other.downPayment == this.downPayment &&
          other.schedule == this.schedule &&
          other.isDeleted == this.isDeleted &&
          other.lastUpdated == this.lastUpdated);
}

class InstallmentsCompanion extends UpdateCompanion<Installment> {
  final Value<String> id;
  final Value<String?> userId;
  final Value<String> description;
  final Value<double> totalAmount;
  final Value<int> installmentCount;
  final Value<DateTime> startDate;
  final Value<String?> category;
  final Value<String?> accountId;
  final Value<double> downPayment;
  final Value<List<Rate>?> schedule;
  final Value<bool> isDeleted;
  final Value<DateTime?> lastUpdated;
  final Value<int> rowid;
  const InstallmentsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.description = const Value.absent(),
    this.totalAmount = const Value.absent(),
    this.installmentCount = const Value.absent(),
    this.startDate = const Value.absent(),
    this.category = const Value.absent(),
    this.accountId = const Value.absent(),
    this.downPayment = const Value.absent(),
    this.schedule = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.lastUpdated = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InstallmentsCompanion.insert({
    required String id,
    this.userId = const Value.absent(),
    required String description,
    required double totalAmount,
    required int installmentCount,
    required DateTime startDate,
    this.category = const Value.absent(),
    this.accountId = const Value.absent(),
    this.downPayment = const Value.absent(),
    this.schedule = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.lastUpdated = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       description = Value(description),
       totalAmount = Value(totalAmount),
       installmentCount = Value(installmentCount),
       startDate = Value(startDate);
  static Insertable<Installment> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? description,
    Expression<double>? totalAmount,
    Expression<int>? installmentCount,
    Expression<DateTime>? startDate,
    Expression<String>? category,
    Expression<String>? accountId,
    Expression<double>? downPayment,
    Expression<String>? schedule,
    Expression<bool>? isDeleted,
    Expression<DateTime>? lastUpdated,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (description != null) 'description': description,
      if (totalAmount != null) 'total_amount': totalAmount,
      if (installmentCount != null) 'installment_count': installmentCount,
      if (startDate != null) 'start_date': startDate,
      if (category != null) 'category': category,
      if (accountId != null) 'account_id': accountId,
      if (downPayment != null) 'down_payment': downPayment,
      if (schedule != null) 'schedule': schedule,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (lastUpdated != null) 'last_updated': lastUpdated,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InstallmentsCompanion copyWith({
    Value<String>? id,
    Value<String?>? userId,
    Value<String>? description,
    Value<double>? totalAmount,
    Value<int>? installmentCount,
    Value<DateTime>? startDate,
    Value<String?>? category,
    Value<String?>? accountId,
    Value<double>? downPayment,
    Value<List<Rate>?>? schedule,
    Value<bool>? isDeleted,
    Value<DateTime?>? lastUpdated,
    Value<int>? rowid,
  }) {
    return InstallmentsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      description: description ?? this.description,
      totalAmount: totalAmount ?? this.totalAmount,
      installmentCount: installmentCount ?? this.installmentCount,
      startDate: startDate ?? this.startDate,
      category: category ?? this.category,
      accountId: accountId ?? this.accountId,
      downPayment: downPayment ?? this.downPayment,
      schedule: schedule ?? this.schedule,
      isDeleted: isDeleted ?? this.isDeleted,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (totalAmount.present) {
      map['total_amount'] = Variable<double>(totalAmount.value);
    }
    if (installmentCount.present) {
      map['installment_count'] = Variable<int>(installmentCount.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<DateTime>(startDate.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (downPayment.present) {
      map['down_payment'] = Variable<double>(downPayment.value);
    }
    if (schedule.present) {
      map['schedule'] = Variable<String>(
        $InstallmentsTable.$converterschedulen.toSql(schedule.value),
      );
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (lastUpdated.present) {
      map['last_updated'] = Variable<DateTime>(lastUpdated.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InstallmentsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('description: $description, ')
          ..write('totalAmount: $totalAmount, ')
          ..write('installmentCount: $installmentCount, ')
          ..write('startDate: $startDate, ')
          ..write('category: $category, ')
          ..write('accountId: $accountId, ')
          ..write('downPayment: $downPayment, ')
          ..write('schedule: $schedule, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('lastUpdated: $lastUpdated, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PivaProfilesTable extends PivaProfiles
    with TableInfo<$PivaProfilesTable, PivaProfile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PivaProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _atecoCodeMeta = const VerificationMeta(
    'atecoCode',
  );
  @override
  late final GeneratedColumn<String> atecoCode = GeneratedColumn<String>(
    'ateco_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _coefficientMeta = const VerificationMeta(
    'coefficient',
  );
  @override
  late final GeneratedColumn<double> coefficient = GeneratedColumn<double>(
    'coefficient',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _startYearMeta = const VerificationMeta(
    'startYear',
  );
  @override
  late final GeneratedColumn<int> startYear = GeneratedColumn<int>(
    'start_year',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _startupRateMeta = const VerificationMeta(
    'startupRate',
  );
  @override
  late final GeneratedColumn<bool> startupRate = GeneratedColumn<bool>(
    'startup_rate',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("startup_rate" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _fundTypeMeta = const VerificationMeta(
    'fundType',
  );
  @override
  late final GeneratedColumn<String> fundType = GeneratedColumn<String>(
    'fund_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _fundNameMeta = const VerificationMeta(
    'fundName',
  );
  @override
  late final GeneratedColumn<String> fundName = GeneratedColumn<String>(
    'fund_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _subjectiveRateMeta = const VerificationMeta(
    'subjectiveRate',
  );
  @override
  late final GeneratedColumn<double> subjectiveRate = GeneratedColumn<double>(
    'subjective_rate',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _integrativeRateMeta = const VerificationMeta(
    'integrativeRate',
  );
  @override
  late final GeneratedColumn<double> integrativeRate = GeneratedColumn<double>(
    'integrative_rate',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _minSubjectiveMeta = const VerificationMeta(
    'minSubjective',
  );
  @override
  late final GeneratedColumn<double> minSubjective = GeneratedColumn<double>(
    'min_subjective',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _minIntegrativeMeta = const VerificationMeta(
    'minIntegrative',
  );
  @override
  late final GeneratedColumn<double> minIntegrative = GeneratedColumn<double>(
    'min_integrative',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _inpsReductionMeta = const VerificationMeta(
    'inpsReduction',
  );
  @override
  late final GeneratedColumn<bool> inpsReduction = GeneratedColumn<bool>(
    'inps_reduction',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("inps_reduction" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>?, String>
  incomeCategories =
      GeneratedColumn<String>(
        'income_categories',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<List<String>?>(
        $PivaProfilesTable.$converterincomeCategoriesn,
      );
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, double?>?, String>
  declaredIncome =
      GeneratedColumn<String>(
        'declared_income',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Map<String, double?>?>(
        $PivaProfilesTable.$converterdeclaredIncomen,
      );
  static const VerificationMeta _fundYearMeta = const VerificationMeta(
    'fundYear',
  );
  @override
  late final GeneratedColumn<int> fundYear = GeneratedColumn<int>(
    'fund_year',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _under35Meta = const VerificationMeta(
    'under35',
  );
  @override
  late final GeneratedColumn<bool> under35 = GeneratedColumn<bool>(
    'under35',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("under35" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isDeletedMeta = const VerificationMeta(
    'isDeleted',
  );
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
    'is_deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lastUpdatedMeta = const VerificationMeta(
    'lastUpdated',
  );
  @override
  late final GeneratedColumn<DateTime> lastUpdated = GeneratedColumn<DateTime>(
    'last_updated',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    atecoCode,
    coefficient,
    startYear,
    startupRate,
    fundType,
    fundName,
    subjectiveRate,
    integrativeRate,
    minSubjective,
    minIntegrative,
    inpsReduction,
    incomeCategories,
    declaredIncome,
    fundYear,
    under35,
    isDeleted,
    lastUpdated,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'piva_profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<PivaProfile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    }
    if (data.containsKey('ateco_code')) {
      context.handle(
        _atecoCodeMeta,
        atecoCode.isAcceptableOrUnknown(data['ateco_code']!, _atecoCodeMeta),
      );
    }
    if (data.containsKey('coefficient')) {
      context.handle(
        _coefficientMeta,
        coefficient.isAcceptableOrUnknown(
          data['coefficient']!,
          _coefficientMeta,
        ),
      );
    }
    if (data.containsKey('start_year')) {
      context.handle(
        _startYearMeta,
        startYear.isAcceptableOrUnknown(data['start_year']!, _startYearMeta),
      );
    }
    if (data.containsKey('startup_rate')) {
      context.handle(
        _startupRateMeta,
        startupRate.isAcceptableOrUnknown(
          data['startup_rate']!,
          _startupRateMeta,
        ),
      );
    }
    if (data.containsKey('fund_type')) {
      context.handle(
        _fundTypeMeta,
        fundType.isAcceptableOrUnknown(data['fund_type']!, _fundTypeMeta),
      );
    }
    if (data.containsKey('fund_name')) {
      context.handle(
        _fundNameMeta,
        fundName.isAcceptableOrUnknown(data['fund_name']!, _fundNameMeta),
      );
    }
    if (data.containsKey('subjective_rate')) {
      context.handle(
        _subjectiveRateMeta,
        subjectiveRate.isAcceptableOrUnknown(
          data['subjective_rate']!,
          _subjectiveRateMeta,
        ),
      );
    }
    if (data.containsKey('integrative_rate')) {
      context.handle(
        _integrativeRateMeta,
        integrativeRate.isAcceptableOrUnknown(
          data['integrative_rate']!,
          _integrativeRateMeta,
        ),
      );
    }
    if (data.containsKey('min_subjective')) {
      context.handle(
        _minSubjectiveMeta,
        minSubjective.isAcceptableOrUnknown(
          data['min_subjective']!,
          _minSubjectiveMeta,
        ),
      );
    }
    if (data.containsKey('min_integrative')) {
      context.handle(
        _minIntegrativeMeta,
        minIntegrative.isAcceptableOrUnknown(
          data['min_integrative']!,
          _minIntegrativeMeta,
        ),
      );
    }
    if (data.containsKey('inps_reduction')) {
      context.handle(
        _inpsReductionMeta,
        inpsReduction.isAcceptableOrUnknown(
          data['inps_reduction']!,
          _inpsReductionMeta,
        ),
      );
    }
    if (data.containsKey('fund_year')) {
      context.handle(
        _fundYearMeta,
        fundYear.isAcceptableOrUnknown(data['fund_year']!, _fundYearMeta),
      );
    }
    if (data.containsKey('under35')) {
      context.handle(
        _under35Meta,
        under35.isAcceptableOrUnknown(data['under35']!, _under35Meta),
      );
    }
    if (data.containsKey('is_deleted')) {
      context.handle(
        _isDeletedMeta,
        isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta),
      );
    }
    if (data.containsKey('last_updated')) {
      context.handle(
        _lastUpdatedMeta,
        lastUpdated.isAcceptableOrUnknown(
          data['last_updated']!,
          _lastUpdatedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PivaProfile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PivaProfile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      ),
      atecoCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ateco_code'],
      )!,
      coefficient: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}coefficient'],
      )!,
      startYear: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_year'],
      )!,
      startupRate: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}startup_rate'],
      )!,
      fundType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fund_type'],
      )!,
      fundName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fund_name'],
      )!,
      subjectiveRate: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}subjective_rate'],
      )!,
      integrativeRate: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}integrative_rate'],
      )!,
      minSubjective: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}min_subjective'],
      )!,
      minIntegrative: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}min_integrative'],
      )!,
      inpsReduction: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}inps_reduction'],
      )!,
      incomeCategories: $PivaProfilesTable.$converterincomeCategoriesn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}income_categories'],
        ),
      ),
      declaredIncome: $PivaProfilesTable.$converterdeclaredIncomen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}declared_income'],
        ),
      ),
      fundYear: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fund_year'],
      )!,
      under35: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}under35'],
      )!,
      isDeleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_deleted'],
      )!,
      lastUpdated: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_updated'],
      ),
    );
  }

  @override
  $PivaProfilesTable createAlias(String alias) {
    return $PivaProfilesTable(attachedDatabase, alias);
  }

  static TypeConverter<List<String>, String> $converterincomeCategories =
      const ListStringConverter();
  static TypeConverter<List<String>?, String?> $converterincomeCategoriesn =
      NullAwareTypeConverter.wrap($converterincomeCategories);
  static TypeConverter<Map<String, double?>, String> $converterdeclaredIncome =
      const DeclaredIncomeConverter();
  static TypeConverter<Map<String, double?>?, String?>
  $converterdeclaredIncomen = NullAwareTypeConverter.wrap(
    $converterdeclaredIncome,
  );
}

class PivaProfile extends DataClass implements Insertable<PivaProfile> {
  final String id;
  final String? userId;
  final String atecoCode;
  final double coefficient;
  final int startYear;
  final bool startupRate;
  final String fundType;
  final String fundName;
  final double subjectiveRate;
  final double integrativeRate;
  final double minSubjective;
  final double minIntegrative;
  final bool inpsReduction;
  final List<String>? incomeCategories;

  /// What the owner declared as the compensi of a concluded year:
  /// `{ "<four-digit year>": number >= 0 | null }`. A number is the compensi of
  /// that year (integrativo not included), `null` means
  /// "derive it from the ledger" (asked and answered), an absent key means
  /// "never asked". A NULL column reads as `{}`.
  final Map<String, double?>? declaredIncome;

  /// Year of enrolment in Inarcassa (0 = not said) and whether the under-35
  /// reduction applies; read only when [fundType] is `inarcassa`.
  final int fundYear;
  final bool under35;
  final bool isDeleted;
  final DateTime? lastUpdated;
  const PivaProfile({
    required this.id,
    this.userId,
    required this.atecoCode,
    required this.coefficient,
    required this.startYear,
    required this.startupRate,
    required this.fundType,
    required this.fundName,
    required this.subjectiveRate,
    required this.integrativeRate,
    required this.minSubjective,
    required this.minIntegrative,
    required this.inpsReduction,
    this.incomeCategories,
    this.declaredIncome,
    required this.fundYear,
    required this.under35,
    required this.isDeleted,
    this.lastUpdated,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || userId != null) {
      map['user_id'] = Variable<String>(userId);
    }
    map['ateco_code'] = Variable<String>(atecoCode);
    map['coefficient'] = Variable<double>(coefficient);
    map['start_year'] = Variable<int>(startYear);
    map['startup_rate'] = Variable<bool>(startupRate);
    map['fund_type'] = Variable<String>(fundType);
    map['fund_name'] = Variable<String>(fundName);
    map['subjective_rate'] = Variable<double>(subjectiveRate);
    map['integrative_rate'] = Variable<double>(integrativeRate);
    map['min_subjective'] = Variable<double>(minSubjective);
    map['min_integrative'] = Variable<double>(minIntegrative);
    map['inps_reduction'] = Variable<bool>(inpsReduction);
    if (!nullToAbsent || incomeCategories != null) {
      map['income_categories'] = Variable<String>(
        $PivaProfilesTable.$converterincomeCategoriesn.toSql(incomeCategories),
      );
    }
    if (!nullToAbsent || declaredIncome != null) {
      map['declared_income'] = Variable<String>(
        $PivaProfilesTable.$converterdeclaredIncomen.toSql(declaredIncome),
      );
    }
    map['fund_year'] = Variable<int>(fundYear);
    map['under35'] = Variable<bool>(under35);
    map['is_deleted'] = Variable<bool>(isDeleted);
    if (!nullToAbsent || lastUpdated != null) {
      map['last_updated'] = Variable<DateTime>(lastUpdated);
    }
    return map;
  }

  PivaProfilesCompanion toCompanion(bool nullToAbsent) {
    return PivaProfilesCompanion(
      id: Value(id),
      userId: userId == null && nullToAbsent
          ? const Value.absent()
          : Value(userId),
      atecoCode: Value(atecoCode),
      coefficient: Value(coefficient),
      startYear: Value(startYear),
      startupRate: Value(startupRate),
      fundType: Value(fundType),
      fundName: Value(fundName),
      subjectiveRate: Value(subjectiveRate),
      integrativeRate: Value(integrativeRate),
      minSubjective: Value(minSubjective),
      minIntegrative: Value(minIntegrative),
      inpsReduction: Value(inpsReduction),
      incomeCategories: incomeCategories == null && nullToAbsent
          ? const Value.absent()
          : Value(incomeCategories),
      declaredIncome: declaredIncome == null && nullToAbsent
          ? const Value.absent()
          : Value(declaredIncome),
      fundYear: Value(fundYear),
      under35: Value(under35),
      isDeleted: Value(isDeleted),
      lastUpdated: lastUpdated == null && nullToAbsent
          ? const Value.absent()
          : Value(lastUpdated),
    );
  }

  factory PivaProfile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PivaProfile(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String?>(json['userId']),
      atecoCode: serializer.fromJson<String>(json['atecoCode']),
      coefficient: serializer.fromJson<double>(json['coefficient']),
      startYear: serializer.fromJson<int>(json['startYear']),
      startupRate: serializer.fromJson<bool>(json['startupRate']),
      fundType: serializer.fromJson<String>(json['fundType']),
      fundName: serializer.fromJson<String>(json['fundName']),
      subjectiveRate: serializer.fromJson<double>(json['subjectiveRate']),
      integrativeRate: serializer.fromJson<double>(json['integrativeRate']),
      minSubjective: serializer.fromJson<double>(json['minSubjective']),
      minIntegrative: serializer.fromJson<double>(json['minIntegrative']),
      inpsReduction: serializer.fromJson<bool>(json['inpsReduction']),
      incomeCategories: serializer.fromJson<List<String>?>(
        json['incomeCategories'],
      ),
      declaredIncome: serializer.fromJson<Map<String, double?>?>(
        json['declaredIncome'],
      ),
      fundYear: serializer.fromJson<int>(json['fundYear']),
      under35: serializer.fromJson<bool>(json['under35']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      lastUpdated: serializer.fromJson<DateTime?>(json['lastUpdated']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String?>(userId),
      'atecoCode': serializer.toJson<String>(atecoCode),
      'coefficient': serializer.toJson<double>(coefficient),
      'startYear': serializer.toJson<int>(startYear),
      'startupRate': serializer.toJson<bool>(startupRate),
      'fundType': serializer.toJson<String>(fundType),
      'fundName': serializer.toJson<String>(fundName),
      'subjectiveRate': serializer.toJson<double>(subjectiveRate),
      'integrativeRate': serializer.toJson<double>(integrativeRate),
      'minSubjective': serializer.toJson<double>(minSubjective),
      'minIntegrative': serializer.toJson<double>(minIntegrative),
      'inpsReduction': serializer.toJson<bool>(inpsReduction),
      'incomeCategories': serializer.toJson<List<String>?>(incomeCategories),
      'declaredIncome': serializer.toJson<Map<String, double?>?>(
        declaredIncome,
      ),
      'fundYear': serializer.toJson<int>(fundYear),
      'under35': serializer.toJson<bool>(under35),
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'lastUpdated': serializer.toJson<DateTime?>(lastUpdated),
    };
  }

  PivaProfile copyWith({
    String? id,
    Value<String?> userId = const Value.absent(),
    String? atecoCode,
    double? coefficient,
    int? startYear,
    bool? startupRate,
    String? fundType,
    String? fundName,
    double? subjectiveRate,
    double? integrativeRate,
    double? minSubjective,
    double? minIntegrative,
    bool? inpsReduction,
    Value<List<String>?> incomeCategories = const Value.absent(),
    Value<Map<String, double?>?> declaredIncome = const Value.absent(),
    int? fundYear,
    bool? under35,
    bool? isDeleted,
    Value<DateTime?> lastUpdated = const Value.absent(),
  }) => PivaProfile(
    id: id ?? this.id,
    userId: userId.present ? userId.value : this.userId,
    atecoCode: atecoCode ?? this.atecoCode,
    coefficient: coefficient ?? this.coefficient,
    startYear: startYear ?? this.startYear,
    startupRate: startupRate ?? this.startupRate,
    fundType: fundType ?? this.fundType,
    fundName: fundName ?? this.fundName,
    subjectiveRate: subjectiveRate ?? this.subjectiveRate,
    integrativeRate: integrativeRate ?? this.integrativeRate,
    minSubjective: minSubjective ?? this.minSubjective,
    minIntegrative: minIntegrative ?? this.minIntegrative,
    inpsReduction: inpsReduction ?? this.inpsReduction,
    incomeCategories: incomeCategories.present
        ? incomeCategories.value
        : this.incomeCategories,
    declaredIncome: declaredIncome.present
        ? declaredIncome.value
        : this.declaredIncome,
    fundYear: fundYear ?? this.fundYear,
    under35: under35 ?? this.under35,
    isDeleted: isDeleted ?? this.isDeleted,
    lastUpdated: lastUpdated.present ? lastUpdated.value : this.lastUpdated,
  );
  PivaProfile copyWithCompanion(PivaProfilesCompanion data) {
    return PivaProfile(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      atecoCode: data.atecoCode.present ? data.atecoCode.value : this.atecoCode,
      coefficient: data.coefficient.present
          ? data.coefficient.value
          : this.coefficient,
      startYear: data.startYear.present ? data.startYear.value : this.startYear,
      startupRate: data.startupRate.present
          ? data.startupRate.value
          : this.startupRate,
      fundType: data.fundType.present ? data.fundType.value : this.fundType,
      fundName: data.fundName.present ? data.fundName.value : this.fundName,
      subjectiveRate: data.subjectiveRate.present
          ? data.subjectiveRate.value
          : this.subjectiveRate,
      integrativeRate: data.integrativeRate.present
          ? data.integrativeRate.value
          : this.integrativeRate,
      minSubjective: data.minSubjective.present
          ? data.minSubjective.value
          : this.minSubjective,
      minIntegrative: data.minIntegrative.present
          ? data.minIntegrative.value
          : this.minIntegrative,
      inpsReduction: data.inpsReduction.present
          ? data.inpsReduction.value
          : this.inpsReduction,
      incomeCategories: data.incomeCategories.present
          ? data.incomeCategories.value
          : this.incomeCategories,
      declaredIncome: data.declaredIncome.present
          ? data.declaredIncome.value
          : this.declaredIncome,
      fundYear: data.fundYear.present ? data.fundYear.value : this.fundYear,
      under35: data.under35.present ? data.under35.value : this.under35,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      lastUpdated: data.lastUpdated.present
          ? data.lastUpdated.value
          : this.lastUpdated,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PivaProfile(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('atecoCode: $atecoCode, ')
          ..write('coefficient: $coefficient, ')
          ..write('startYear: $startYear, ')
          ..write('startupRate: $startupRate, ')
          ..write('fundType: $fundType, ')
          ..write('fundName: $fundName, ')
          ..write('subjectiveRate: $subjectiveRate, ')
          ..write('integrativeRate: $integrativeRate, ')
          ..write('minSubjective: $minSubjective, ')
          ..write('minIntegrative: $minIntegrative, ')
          ..write('inpsReduction: $inpsReduction, ')
          ..write('incomeCategories: $incomeCategories, ')
          ..write('declaredIncome: $declaredIncome, ')
          ..write('fundYear: $fundYear, ')
          ..write('under35: $under35, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('lastUpdated: $lastUpdated')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    atecoCode,
    coefficient,
    startYear,
    startupRate,
    fundType,
    fundName,
    subjectiveRate,
    integrativeRate,
    minSubjective,
    minIntegrative,
    inpsReduction,
    incomeCategories,
    declaredIncome,
    fundYear,
    under35,
    isDeleted,
    lastUpdated,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PivaProfile &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.atecoCode == this.atecoCode &&
          other.coefficient == this.coefficient &&
          other.startYear == this.startYear &&
          other.startupRate == this.startupRate &&
          other.fundType == this.fundType &&
          other.fundName == this.fundName &&
          other.subjectiveRate == this.subjectiveRate &&
          other.integrativeRate == this.integrativeRate &&
          other.minSubjective == this.minSubjective &&
          other.minIntegrative == this.minIntegrative &&
          other.inpsReduction == this.inpsReduction &&
          other.incomeCategories == this.incomeCategories &&
          other.declaredIncome == this.declaredIncome &&
          other.fundYear == this.fundYear &&
          other.under35 == this.under35 &&
          other.isDeleted == this.isDeleted &&
          other.lastUpdated == this.lastUpdated);
}

class PivaProfilesCompanion extends UpdateCompanion<PivaProfile> {
  final Value<String> id;
  final Value<String?> userId;
  final Value<String> atecoCode;
  final Value<double> coefficient;
  final Value<int> startYear;
  final Value<bool> startupRate;
  final Value<String> fundType;
  final Value<String> fundName;
  final Value<double> subjectiveRate;
  final Value<double> integrativeRate;
  final Value<double> minSubjective;
  final Value<double> minIntegrative;
  final Value<bool> inpsReduction;
  final Value<List<String>?> incomeCategories;
  final Value<Map<String, double?>?> declaredIncome;
  final Value<int> fundYear;
  final Value<bool> under35;
  final Value<bool> isDeleted;
  final Value<DateTime?> lastUpdated;
  final Value<int> rowid;
  const PivaProfilesCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.atecoCode = const Value.absent(),
    this.coefficient = const Value.absent(),
    this.startYear = const Value.absent(),
    this.startupRate = const Value.absent(),
    this.fundType = const Value.absent(),
    this.fundName = const Value.absent(),
    this.subjectiveRate = const Value.absent(),
    this.integrativeRate = const Value.absent(),
    this.minSubjective = const Value.absent(),
    this.minIntegrative = const Value.absent(),
    this.inpsReduction = const Value.absent(),
    this.incomeCategories = const Value.absent(),
    this.declaredIncome = const Value.absent(),
    this.fundYear = const Value.absent(),
    this.under35 = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.lastUpdated = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PivaProfilesCompanion.insert({
    required String id,
    this.userId = const Value.absent(),
    this.atecoCode = const Value.absent(),
    this.coefficient = const Value.absent(),
    this.startYear = const Value.absent(),
    this.startupRate = const Value.absent(),
    this.fundType = const Value.absent(),
    this.fundName = const Value.absent(),
    this.subjectiveRate = const Value.absent(),
    this.integrativeRate = const Value.absent(),
    this.minSubjective = const Value.absent(),
    this.minIntegrative = const Value.absent(),
    this.inpsReduction = const Value.absent(),
    this.incomeCategories = const Value.absent(),
    this.declaredIncome = const Value.absent(),
    this.fundYear = const Value.absent(),
    this.under35 = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.lastUpdated = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<PivaProfile> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? atecoCode,
    Expression<double>? coefficient,
    Expression<int>? startYear,
    Expression<bool>? startupRate,
    Expression<String>? fundType,
    Expression<String>? fundName,
    Expression<double>? subjectiveRate,
    Expression<double>? integrativeRate,
    Expression<double>? minSubjective,
    Expression<double>? minIntegrative,
    Expression<bool>? inpsReduction,
    Expression<String>? incomeCategories,
    Expression<String>? declaredIncome,
    Expression<int>? fundYear,
    Expression<bool>? under35,
    Expression<bool>? isDeleted,
    Expression<DateTime>? lastUpdated,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (atecoCode != null) 'ateco_code': atecoCode,
      if (coefficient != null) 'coefficient': coefficient,
      if (startYear != null) 'start_year': startYear,
      if (startupRate != null) 'startup_rate': startupRate,
      if (fundType != null) 'fund_type': fundType,
      if (fundName != null) 'fund_name': fundName,
      if (subjectiveRate != null) 'subjective_rate': subjectiveRate,
      if (integrativeRate != null) 'integrative_rate': integrativeRate,
      if (minSubjective != null) 'min_subjective': minSubjective,
      if (minIntegrative != null) 'min_integrative': minIntegrative,
      if (inpsReduction != null) 'inps_reduction': inpsReduction,
      if (incomeCategories != null) 'income_categories': incomeCategories,
      if (declaredIncome != null) 'declared_income': declaredIncome,
      if (fundYear != null) 'fund_year': fundYear,
      if (under35 != null) 'under35': under35,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (lastUpdated != null) 'last_updated': lastUpdated,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PivaProfilesCompanion copyWith({
    Value<String>? id,
    Value<String?>? userId,
    Value<String>? atecoCode,
    Value<double>? coefficient,
    Value<int>? startYear,
    Value<bool>? startupRate,
    Value<String>? fundType,
    Value<String>? fundName,
    Value<double>? subjectiveRate,
    Value<double>? integrativeRate,
    Value<double>? minSubjective,
    Value<double>? minIntegrative,
    Value<bool>? inpsReduction,
    Value<List<String>?>? incomeCategories,
    Value<Map<String, double?>?>? declaredIncome,
    Value<int>? fundYear,
    Value<bool>? under35,
    Value<bool>? isDeleted,
    Value<DateTime?>? lastUpdated,
    Value<int>? rowid,
  }) {
    return PivaProfilesCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      atecoCode: atecoCode ?? this.atecoCode,
      coefficient: coefficient ?? this.coefficient,
      startYear: startYear ?? this.startYear,
      startupRate: startupRate ?? this.startupRate,
      fundType: fundType ?? this.fundType,
      fundName: fundName ?? this.fundName,
      subjectiveRate: subjectiveRate ?? this.subjectiveRate,
      integrativeRate: integrativeRate ?? this.integrativeRate,
      minSubjective: minSubjective ?? this.minSubjective,
      minIntegrative: minIntegrative ?? this.minIntegrative,
      inpsReduction: inpsReduction ?? this.inpsReduction,
      incomeCategories: incomeCategories ?? this.incomeCategories,
      declaredIncome: declaredIncome ?? this.declaredIncome,
      fundYear: fundYear ?? this.fundYear,
      under35: under35 ?? this.under35,
      isDeleted: isDeleted ?? this.isDeleted,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (atecoCode.present) {
      map['ateco_code'] = Variable<String>(atecoCode.value);
    }
    if (coefficient.present) {
      map['coefficient'] = Variable<double>(coefficient.value);
    }
    if (startYear.present) {
      map['start_year'] = Variable<int>(startYear.value);
    }
    if (startupRate.present) {
      map['startup_rate'] = Variable<bool>(startupRate.value);
    }
    if (fundType.present) {
      map['fund_type'] = Variable<String>(fundType.value);
    }
    if (fundName.present) {
      map['fund_name'] = Variable<String>(fundName.value);
    }
    if (subjectiveRate.present) {
      map['subjective_rate'] = Variable<double>(subjectiveRate.value);
    }
    if (integrativeRate.present) {
      map['integrative_rate'] = Variable<double>(integrativeRate.value);
    }
    if (minSubjective.present) {
      map['min_subjective'] = Variable<double>(minSubjective.value);
    }
    if (minIntegrative.present) {
      map['min_integrative'] = Variable<double>(minIntegrative.value);
    }
    if (inpsReduction.present) {
      map['inps_reduction'] = Variable<bool>(inpsReduction.value);
    }
    if (incomeCategories.present) {
      map['income_categories'] = Variable<String>(
        $PivaProfilesTable.$converterincomeCategoriesn.toSql(
          incomeCategories.value,
        ),
      );
    }
    if (declaredIncome.present) {
      map['declared_income'] = Variable<String>(
        $PivaProfilesTable.$converterdeclaredIncomen.toSql(
          declaredIncome.value,
        ),
      );
    }
    if (fundYear.present) {
      map['fund_year'] = Variable<int>(fundYear.value);
    }
    if (under35.present) {
      map['under35'] = Variable<bool>(under35.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (lastUpdated.present) {
      map['last_updated'] = Variable<DateTime>(lastUpdated.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PivaProfilesCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('atecoCode: $atecoCode, ')
          ..write('coefficient: $coefficient, ')
          ..write('startYear: $startYear, ')
          ..write('startupRate: $startupRate, ')
          ..write('fundType: $fundType, ')
          ..write('fundName: $fundName, ')
          ..write('subjectiveRate: $subjectiveRate, ')
          ..write('integrativeRate: $integrativeRate, ')
          ..write('minSubjective: $minSubjective, ')
          ..write('minIntegrative: $minIntegrative, ')
          ..write('inpsReduction: $inpsReduction, ')
          ..write('incomeCategories: $incomeCategories, ')
          ..write('declaredIncome: $declaredIncome, ')
          ..write('fundYear: $fundYear, ')
          ..write('under35: $under35, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('lastUpdated: $lastUpdated, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PivaPaymentsTable extends PivaPayments
    with TableInfo<$PivaPaymentsTable, PivaPayment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PivaPaymentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _dueDateMeta = const VerificationMeta(
    'dueDate',
  );
  @override
  late final GeneratedColumn<DateTime> dueDate = GeneratedColumn<DateTime>(
    'due_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _paidDateMeta = const VerificationMeta(
    'paidDate',
  );
  @override
  late final GeneratedColumn<DateTime> paidDate = GeneratedColumn<DateTime>(
    'paid_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _isDeletedMeta = const VerificationMeta(
    'isDeleted',
  );
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
    'is_deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lastUpdatedMeta = const VerificationMeta(
    'lastUpdated',
  );
  @override
  late final GeneratedColumn<DateTime> lastUpdated = GeneratedColumn<DateTime>(
    'last_updated',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    key,
    kind,
    label,
    dueDate,
    amount,
    paidDate,
    note,
    isDeleted,
    lastUpdated,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'piva_payments';
  @override
  VerificationContext validateIntegrity(
    Insertable<PivaPayment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    }
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    }
    if (data.containsKey('due_date')) {
      context.handle(
        _dueDateMeta,
        dueDate.isAcceptableOrUnknown(data['due_date']!, _dueDateMeta),
      );
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    }
    if (data.containsKey('paid_date')) {
      context.handle(
        _paidDateMeta,
        paidDate.isAcceptableOrUnknown(data['paid_date']!, _paidDateMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('is_deleted')) {
      context.handle(
        _isDeletedMeta,
        isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta),
      );
    }
    if (data.containsKey('last_updated')) {
      context.handle(
        _lastUpdatedMeta,
        lastUpdated.isAcceptableOrUnknown(
          data['last_updated']!,
          _lastUpdatedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PivaPayment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PivaPayment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      ),
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      dueDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}due_date'],
      ),
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      )!,
      paidDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}paid_date'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      isDeleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_deleted'],
      )!,
      lastUpdated: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_updated'],
      ),
    );
  }

  @override
  $PivaPaymentsTable createAlias(String alias) {
    return $PivaPaymentsTable(attachedDatabase, alias);
  }
}

class PivaPayment extends DataClass implements Insertable<PivaPayment> {
  final String id;
  final String? userId;
  final String key;
  final String kind;
  final String label;
  final DateTime? dueDate;
  final double amount;
  final DateTime? paidDate;
  final String note;
  final bool isDeleted;
  final DateTime? lastUpdated;
  const PivaPayment({
    required this.id,
    this.userId,
    required this.key,
    required this.kind,
    required this.label,
    this.dueDate,
    required this.amount,
    this.paidDate,
    required this.note,
    required this.isDeleted,
    this.lastUpdated,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || userId != null) {
      map['user_id'] = Variable<String>(userId);
    }
    map['key'] = Variable<String>(key);
    map['kind'] = Variable<String>(kind);
    map['label'] = Variable<String>(label);
    if (!nullToAbsent || dueDate != null) {
      map['due_date'] = Variable<DateTime>(dueDate);
    }
    map['amount'] = Variable<double>(amount);
    if (!nullToAbsent || paidDate != null) {
      map['paid_date'] = Variable<DateTime>(paidDate);
    }
    map['note'] = Variable<String>(note);
    map['is_deleted'] = Variable<bool>(isDeleted);
    if (!nullToAbsent || lastUpdated != null) {
      map['last_updated'] = Variable<DateTime>(lastUpdated);
    }
    return map;
  }

  PivaPaymentsCompanion toCompanion(bool nullToAbsent) {
    return PivaPaymentsCompanion(
      id: Value(id),
      userId: userId == null && nullToAbsent
          ? const Value.absent()
          : Value(userId),
      key: Value(key),
      kind: Value(kind),
      label: Value(label),
      dueDate: dueDate == null && nullToAbsent
          ? const Value.absent()
          : Value(dueDate),
      amount: Value(amount),
      paidDate: paidDate == null && nullToAbsent
          ? const Value.absent()
          : Value(paidDate),
      note: Value(note),
      isDeleted: Value(isDeleted),
      lastUpdated: lastUpdated == null && nullToAbsent
          ? const Value.absent()
          : Value(lastUpdated),
    );
  }

  factory PivaPayment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PivaPayment(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String?>(json['userId']),
      key: serializer.fromJson<String>(json['key']),
      kind: serializer.fromJson<String>(json['kind']),
      label: serializer.fromJson<String>(json['label']),
      dueDate: serializer.fromJson<DateTime?>(json['dueDate']),
      amount: serializer.fromJson<double>(json['amount']),
      paidDate: serializer.fromJson<DateTime?>(json['paidDate']),
      note: serializer.fromJson<String>(json['note']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      lastUpdated: serializer.fromJson<DateTime?>(json['lastUpdated']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String?>(userId),
      'key': serializer.toJson<String>(key),
      'kind': serializer.toJson<String>(kind),
      'label': serializer.toJson<String>(label),
      'dueDate': serializer.toJson<DateTime?>(dueDate),
      'amount': serializer.toJson<double>(amount),
      'paidDate': serializer.toJson<DateTime?>(paidDate),
      'note': serializer.toJson<String>(note),
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'lastUpdated': serializer.toJson<DateTime?>(lastUpdated),
    };
  }

  PivaPayment copyWith({
    String? id,
    Value<String?> userId = const Value.absent(),
    String? key,
    String? kind,
    String? label,
    Value<DateTime?> dueDate = const Value.absent(),
    double? amount,
    Value<DateTime?> paidDate = const Value.absent(),
    String? note,
    bool? isDeleted,
    Value<DateTime?> lastUpdated = const Value.absent(),
  }) => PivaPayment(
    id: id ?? this.id,
    userId: userId.present ? userId.value : this.userId,
    key: key ?? this.key,
    kind: kind ?? this.kind,
    label: label ?? this.label,
    dueDate: dueDate.present ? dueDate.value : this.dueDate,
    amount: amount ?? this.amount,
    paidDate: paidDate.present ? paidDate.value : this.paidDate,
    note: note ?? this.note,
    isDeleted: isDeleted ?? this.isDeleted,
    lastUpdated: lastUpdated.present ? lastUpdated.value : this.lastUpdated,
  );
  PivaPayment copyWithCompanion(PivaPaymentsCompanion data) {
    return PivaPayment(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      key: data.key.present ? data.key.value : this.key,
      kind: data.kind.present ? data.kind.value : this.kind,
      label: data.label.present ? data.label.value : this.label,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
      amount: data.amount.present ? data.amount.value : this.amount,
      paidDate: data.paidDate.present ? data.paidDate.value : this.paidDate,
      note: data.note.present ? data.note.value : this.note,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      lastUpdated: data.lastUpdated.present
          ? data.lastUpdated.value
          : this.lastUpdated,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PivaPayment(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('key: $key, ')
          ..write('kind: $kind, ')
          ..write('label: $label, ')
          ..write('dueDate: $dueDate, ')
          ..write('amount: $amount, ')
          ..write('paidDate: $paidDate, ')
          ..write('note: $note, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('lastUpdated: $lastUpdated')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    key,
    kind,
    label,
    dueDate,
    amount,
    paidDate,
    note,
    isDeleted,
    lastUpdated,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PivaPayment &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.key == this.key &&
          other.kind == this.kind &&
          other.label == this.label &&
          other.dueDate == this.dueDate &&
          other.amount == this.amount &&
          other.paidDate == this.paidDate &&
          other.note == this.note &&
          other.isDeleted == this.isDeleted &&
          other.lastUpdated == this.lastUpdated);
}

class PivaPaymentsCompanion extends UpdateCompanion<PivaPayment> {
  final Value<String> id;
  final Value<String?> userId;
  final Value<String> key;
  final Value<String> kind;
  final Value<String> label;
  final Value<DateTime?> dueDate;
  final Value<double> amount;
  final Value<DateTime?> paidDate;
  final Value<String> note;
  final Value<bool> isDeleted;
  final Value<DateTime?> lastUpdated;
  final Value<int> rowid;
  const PivaPaymentsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.key = const Value.absent(),
    this.kind = const Value.absent(),
    this.label = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.amount = const Value.absent(),
    this.paidDate = const Value.absent(),
    this.note = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.lastUpdated = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PivaPaymentsCompanion.insert({
    required String id,
    this.userId = const Value.absent(),
    this.key = const Value.absent(),
    this.kind = const Value.absent(),
    this.label = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.amount = const Value.absent(),
    this.paidDate = const Value.absent(),
    this.note = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.lastUpdated = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<PivaPayment> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? key,
    Expression<String>? kind,
    Expression<String>? label,
    Expression<DateTime>? dueDate,
    Expression<double>? amount,
    Expression<DateTime>? paidDate,
    Expression<String>? note,
    Expression<bool>? isDeleted,
    Expression<DateTime>? lastUpdated,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (key != null) 'key': key,
      if (kind != null) 'kind': kind,
      if (label != null) 'label': label,
      if (dueDate != null) 'due_date': dueDate,
      if (amount != null) 'amount': amount,
      if (paidDate != null) 'paid_date': paidDate,
      if (note != null) 'note': note,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (lastUpdated != null) 'last_updated': lastUpdated,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PivaPaymentsCompanion copyWith({
    Value<String>? id,
    Value<String?>? userId,
    Value<String>? key,
    Value<String>? kind,
    Value<String>? label,
    Value<DateTime?>? dueDate,
    Value<double>? amount,
    Value<DateTime?>? paidDate,
    Value<String>? note,
    Value<bool>? isDeleted,
    Value<DateTime?>? lastUpdated,
    Value<int>? rowid,
  }) {
    return PivaPaymentsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      key: key ?? this.key,
      kind: kind ?? this.kind,
      label: label ?? this.label,
      dueDate: dueDate ?? this.dueDate,
      amount: amount ?? this.amount,
      paidDate: paidDate ?? this.paidDate,
      note: note ?? this.note,
      isDeleted: isDeleted ?? this.isDeleted,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (dueDate.present) {
      map['due_date'] = Variable<DateTime>(dueDate.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (paidDate.present) {
      map['paid_date'] = Variable<DateTime>(paidDate.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (lastUpdated.present) {
      map['last_updated'] = Variable<DateTime>(lastUpdated.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PivaPaymentsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('key: $key, ')
          ..write('kind: $kind, ')
          ..write('label: $label, ')
          ..write('dueDate: $dueDate, ')
          ..write('amount: $amount, ')
          ..write('paidDate: $paidDate, ')
          ..write('note: $note, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('lastUpdated: $lastUpdated, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PendingTransactionsTable extends PendingTransactions
    with TableInfo<$PendingTransactionsTable, PendingTransaction> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PendingTransactionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gmailMessageIdMeta = const VerificationMeta(
    'gmailMessageId',
  );
  @override
  late final GeneratedColumn<String> gmailMessageId = GeneratedColumn<String>(
    'gmail_message_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('widiba'),
  );
  static const VerificationMeta _emailSubjectMeta = const VerificationMeta(
    'emailSubject',
  );
  @override
  late final GeneratedColumn<String> emailSubject = GeneratedColumn<String>(
    'email_subject',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _emailReceivedAtMeta = const VerificationMeta(
    'emailReceivedAt',
  );
  @override
  late final GeneratedColumn<DateTime> emailReceivedAt =
      GeneratedColumn<DateTime>(
        'email_received_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _parsedAmountMeta = const VerificationMeta(
    'parsedAmount',
  );
  @override
  late final GeneratedColumn<double> parsedAmount = GeneratedColumn<double>(
    'parsed_amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _parsedDescriptionMeta = const VerificationMeta(
    'parsedDescription',
  );
  @override
  late final GeneratedColumn<String> parsedDescription =
      GeneratedColumn<String>(
        'parsed_description',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _parsedDateMeta = const VerificationMeta(
    'parsedDate',
  );
  @override
  late final GeneratedColumn<DateTime> parsedDate = GeneratedColumn<DateTime>(
    'parsed_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _suggestedTypeMeta = const VerificationMeta(
    'suggestedType',
  );
  @override
  late final GeneratedColumn<String> suggestedType = GeneratedColumn<String>(
    'suggested_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('expense'),
  );
  static const VerificationMeta _suggestedCategoryMeta = const VerificationMeta(
    'suggestedCategory',
  );
  @override
  late final GeneratedColumn<String> suggestedCategory =
      GeneratedColumn<String>(
        'suggested_category',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _counterpartyMeta = const VerificationMeta(
    'counterparty',
  );
  @override
  late final GeneratedColumn<String> counterparty = GeneratedColumn<String>(
    'counterparty',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rawSnippetMeta = const VerificationMeta(
    'rawSnippet',
  );
  @override
  late final GeneratedColumn<String> rawSnippet = GeneratedColumn<String>(
    'raw_snippet',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _duplicateOfIdMeta = const VerificationMeta(
    'duplicateOfId',
  );
  @override
  late final GeneratedColumn<String> duplicateOfId = GeneratedColumn<String>(
    'duplicate_of_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _duplicateScoreMeta = const VerificationMeta(
    'duplicateScore',
  );
  @override
  late final GeneratedColumn<double> duplicateScore = GeneratedColumn<double>(
    'duplicate_score',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _duplicateDismissedMeta =
      const VerificationMeta('duplicateDismissed');
  @override
  late final GeneratedColumn<bool> duplicateDismissed = GeneratedColumn<bool>(
    'duplicate_dismissed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("duplicate_dismissed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    gmailMessageId,
    source,
    emailSubject,
    emailReceivedAt,
    parsedAmount,
    parsedDescription,
    parsedDate,
    suggestedType,
    suggestedCategory,
    counterparty,
    rawSnippet,
    status,
    createdAt,
    duplicateOfId,
    duplicateScore,
    duplicateDismissed,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pending_transactions';
  @override
  VerificationContext validateIntegrity(
    Insertable<PendingTransaction> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    }
    if (data.containsKey('gmail_message_id')) {
      context.handle(
        _gmailMessageIdMeta,
        gmailMessageId.isAcceptableOrUnknown(
          data['gmail_message_id']!,
          _gmailMessageIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_gmailMessageIdMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('email_subject')) {
      context.handle(
        _emailSubjectMeta,
        emailSubject.isAcceptableOrUnknown(
          data['email_subject']!,
          _emailSubjectMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_emailSubjectMeta);
    }
    if (data.containsKey('email_received_at')) {
      context.handle(
        _emailReceivedAtMeta,
        emailReceivedAt.isAcceptableOrUnknown(
          data['email_received_at']!,
          _emailReceivedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_emailReceivedAtMeta);
    }
    if (data.containsKey('parsed_amount')) {
      context.handle(
        _parsedAmountMeta,
        parsedAmount.isAcceptableOrUnknown(
          data['parsed_amount']!,
          _parsedAmountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_parsedAmountMeta);
    }
    if (data.containsKey('parsed_description')) {
      context.handle(
        _parsedDescriptionMeta,
        parsedDescription.isAcceptableOrUnknown(
          data['parsed_description']!,
          _parsedDescriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_parsedDescriptionMeta);
    }
    if (data.containsKey('parsed_date')) {
      context.handle(
        _parsedDateMeta,
        parsedDate.isAcceptableOrUnknown(data['parsed_date']!, _parsedDateMeta),
      );
    } else if (isInserting) {
      context.missing(_parsedDateMeta);
    }
    if (data.containsKey('suggested_type')) {
      context.handle(
        _suggestedTypeMeta,
        suggestedType.isAcceptableOrUnknown(
          data['suggested_type']!,
          _suggestedTypeMeta,
        ),
      );
    }
    if (data.containsKey('suggested_category')) {
      context.handle(
        _suggestedCategoryMeta,
        suggestedCategory.isAcceptableOrUnknown(
          data['suggested_category']!,
          _suggestedCategoryMeta,
        ),
      );
    }
    if (data.containsKey('counterparty')) {
      context.handle(
        _counterpartyMeta,
        counterparty.isAcceptableOrUnknown(
          data['counterparty']!,
          _counterpartyMeta,
        ),
      );
    }
    if (data.containsKey('raw_snippet')) {
      context.handle(
        _rawSnippetMeta,
        rawSnippet.isAcceptableOrUnknown(data['raw_snippet']!, _rawSnippetMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('duplicate_of_id')) {
      context.handle(
        _duplicateOfIdMeta,
        duplicateOfId.isAcceptableOrUnknown(
          data['duplicate_of_id']!,
          _duplicateOfIdMeta,
        ),
      );
    }
    if (data.containsKey('duplicate_score')) {
      context.handle(
        _duplicateScoreMeta,
        duplicateScore.isAcceptableOrUnknown(
          data['duplicate_score']!,
          _duplicateScoreMeta,
        ),
      );
    }
    if (data.containsKey('duplicate_dismissed')) {
      context.handle(
        _duplicateDismissedMeta,
        duplicateDismissed.isAcceptableOrUnknown(
          data['duplicate_dismissed']!,
          _duplicateDismissedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PendingTransaction map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PendingTransaction(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      ),
      gmailMessageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gmail_message_id'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      emailSubject: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email_subject'],
      )!,
      emailReceivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}email_received_at'],
      )!,
      parsedAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}parsed_amount'],
      )!,
      parsedDescription: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parsed_description'],
      )!,
      parsedDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}parsed_date'],
      )!,
      suggestedType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}suggested_type'],
      )!,
      suggestedCategory: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}suggested_category'],
      ),
      counterparty: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}counterparty'],
      ),
      rawSnippet: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raw_snippet'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      duplicateOfId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}duplicate_of_id'],
      ),
      duplicateScore: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}duplicate_score'],
      ),
      duplicateDismissed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}duplicate_dismissed'],
      )!,
    );
  }

  @override
  $PendingTransactionsTable createAlias(String alias) {
    return $PendingTransactionsTable(attachedDatabase, alias);
  }
}

class PendingTransaction extends DataClass
    implements Insertable<PendingTransaction> {
  final String id;
  final String? userId;
  final String gmailMessageId;
  final String source;
  final String emailSubject;
  final DateTime emailReceivedAt;
  final double parsedAmount;
  final String parsedDescription;
  final DateTime parsedDate;
  final String suggestedType;
  final String? suggestedCategory;
  final String? counterparty;
  final String rawSnippet;
  final String status;
  final DateTime createdAt;
  final String? duplicateOfId;
  final double? duplicateScore;
  final bool duplicateDismissed;
  const PendingTransaction({
    required this.id,
    this.userId,
    required this.gmailMessageId,
    required this.source,
    required this.emailSubject,
    required this.emailReceivedAt,
    required this.parsedAmount,
    required this.parsedDescription,
    required this.parsedDate,
    required this.suggestedType,
    this.suggestedCategory,
    this.counterparty,
    required this.rawSnippet,
    required this.status,
    required this.createdAt,
    this.duplicateOfId,
    this.duplicateScore,
    required this.duplicateDismissed,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || userId != null) {
      map['user_id'] = Variable<String>(userId);
    }
    map['gmail_message_id'] = Variable<String>(gmailMessageId);
    map['source'] = Variable<String>(source);
    map['email_subject'] = Variable<String>(emailSubject);
    map['email_received_at'] = Variable<DateTime>(emailReceivedAt);
    map['parsed_amount'] = Variable<double>(parsedAmount);
    map['parsed_description'] = Variable<String>(parsedDescription);
    map['parsed_date'] = Variable<DateTime>(parsedDate);
    map['suggested_type'] = Variable<String>(suggestedType);
    if (!nullToAbsent || suggestedCategory != null) {
      map['suggested_category'] = Variable<String>(suggestedCategory);
    }
    if (!nullToAbsent || counterparty != null) {
      map['counterparty'] = Variable<String>(counterparty);
    }
    map['raw_snippet'] = Variable<String>(rawSnippet);
    map['status'] = Variable<String>(status);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || duplicateOfId != null) {
      map['duplicate_of_id'] = Variable<String>(duplicateOfId);
    }
    if (!nullToAbsent || duplicateScore != null) {
      map['duplicate_score'] = Variable<double>(duplicateScore);
    }
    map['duplicate_dismissed'] = Variable<bool>(duplicateDismissed);
    return map;
  }

  PendingTransactionsCompanion toCompanion(bool nullToAbsent) {
    return PendingTransactionsCompanion(
      id: Value(id),
      userId: userId == null && nullToAbsent
          ? const Value.absent()
          : Value(userId),
      gmailMessageId: Value(gmailMessageId),
      source: Value(source),
      emailSubject: Value(emailSubject),
      emailReceivedAt: Value(emailReceivedAt),
      parsedAmount: Value(parsedAmount),
      parsedDescription: Value(parsedDescription),
      parsedDate: Value(parsedDate),
      suggestedType: Value(suggestedType),
      suggestedCategory: suggestedCategory == null && nullToAbsent
          ? const Value.absent()
          : Value(suggestedCategory),
      counterparty: counterparty == null && nullToAbsent
          ? const Value.absent()
          : Value(counterparty),
      rawSnippet: Value(rawSnippet),
      status: Value(status),
      createdAt: Value(createdAt),
      duplicateOfId: duplicateOfId == null && nullToAbsent
          ? const Value.absent()
          : Value(duplicateOfId),
      duplicateScore: duplicateScore == null && nullToAbsent
          ? const Value.absent()
          : Value(duplicateScore),
      duplicateDismissed: Value(duplicateDismissed),
    );
  }

  factory PendingTransaction.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PendingTransaction(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String?>(json['userId']),
      gmailMessageId: serializer.fromJson<String>(json['gmailMessageId']),
      source: serializer.fromJson<String>(json['source']),
      emailSubject: serializer.fromJson<String>(json['emailSubject']),
      emailReceivedAt: serializer.fromJson<DateTime>(json['emailReceivedAt']),
      parsedAmount: serializer.fromJson<double>(json['parsedAmount']),
      parsedDescription: serializer.fromJson<String>(json['parsedDescription']),
      parsedDate: serializer.fromJson<DateTime>(json['parsedDate']),
      suggestedType: serializer.fromJson<String>(json['suggestedType']),
      suggestedCategory: serializer.fromJson<String?>(
        json['suggestedCategory'],
      ),
      counterparty: serializer.fromJson<String?>(json['counterparty']),
      rawSnippet: serializer.fromJson<String>(json['rawSnippet']),
      status: serializer.fromJson<String>(json['status']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      duplicateOfId: serializer.fromJson<String?>(json['duplicateOfId']),
      duplicateScore: serializer.fromJson<double?>(json['duplicateScore']),
      duplicateDismissed: serializer.fromJson<bool>(json['duplicateDismissed']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String?>(userId),
      'gmailMessageId': serializer.toJson<String>(gmailMessageId),
      'source': serializer.toJson<String>(source),
      'emailSubject': serializer.toJson<String>(emailSubject),
      'emailReceivedAt': serializer.toJson<DateTime>(emailReceivedAt),
      'parsedAmount': serializer.toJson<double>(parsedAmount),
      'parsedDescription': serializer.toJson<String>(parsedDescription),
      'parsedDate': serializer.toJson<DateTime>(parsedDate),
      'suggestedType': serializer.toJson<String>(suggestedType),
      'suggestedCategory': serializer.toJson<String?>(suggestedCategory),
      'counterparty': serializer.toJson<String?>(counterparty),
      'rawSnippet': serializer.toJson<String>(rawSnippet),
      'status': serializer.toJson<String>(status),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'duplicateOfId': serializer.toJson<String?>(duplicateOfId),
      'duplicateScore': serializer.toJson<double?>(duplicateScore),
      'duplicateDismissed': serializer.toJson<bool>(duplicateDismissed),
    };
  }

  PendingTransaction copyWith({
    String? id,
    Value<String?> userId = const Value.absent(),
    String? gmailMessageId,
    String? source,
    String? emailSubject,
    DateTime? emailReceivedAt,
    double? parsedAmount,
    String? parsedDescription,
    DateTime? parsedDate,
    String? suggestedType,
    Value<String?> suggestedCategory = const Value.absent(),
    Value<String?> counterparty = const Value.absent(),
    String? rawSnippet,
    String? status,
    DateTime? createdAt,
    Value<String?> duplicateOfId = const Value.absent(),
    Value<double?> duplicateScore = const Value.absent(),
    bool? duplicateDismissed,
  }) => PendingTransaction(
    id: id ?? this.id,
    userId: userId.present ? userId.value : this.userId,
    gmailMessageId: gmailMessageId ?? this.gmailMessageId,
    source: source ?? this.source,
    emailSubject: emailSubject ?? this.emailSubject,
    emailReceivedAt: emailReceivedAt ?? this.emailReceivedAt,
    parsedAmount: parsedAmount ?? this.parsedAmount,
    parsedDescription: parsedDescription ?? this.parsedDescription,
    parsedDate: parsedDate ?? this.parsedDate,
    suggestedType: suggestedType ?? this.suggestedType,
    suggestedCategory: suggestedCategory.present
        ? suggestedCategory.value
        : this.suggestedCategory,
    counterparty: counterparty.present ? counterparty.value : this.counterparty,
    rawSnippet: rawSnippet ?? this.rawSnippet,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
    duplicateOfId: duplicateOfId.present
        ? duplicateOfId.value
        : this.duplicateOfId,
    duplicateScore: duplicateScore.present
        ? duplicateScore.value
        : this.duplicateScore,
    duplicateDismissed: duplicateDismissed ?? this.duplicateDismissed,
  );
  PendingTransaction copyWithCompanion(PendingTransactionsCompanion data) {
    return PendingTransaction(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      gmailMessageId: data.gmailMessageId.present
          ? data.gmailMessageId.value
          : this.gmailMessageId,
      source: data.source.present ? data.source.value : this.source,
      emailSubject: data.emailSubject.present
          ? data.emailSubject.value
          : this.emailSubject,
      emailReceivedAt: data.emailReceivedAt.present
          ? data.emailReceivedAt.value
          : this.emailReceivedAt,
      parsedAmount: data.parsedAmount.present
          ? data.parsedAmount.value
          : this.parsedAmount,
      parsedDescription: data.parsedDescription.present
          ? data.parsedDescription.value
          : this.parsedDescription,
      parsedDate: data.parsedDate.present
          ? data.parsedDate.value
          : this.parsedDate,
      suggestedType: data.suggestedType.present
          ? data.suggestedType.value
          : this.suggestedType,
      suggestedCategory: data.suggestedCategory.present
          ? data.suggestedCategory.value
          : this.suggestedCategory,
      counterparty: data.counterparty.present
          ? data.counterparty.value
          : this.counterparty,
      rawSnippet: data.rawSnippet.present
          ? data.rawSnippet.value
          : this.rawSnippet,
      status: data.status.present ? data.status.value : this.status,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      duplicateOfId: data.duplicateOfId.present
          ? data.duplicateOfId.value
          : this.duplicateOfId,
      duplicateScore: data.duplicateScore.present
          ? data.duplicateScore.value
          : this.duplicateScore,
      duplicateDismissed: data.duplicateDismissed.present
          ? data.duplicateDismissed.value
          : this.duplicateDismissed,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PendingTransaction(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('gmailMessageId: $gmailMessageId, ')
          ..write('source: $source, ')
          ..write('emailSubject: $emailSubject, ')
          ..write('emailReceivedAt: $emailReceivedAt, ')
          ..write('parsedAmount: $parsedAmount, ')
          ..write('parsedDescription: $parsedDescription, ')
          ..write('parsedDate: $parsedDate, ')
          ..write('suggestedType: $suggestedType, ')
          ..write('suggestedCategory: $suggestedCategory, ')
          ..write('counterparty: $counterparty, ')
          ..write('rawSnippet: $rawSnippet, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('duplicateOfId: $duplicateOfId, ')
          ..write('duplicateScore: $duplicateScore, ')
          ..write('duplicateDismissed: $duplicateDismissed')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    gmailMessageId,
    source,
    emailSubject,
    emailReceivedAt,
    parsedAmount,
    parsedDescription,
    parsedDate,
    suggestedType,
    suggestedCategory,
    counterparty,
    rawSnippet,
    status,
    createdAt,
    duplicateOfId,
    duplicateScore,
    duplicateDismissed,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PendingTransaction &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.gmailMessageId == this.gmailMessageId &&
          other.source == this.source &&
          other.emailSubject == this.emailSubject &&
          other.emailReceivedAt == this.emailReceivedAt &&
          other.parsedAmount == this.parsedAmount &&
          other.parsedDescription == this.parsedDescription &&
          other.parsedDate == this.parsedDate &&
          other.suggestedType == this.suggestedType &&
          other.suggestedCategory == this.suggestedCategory &&
          other.counterparty == this.counterparty &&
          other.rawSnippet == this.rawSnippet &&
          other.status == this.status &&
          other.createdAt == this.createdAt &&
          other.duplicateOfId == this.duplicateOfId &&
          other.duplicateScore == this.duplicateScore &&
          other.duplicateDismissed == this.duplicateDismissed);
}

class PendingTransactionsCompanion extends UpdateCompanion<PendingTransaction> {
  final Value<String> id;
  final Value<String?> userId;
  final Value<String> gmailMessageId;
  final Value<String> source;
  final Value<String> emailSubject;
  final Value<DateTime> emailReceivedAt;
  final Value<double> parsedAmount;
  final Value<String> parsedDescription;
  final Value<DateTime> parsedDate;
  final Value<String> suggestedType;
  final Value<String?> suggestedCategory;
  final Value<String?> counterparty;
  final Value<String> rawSnippet;
  final Value<String> status;
  final Value<DateTime> createdAt;
  final Value<String?> duplicateOfId;
  final Value<double?> duplicateScore;
  final Value<bool> duplicateDismissed;
  final Value<int> rowid;
  const PendingTransactionsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.gmailMessageId = const Value.absent(),
    this.source = const Value.absent(),
    this.emailSubject = const Value.absent(),
    this.emailReceivedAt = const Value.absent(),
    this.parsedAmount = const Value.absent(),
    this.parsedDescription = const Value.absent(),
    this.parsedDate = const Value.absent(),
    this.suggestedType = const Value.absent(),
    this.suggestedCategory = const Value.absent(),
    this.counterparty = const Value.absent(),
    this.rawSnippet = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.duplicateOfId = const Value.absent(),
    this.duplicateScore = const Value.absent(),
    this.duplicateDismissed = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PendingTransactionsCompanion.insert({
    required String id,
    this.userId = const Value.absent(),
    required String gmailMessageId,
    this.source = const Value.absent(),
    required String emailSubject,
    required DateTime emailReceivedAt,
    required double parsedAmount,
    required String parsedDescription,
    required DateTime parsedDate,
    this.suggestedType = const Value.absent(),
    this.suggestedCategory = const Value.absent(),
    this.counterparty = const Value.absent(),
    this.rawSnippet = const Value.absent(),
    this.status = const Value.absent(),
    required DateTime createdAt,
    this.duplicateOfId = const Value.absent(),
    this.duplicateScore = const Value.absent(),
    this.duplicateDismissed = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       gmailMessageId = Value(gmailMessageId),
       emailSubject = Value(emailSubject),
       emailReceivedAt = Value(emailReceivedAt),
       parsedAmount = Value(parsedAmount),
       parsedDescription = Value(parsedDescription),
       parsedDate = Value(parsedDate),
       createdAt = Value(createdAt);
  static Insertable<PendingTransaction> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? gmailMessageId,
    Expression<String>? source,
    Expression<String>? emailSubject,
    Expression<DateTime>? emailReceivedAt,
    Expression<double>? parsedAmount,
    Expression<String>? parsedDescription,
    Expression<DateTime>? parsedDate,
    Expression<String>? suggestedType,
    Expression<String>? suggestedCategory,
    Expression<String>? counterparty,
    Expression<String>? rawSnippet,
    Expression<String>? status,
    Expression<DateTime>? createdAt,
    Expression<String>? duplicateOfId,
    Expression<double>? duplicateScore,
    Expression<bool>? duplicateDismissed,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (gmailMessageId != null) 'gmail_message_id': gmailMessageId,
      if (source != null) 'source': source,
      if (emailSubject != null) 'email_subject': emailSubject,
      if (emailReceivedAt != null) 'email_received_at': emailReceivedAt,
      if (parsedAmount != null) 'parsed_amount': parsedAmount,
      if (parsedDescription != null) 'parsed_description': parsedDescription,
      if (parsedDate != null) 'parsed_date': parsedDate,
      if (suggestedType != null) 'suggested_type': suggestedType,
      if (suggestedCategory != null) 'suggested_category': suggestedCategory,
      if (counterparty != null) 'counterparty': counterparty,
      if (rawSnippet != null) 'raw_snippet': rawSnippet,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt,
      if (duplicateOfId != null) 'duplicate_of_id': duplicateOfId,
      if (duplicateScore != null) 'duplicate_score': duplicateScore,
      if (duplicateDismissed != null) 'duplicate_dismissed': duplicateDismissed,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PendingTransactionsCompanion copyWith({
    Value<String>? id,
    Value<String?>? userId,
    Value<String>? gmailMessageId,
    Value<String>? source,
    Value<String>? emailSubject,
    Value<DateTime>? emailReceivedAt,
    Value<double>? parsedAmount,
    Value<String>? parsedDescription,
    Value<DateTime>? parsedDate,
    Value<String>? suggestedType,
    Value<String?>? suggestedCategory,
    Value<String?>? counterparty,
    Value<String>? rawSnippet,
    Value<String>? status,
    Value<DateTime>? createdAt,
    Value<String?>? duplicateOfId,
    Value<double?>? duplicateScore,
    Value<bool>? duplicateDismissed,
    Value<int>? rowid,
  }) {
    return PendingTransactionsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      gmailMessageId: gmailMessageId ?? this.gmailMessageId,
      source: source ?? this.source,
      emailSubject: emailSubject ?? this.emailSubject,
      emailReceivedAt: emailReceivedAt ?? this.emailReceivedAt,
      parsedAmount: parsedAmount ?? this.parsedAmount,
      parsedDescription: parsedDescription ?? this.parsedDescription,
      parsedDate: parsedDate ?? this.parsedDate,
      suggestedType: suggestedType ?? this.suggestedType,
      suggestedCategory: suggestedCategory ?? this.suggestedCategory,
      counterparty: counterparty ?? this.counterparty,
      rawSnippet: rawSnippet ?? this.rawSnippet,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      duplicateOfId: duplicateOfId ?? this.duplicateOfId,
      duplicateScore: duplicateScore ?? this.duplicateScore,
      duplicateDismissed: duplicateDismissed ?? this.duplicateDismissed,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (gmailMessageId.present) {
      map['gmail_message_id'] = Variable<String>(gmailMessageId.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (emailSubject.present) {
      map['email_subject'] = Variable<String>(emailSubject.value);
    }
    if (emailReceivedAt.present) {
      map['email_received_at'] = Variable<DateTime>(emailReceivedAt.value);
    }
    if (parsedAmount.present) {
      map['parsed_amount'] = Variable<double>(parsedAmount.value);
    }
    if (parsedDescription.present) {
      map['parsed_description'] = Variable<String>(parsedDescription.value);
    }
    if (parsedDate.present) {
      map['parsed_date'] = Variable<DateTime>(parsedDate.value);
    }
    if (suggestedType.present) {
      map['suggested_type'] = Variable<String>(suggestedType.value);
    }
    if (suggestedCategory.present) {
      map['suggested_category'] = Variable<String>(suggestedCategory.value);
    }
    if (counterparty.present) {
      map['counterparty'] = Variable<String>(counterparty.value);
    }
    if (rawSnippet.present) {
      map['raw_snippet'] = Variable<String>(rawSnippet.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (duplicateOfId.present) {
      map['duplicate_of_id'] = Variable<String>(duplicateOfId.value);
    }
    if (duplicateScore.present) {
      map['duplicate_score'] = Variable<double>(duplicateScore.value);
    }
    if (duplicateDismissed.present) {
      map['duplicate_dismissed'] = Variable<bool>(duplicateDismissed.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PendingTransactionsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('gmailMessageId: $gmailMessageId, ')
          ..write('source: $source, ')
          ..write('emailSubject: $emailSubject, ')
          ..write('emailReceivedAt: $emailReceivedAt, ')
          ..write('parsedAmount: $parsedAmount, ')
          ..write('parsedDescription: $parsedDescription, ')
          ..write('parsedDate: $parsedDate, ')
          ..write('suggestedType: $suggestedType, ')
          ..write('suggestedCategory: $suggestedCategory, ')
          ..write('counterparty: $counterparty, ')
          ..write('rawSnippet: $rawSnippet, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('duplicateOfId: $duplicateOfId, ')
          ..write('duplicateScore: $duplicateScore, ')
          ..write('duplicateDismissed: $duplicateDismissed, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncLocksTable extends SyncLocks
    with TableInfo<$SyncLocksTable, SyncLock> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncLocksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _runningMeta = const VerificationMeta(
    'running',
  );
  @override
  late final GeneratedColumn<bool> running = GeneratedColumn<bool>(
    'running',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("running" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _acquiredAtMeta = const VerificationMeta(
    'acquiredAt',
  );
  @override
  late final GeneratedColumn<DateTime> acquiredAt = GeneratedColumn<DateTime>(
    'acquired_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, running, acquiredAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_locks';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncLock> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('running')) {
      context.handle(
        _runningMeta,
        running.isAcceptableOrUnknown(data['running']!, _runningMeta),
      );
    }
    if (data.containsKey('acquired_at')) {
      context.handle(
        _acquiredAtMeta,
        acquiredAt.isAcceptableOrUnknown(data['acquired_at']!, _acquiredAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncLock map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncLock(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      running: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}running'],
      )!,
      acquiredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}acquired_at'],
      ),
    );
  }

  @override
  $SyncLocksTable createAlias(String alias) {
    return $SyncLocksTable(attachedDatabase, alias);
  }
}

class SyncLock extends DataClass implements Insertable<SyncLock> {
  final String id;
  final bool running;
  final DateTime? acquiredAt;
  const SyncLock({required this.id, required this.running, this.acquiredAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['running'] = Variable<bool>(running);
    if (!nullToAbsent || acquiredAt != null) {
      map['acquired_at'] = Variable<DateTime>(acquiredAt);
    }
    return map;
  }

  SyncLocksCompanion toCompanion(bool nullToAbsent) {
    return SyncLocksCompanion(
      id: Value(id),
      running: Value(running),
      acquiredAt: acquiredAt == null && nullToAbsent
          ? const Value.absent()
          : Value(acquiredAt),
    );
  }

  factory SyncLock.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncLock(
      id: serializer.fromJson<String>(json['id']),
      running: serializer.fromJson<bool>(json['running']),
      acquiredAt: serializer.fromJson<DateTime?>(json['acquiredAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'running': serializer.toJson<bool>(running),
      'acquiredAt': serializer.toJson<DateTime?>(acquiredAt),
    };
  }

  SyncLock copyWith({
    String? id,
    bool? running,
    Value<DateTime?> acquiredAt = const Value.absent(),
  }) => SyncLock(
    id: id ?? this.id,
    running: running ?? this.running,
    acquiredAt: acquiredAt.present ? acquiredAt.value : this.acquiredAt,
  );
  SyncLock copyWithCompanion(SyncLocksCompanion data) {
    return SyncLock(
      id: data.id.present ? data.id.value : this.id,
      running: data.running.present ? data.running.value : this.running,
      acquiredAt: data.acquiredAt.present
          ? data.acquiredAt.value
          : this.acquiredAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncLock(')
          ..write('id: $id, ')
          ..write('running: $running, ')
          ..write('acquiredAt: $acquiredAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, running, acquiredAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncLock &&
          other.id == this.id &&
          other.running == this.running &&
          other.acquiredAt == this.acquiredAt);
}

class SyncLocksCompanion extends UpdateCompanion<SyncLock> {
  final Value<String> id;
  final Value<bool> running;
  final Value<DateTime?> acquiredAt;
  final Value<int> rowid;
  const SyncLocksCompanion({
    this.id = const Value.absent(),
    this.running = const Value.absent(),
    this.acquiredAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncLocksCompanion.insert({
    required String id,
    this.running = const Value.absent(),
    this.acquiredAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<SyncLock> custom({
    Expression<String>? id,
    Expression<bool>? running,
    Expression<DateTime>? acquiredAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (running != null) 'running': running,
      if (acquiredAt != null) 'acquired_at': acquiredAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncLocksCompanion copyWith({
    Value<String>? id,
    Value<bool>? running,
    Value<DateTime?>? acquiredAt,
    Value<int>? rowid,
  }) {
    return SyncLocksCompanion(
      id: id ?? this.id,
      running: running ?? this.running,
      acquiredAt: acquiredAt ?? this.acquiredAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (running.present) {
      map['running'] = Variable<bool>(running.value);
    }
    if (acquiredAt.present) {
      map['acquired_at'] = Variable<DateTime>(acquiredAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncLocksCompanion(')
          ..write('id: $id, ')
          ..write('running: $running, ')
          ..write('acquiredAt: $acquiredAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncFailuresTable extends SyncFailures
    with TableInfo<$SyncFailuresTable, SyncFailure> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncFailuresTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _collectionMeta = const VerificationMeta(
    'collection',
  );
  @override
  late final GeneratedColumn<String> collection = GeneratedColumn<String>(
    'collection',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordIdMeta = const VerificationMeta(
    'recordId',
  );
  @override
  late final GeneratedColumn<String> recordId = GeneratedColumn<String>(
    'record_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastUpdatedMsMeta = const VerificationMeta(
    'lastUpdatedMs',
  );
  @override
  late final GeneratedColumn<int> lastUpdatedMs = GeneratedColumn<int>(
    'last_updated_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _lastAttemptAtMeta = const VerificationMeta(
    'lastAttemptAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastAttemptAt =
      GeneratedColumn<DateTime>(
        'last_attempt_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    collection,
    recordId,
    lastUpdatedMs,
    attempts,
    lastError,
    lastAttemptAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_failures';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncFailure> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('collection')) {
      context.handle(
        _collectionMeta,
        collection.isAcceptableOrUnknown(data['collection']!, _collectionMeta),
      );
    } else if (isInserting) {
      context.missing(_collectionMeta);
    }
    if (data.containsKey('record_id')) {
      context.handle(
        _recordIdMeta,
        recordId.isAcceptableOrUnknown(data['record_id']!, _recordIdMeta),
      );
    } else if (isInserting) {
      context.missing(_recordIdMeta);
    }
    if (data.containsKey('last_updated_ms')) {
      context.handle(
        _lastUpdatedMsMeta,
        lastUpdatedMs.isAcceptableOrUnknown(
          data['last_updated_ms']!,
          _lastUpdatedMsMeta,
        ),
      );
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('last_attempt_at')) {
      context.handle(
        _lastAttemptAtMeta,
        lastAttemptAt.isAcceptableOrUnknown(
          data['last_attempt_at']!,
          _lastAttemptAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {collection, recordId};
  @override
  SyncFailure map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncFailure(
      collection: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}collection'],
      )!,
      recordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}record_id'],
      )!,
      lastUpdatedMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_updated_ms'],
      )!,
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      )!,
      lastAttemptAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_attempt_at'],
      ),
    );
  }

  @override
  $SyncFailuresTable createAlias(String alias) {
    return $SyncFailuresTable(attachedDatabase, alias);
  }
}

class SyncFailure extends DataClass implements Insertable<SyncFailure> {
  final String collection;
  final String recordId;
  final int lastUpdatedMs;
  final int attempts;
  final String lastError;
  final DateTime? lastAttemptAt;
  const SyncFailure({
    required this.collection,
    required this.recordId,
    required this.lastUpdatedMs,
    required this.attempts,
    required this.lastError,
    this.lastAttemptAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['collection'] = Variable<String>(collection);
    map['record_id'] = Variable<String>(recordId);
    map['last_updated_ms'] = Variable<int>(lastUpdatedMs);
    map['attempts'] = Variable<int>(attempts);
    map['last_error'] = Variable<String>(lastError);
    if (!nullToAbsent || lastAttemptAt != null) {
      map['last_attempt_at'] = Variable<DateTime>(lastAttemptAt);
    }
    return map;
  }

  SyncFailuresCompanion toCompanion(bool nullToAbsent) {
    return SyncFailuresCompanion(
      collection: Value(collection),
      recordId: Value(recordId),
      lastUpdatedMs: Value(lastUpdatedMs),
      attempts: Value(attempts),
      lastError: Value(lastError),
      lastAttemptAt: lastAttemptAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastAttemptAt),
    );
  }

  factory SyncFailure.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncFailure(
      collection: serializer.fromJson<String>(json['collection']),
      recordId: serializer.fromJson<String>(json['recordId']),
      lastUpdatedMs: serializer.fromJson<int>(json['lastUpdatedMs']),
      attempts: serializer.fromJson<int>(json['attempts']),
      lastError: serializer.fromJson<String>(json['lastError']),
      lastAttemptAt: serializer.fromJson<DateTime?>(json['lastAttemptAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'collection': serializer.toJson<String>(collection),
      'recordId': serializer.toJson<String>(recordId),
      'lastUpdatedMs': serializer.toJson<int>(lastUpdatedMs),
      'attempts': serializer.toJson<int>(attempts),
      'lastError': serializer.toJson<String>(lastError),
      'lastAttemptAt': serializer.toJson<DateTime?>(lastAttemptAt),
    };
  }

  SyncFailure copyWith({
    String? collection,
    String? recordId,
    int? lastUpdatedMs,
    int? attempts,
    String? lastError,
    Value<DateTime?> lastAttemptAt = const Value.absent(),
  }) => SyncFailure(
    collection: collection ?? this.collection,
    recordId: recordId ?? this.recordId,
    lastUpdatedMs: lastUpdatedMs ?? this.lastUpdatedMs,
    attempts: attempts ?? this.attempts,
    lastError: lastError ?? this.lastError,
    lastAttemptAt: lastAttemptAt.present
        ? lastAttemptAt.value
        : this.lastAttemptAt,
  );
  SyncFailure copyWithCompanion(SyncFailuresCompanion data) {
    return SyncFailure(
      collection: data.collection.present
          ? data.collection.value
          : this.collection,
      recordId: data.recordId.present ? data.recordId.value : this.recordId,
      lastUpdatedMs: data.lastUpdatedMs.present
          ? data.lastUpdatedMs.value
          : this.lastUpdatedMs,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      lastAttemptAt: data.lastAttemptAt.present
          ? data.lastAttemptAt.value
          : this.lastAttemptAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncFailure(')
          ..write('collection: $collection, ')
          ..write('recordId: $recordId, ')
          ..write('lastUpdatedMs: $lastUpdatedMs, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError, ')
          ..write('lastAttemptAt: $lastAttemptAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    collection,
    recordId,
    lastUpdatedMs,
    attempts,
    lastError,
    lastAttemptAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncFailure &&
          other.collection == this.collection &&
          other.recordId == this.recordId &&
          other.lastUpdatedMs == this.lastUpdatedMs &&
          other.attempts == this.attempts &&
          other.lastError == this.lastError &&
          other.lastAttemptAt == this.lastAttemptAt);
}

class SyncFailuresCompanion extends UpdateCompanion<SyncFailure> {
  final Value<String> collection;
  final Value<String> recordId;
  final Value<int> lastUpdatedMs;
  final Value<int> attempts;
  final Value<String> lastError;
  final Value<DateTime?> lastAttemptAt;
  final Value<int> rowid;
  const SyncFailuresCompanion({
    this.collection = const Value.absent(),
    this.recordId = const Value.absent(),
    this.lastUpdatedMs = const Value.absent(),
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
    this.lastAttemptAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncFailuresCompanion.insert({
    required String collection,
    required String recordId,
    this.lastUpdatedMs = const Value.absent(),
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
    this.lastAttemptAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : collection = Value(collection),
       recordId = Value(recordId);
  static Insertable<SyncFailure> custom({
    Expression<String>? collection,
    Expression<String>? recordId,
    Expression<int>? lastUpdatedMs,
    Expression<int>? attempts,
    Expression<String>? lastError,
    Expression<DateTime>? lastAttemptAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (collection != null) 'collection': collection,
      if (recordId != null) 'record_id': recordId,
      if (lastUpdatedMs != null) 'last_updated_ms': lastUpdatedMs,
      if (attempts != null) 'attempts': attempts,
      if (lastError != null) 'last_error': lastError,
      if (lastAttemptAt != null) 'last_attempt_at': lastAttemptAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncFailuresCompanion copyWith({
    Value<String>? collection,
    Value<String>? recordId,
    Value<int>? lastUpdatedMs,
    Value<int>? attempts,
    Value<String>? lastError,
    Value<DateTime?>? lastAttemptAt,
    Value<int>? rowid,
  }) {
    return SyncFailuresCompanion(
      collection: collection ?? this.collection,
      recordId: recordId ?? this.recordId,
      lastUpdatedMs: lastUpdatedMs ?? this.lastUpdatedMs,
      attempts: attempts ?? this.attempts,
      lastError: lastError ?? this.lastError,
      lastAttemptAt: lastAttemptAt ?? this.lastAttemptAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (collection.present) {
      map['collection'] = Variable<String>(collection.value);
    }
    if (recordId.present) {
      map['record_id'] = Variable<String>(recordId.value);
    }
    if (lastUpdatedMs.present) {
      map['last_updated_ms'] = Variable<int>(lastUpdatedMs.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (lastAttemptAt.present) {
      map['last_attempt_at'] = Variable<DateTime>(lastAttemptAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncFailuresCompanion(')
          ..write('collection: $collection, ')
          ..write('recordId: $recordId, ')
          ..write('lastUpdatedMs: $lastUpdatedMs, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError, ')
          ..write('lastAttemptAt: $lastAttemptAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CategoriesTable categories = $CategoriesTable(this);
  late final $TagsTable tags = $TagsTable(this);
  late final $AccountsTable accounts = $AccountsTable(this);
  late final $TransactionsTable transactions = $TransactionsTable(this);
  late final $BudgetsTable budgets = $BudgetsTable(this);
  late final $InstallmentsTable installments = $InstallmentsTable(this);
  late final $PivaProfilesTable pivaProfiles = $PivaProfilesTable(this);
  late final $PivaPaymentsTable pivaPayments = $PivaPaymentsTable(this);
  late final $PendingTransactionsTable pendingTransactions =
      $PendingTransactionsTable(this);
  late final $SyncLocksTable syncLocks = $SyncLocksTable(this);
  late final $SyncFailuresTable syncFailures = $SyncFailuresTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    categories,
    tags,
    accounts,
    transactions,
    budgets,
    installments,
    pivaProfiles,
    pivaPayments,
    pendingTransactions,
    syncLocks,
    syncFailures,
  ];
}

typedef $$CategoriesTableCreateCompanionBuilder =
    CategoriesCompanion Function({
      required String id,
      Value<String?> userId,
      required String name,
      required int iconCode,
      required int colorHex,
      required String type,
      Value<String?> description,
      Value<int?> colorSlot,
      Value<bool> isDeleted,
      Value<DateTime?> lastUpdated,
      Value<int> rowid,
    });
typedef $$CategoriesTableUpdateCompanionBuilder =
    CategoriesCompanion Function({
      Value<String> id,
      Value<String?> userId,
      Value<String> name,
      Value<int> iconCode,
      Value<int> colorHex,
      Value<String> type,
      Value<String?> description,
      Value<int?> colorSlot,
      Value<bool> isDeleted,
      Value<DateTime?> lastUpdated,
      Value<int> rowid,
    });

class $$CategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get iconCode => $composableBuilder(
    column: $table.iconCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colorSlot => $composableBuilder(
    column: $table.colorSlot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastUpdated => $composableBuilder(
    column: $table.lastUpdated,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get iconCode => $composableBuilder(
    column: $table.iconCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colorSlot => $composableBuilder(
    column: $table.colorSlot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastUpdated => $composableBuilder(
    column: $table.lastUpdated,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get iconCode =>
      $composableBuilder(column: $table.iconCode, builder: (column) => column);

  GeneratedColumn<int> get colorHex =>
      $composableBuilder(column: $table.colorHex, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<int> get colorSlot =>
      $composableBuilder(column: $table.colorSlot, builder: (column) => column);

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<DateTime> get lastUpdated => $composableBuilder(
    column: $table.lastUpdated,
    builder: (column) => column,
  );
}

class $$CategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoriesTable,
          Category,
          $$CategoriesTableFilterComposer,
          $$CategoriesTableOrderingComposer,
          $$CategoriesTableAnnotationComposer,
          $$CategoriesTableCreateCompanionBuilder,
          $$CategoriesTableUpdateCompanionBuilder,
          (Category, BaseReferences<_$AppDatabase, $CategoriesTable, Category>),
          Category,
          PrefetchHooks Function()
        > {
  $$CategoriesTableTableManager(_$AppDatabase db, $CategoriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> userId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> iconCode = const Value.absent(),
                Value<int> colorHex = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<int?> colorSlot = const Value.absent(),
                Value<bool> isDeleted = const Value.absent(),
                Value<DateTime?> lastUpdated = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion(
                id: id,
                userId: userId,
                name: name,
                iconCode: iconCode,
                colorHex: colorHex,
                type: type,
                description: description,
                colorSlot: colorSlot,
                isDeleted: isDeleted,
                lastUpdated: lastUpdated,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> userId = const Value.absent(),
                required String name,
                required int iconCode,
                required int colorHex,
                required String type,
                Value<String?> description = const Value.absent(),
                Value<int?> colorSlot = const Value.absent(),
                Value<bool> isDeleted = const Value.absent(),
                Value<DateTime?> lastUpdated = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion.insert(
                id: id,
                userId: userId,
                name: name,
                iconCode: iconCode,
                colorHex: colorHex,
                type: type,
                description: description,
                colorSlot: colorSlot,
                isDeleted: isDeleted,
                lastUpdated: lastUpdated,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoriesTable,
      Category,
      $$CategoriesTableFilterComposer,
      $$CategoriesTableOrderingComposer,
      $$CategoriesTableAnnotationComposer,
      $$CategoriesTableCreateCompanionBuilder,
      $$CategoriesTableUpdateCompanionBuilder,
      (Category, BaseReferences<_$AppDatabase, $CategoriesTable, Category>),
      Category,
      PrefetchHooks Function()
    >;
typedef $$TagsTableCreateCompanionBuilder =
    TagsCompanion Function({
      required String id,
      Value<String?> userId,
      required String name,
      required int colorHex,
      Value<bool> isDeleted,
      Value<DateTime?> lastUpdated,
      Value<int> rowid,
    });
typedef $$TagsTableUpdateCompanionBuilder =
    TagsCompanion Function({
      Value<String> id,
      Value<String?> userId,
      Value<String> name,
      Value<int> colorHex,
      Value<bool> isDeleted,
      Value<DateTime?> lastUpdated,
      Value<int> rowid,
    });

class $$TagsTableFilterComposer extends Composer<_$AppDatabase, $TagsTable> {
  $$TagsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastUpdated => $composableBuilder(
    column: $table.lastUpdated,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TagsTableOrderingComposer extends Composer<_$AppDatabase, $TagsTable> {
  $$TagsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastUpdated => $composableBuilder(
    column: $table.lastUpdated,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TagsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TagsTable> {
  $$TagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get colorHex =>
      $composableBuilder(column: $table.colorHex, builder: (column) => column);

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<DateTime> get lastUpdated => $composableBuilder(
    column: $table.lastUpdated,
    builder: (column) => column,
  );
}

class $$TagsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TagsTable,
          Tag,
          $$TagsTableFilterComposer,
          $$TagsTableOrderingComposer,
          $$TagsTableAnnotationComposer,
          $$TagsTableCreateCompanionBuilder,
          $$TagsTableUpdateCompanionBuilder,
          (Tag, BaseReferences<_$AppDatabase, $TagsTable, Tag>),
          Tag,
          PrefetchHooks Function()
        > {
  $$TagsTableTableManager(_$AppDatabase db, $TagsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> userId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> colorHex = const Value.absent(),
                Value<bool> isDeleted = const Value.absent(),
                Value<DateTime?> lastUpdated = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TagsCompanion(
                id: id,
                userId: userId,
                name: name,
                colorHex: colorHex,
                isDeleted: isDeleted,
                lastUpdated: lastUpdated,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> userId = const Value.absent(),
                required String name,
                required int colorHex,
                Value<bool> isDeleted = const Value.absent(),
                Value<DateTime?> lastUpdated = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TagsCompanion.insert(
                id: id,
                userId: userId,
                name: name,
                colorHex: colorHex,
                isDeleted: isDeleted,
                lastUpdated: lastUpdated,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TagsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TagsTable,
      Tag,
      $$TagsTableFilterComposer,
      $$TagsTableOrderingComposer,
      $$TagsTableAnnotationComposer,
      $$TagsTableCreateCompanionBuilder,
      $$TagsTableUpdateCompanionBuilder,
      (Tag, BaseReferences<_$AppDatabase, $TagsTable, Tag>),
      Tag,
      PrefetchHooks Function()
    >;
typedef $$AccountsTableCreateCompanionBuilder =
    AccountsCompanion Function({
      required String id,
      Value<String?> userId,
      required String name,
      Value<double> balance,
      Value<String> currency,
      Value<String?> providerName,
      Value<bool> isDefault,
      Value<DateTime?> initialBalanceDate,
      Value<bool> isDeleted,
      Value<DateTime?> lastUpdated,
      Value<int> rowid,
    });
typedef $$AccountsTableUpdateCompanionBuilder =
    AccountsCompanion Function({
      Value<String> id,
      Value<String?> userId,
      Value<String> name,
      Value<double> balance,
      Value<String> currency,
      Value<String?> providerName,
      Value<bool> isDefault,
      Value<DateTime?> initialBalanceDate,
      Value<bool> isDeleted,
      Value<DateTime?> lastUpdated,
      Value<int> rowid,
    });

class $$AccountsTableFilterComposer
    extends Composer<_$AppDatabase, $AccountsTable> {
  $$AccountsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get balance => $composableBuilder(
    column: $table.balance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get providerName => $composableBuilder(
    column: $table.providerName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get initialBalanceDate => $composableBuilder(
    column: $table.initialBalanceDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastUpdated => $composableBuilder(
    column: $table.lastUpdated,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AccountsTableOrderingComposer
    extends Composer<_$AppDatabase, $AccountsTable> {
  $$AccountsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get balance => $composableBuilder(
    column: $table.balance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get providerName => $composableBuilder(
    column: $table.providerName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get initialBalanceDate => $composableBuilder(
    column: $table.initialBalanceDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastUpdated => $composableBuilder(
    column: $table.lastUpdated,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AccountsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AccountsTable> {
  $$AccountsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get balance =>
      $composableBuilder(column: $table.balance, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get providerName => $composableBuilder(
    column: $table.providerName,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isDefault =>
      $composableBuilder(column: $table.isDefault, builder: (column) => column);

  GeneratedColumn<DateTime> get initialBalanceDate => $composableBuilder(
    column: $table.initialBalanceDate,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<DateTime> get lastUpdated => $composableBuilder(
    column: $table.lastUpdated,
    builder: (column) => column,
  );
}

class $$AccountsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AccountsTable,
          Account,
          $$AccountsTableFilterComposer,
          $$AccountsTableOrderingComposer,
          $$AccountsTableAnnotationComposer,
          $$AccountsTableCreateCompanionBuilder,
          $$AccountsTableUpdateCompanionBuilder,
          (Account, BaseReferences<_$AppDatabase, $AccountsTable, Account>),
          Account,
          PrefetchHooks Function()
        > {
  $$AccountsTableTableManager(_$AppDatabase db, $AccountsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AccountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AccountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AccountsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> userId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double> balance = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String?> providerName = const Value.absent(),
                Value<bool> isDefault = const Value.absent(),
                Value<DateTime?> initialBalanceDate = const Value.absent(),
                Value<bool> isDeleted = const Value.absent(),
                Value<DateTime?> lastUpdated = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AccountsCompanion(
                id: id,
                userId: userId,
                name: name,
                balance: balance,
                currency: currency,
                providerName: providerName,
                isDefault: isDefault,
                initialBalanceDate: initialBalanceDate,
                isDeleted: isDeleted,
                lastUpdated: lastUpdated,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> userId = const Value.absent(),
                required String name,
                Value<double> balance = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String?> providerName = const Value.absent(),
                Value<bool> isDefault = const Value.absent(),
                Value<DateTime?> initialBalanceDate = const Value.absent(),
                Value<bool> isDeleted = const Value.absent(),
                Value<DateTime?> lastUpdated = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AccountsCompanion.insert(
                id: id,
                userId: userId,
                name: name,
                balance: balance,
                currency: currency,
                providerName: providerName,
                isDefault: isDefault,
                initialBalanceDate: initialBalanceDate,
                isDeleted: isDeleted,
                lastUpdated: lastUpdated,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AccountsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AccountsTable,
      Account,
      $$AccountsTableFilterComposer,
      $$AccountsTableOrderingComposer,
      $$AccountsTableAnnotationComposer,
      $$AccountsTableCreateCompanionBuilder,
      $$AccountsTableUpdateCompanionBuilder,
      (Account, BaseReferences<_$AppDatabase, $AccountsTable, Account>),
      Account,
      PrefetchHooks Function()
    >;
typedef $$TransactionsTableCreateCompanionBuilder =
    TransactionsCompanion Function({
      required String id,
      Value<String?> userId,
      Value<String?> accountId,
      Value<String?> toAccountId,
      required double amount,
      required String description,
      required String category,
      Value<String> type,
      required DateTime date,
      Value<List<String>?> tags,
      Value<String?> installmentId,
      Value<double> othersShare,
      Value<String?> reimbursesId,
      Value<String?> taxCommitmentId,
      Value<bool> isDeleted,
      Value<DateTime?> lastUpdated,
      Value<int> rowid,
    });
typedef $$TransactionsTableUpdateCompanionBuilder =
    TransactionsCompanion Function({
      Value<String> id,
      Value<String?> userId,
      Value<String?> accountId,
      Value<String?> toAccountId,
      Value<double> amount,
      Value<String> description,
      Value<String> category,
      Value<String> type,
      Value<DateTime> date,
      Value<List<String>?> tags,
      Value<String?> installmentId,
      Value<double> othersShare,
      Value<String?> reimbursesId,
      Value<String?> taxCommitmentId,
      Value<bool> isDeleted,
      Value<DateTime?> lastUpdated,
      Value<int> rowid,
    });

class $$TransactionsTableFilterComposer
    extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get toAccountId => $composableBuilder(
    column: $table.toAccountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>?, List<String>, String>
  get tags => $composableBuilder(
    column: $table.tags,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get installmentId => $composableBuilder(
    column: $table.installmentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get othersShare => $composableBuilder(
    column: $table.othersShare,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reimbursesId => $composableBuilder(
    column: $table.reimbursesId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get taxCommitmentId => $composableBuilder(
    column: $table.taxCommitmentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastUpdated => $composableBuilder(
    column: $table.lastUpdated,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TransactionsTableOrderingComposer
    extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toAccountId => $composableBuilder(
    column: $table.toAccountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tags => $composableBuilder(
    column: $table.tags,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get installmentId => $composableBuilder(
    column: $table.installmentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get othersShare => $composableBuilder(
    column: $table.othersShare,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reimbursesId => $composableBuilder(
    column: $table.reimbursesId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get taxCommitmentId => $composableBuilder(
    column: $table.taxCommitmentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastUpdated => $composableBuilder(
    column: $table.lastUpdated,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TransactionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<String> get toAccountId => $composableBuilder(
    column: $table.toAccountId,
    builder: (column) => column,
  );

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>?, String> get tags =>
      $composableBuilder(column: $table.tags, builder: (column) => column);

  GeneratedColumn<String> get installmentId => $composableBuilder(
    column: $table.installmentId,
    builder: (column) => column,
  );

  GeneratedColumn<double> get othersShare => $composableBuilder(
    column: $table.othersShare,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reimbursesId => $composableBuilder(
    column: $table.reimbursesId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get taxCommitmentId => $composableBuilder(
    column: $table.taxCommitmentId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<DateTime> get lastUpdated => $composableBuilder(
    column: $table.lastUpdated,
    builder: (column) => column,
  );
}

class $$TransactionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TransactionsTable,
          Transaction,
          $$TransactionsTableFilterComposer,
          $$TransactionsTableOrderingComposer,
          $$TransactionsTableAnnotationComposer,
          $$TransactionsTableCreateCompanionBuilder,
          $$TransactionsTableUpdateCompanionBuilder,
          (
            Transaction,
            BaseReferences<_$AppDatabase, $TransactionsTable, Transaction>,
          ),
          Transaction,
          PrefetchHooks Function()
        > {
  $$TransactionsTableTableManager(_$AppDatabase db, $TransactionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TransactionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TransactionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TransactionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> userId = const Value.absent(),
                Value<String?> accountId = const Value.absent(),
                Value<String?> toAccountId = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<List<String>?> tags = const Value.absent(),
                Value<String?> installmentId = const Value.absent(),
                Value<double> othersShare = const Value.absent(),
                Value<String?> reimbursesId = const Value.absent(),
                Value<String?> taxCommitmentId = const Value.absent(),
                Value<bool> isDeleted = const Value.absent(),
                Value<DateTime?> lastUpdated = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TransactionsCompanion(
                id: id,
                userId: userId,
                accountId: accountId,
                toAccountId: toAccountId,
                amount: amount,
                description: description,
                category: category,
                type: type,
                date: date,
                tags: tags,
                installmentId: installmentId,
                othersShare: othersShare,
                reimbursesId: reimbursesId,
                taxCommitmentId: taxCommitmentId,
                isDeleted: isDeleted,
                lastUpdated: lastUpdated,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> userId = const Value.absent(),
                Value<String?> accountId = const Value.absent(),
                Value<String?> toAccountId = const Value.absent(),
                required double amount,
                required String description,
                required String category,
                Value<String> type = const Value.absent(),
                required DateTime date,
                Value<List<String>?> tags = const Value.absent(),
                Value<String?> installmentId = const Value.absent(),
                Value<double> othersShare = const Value.absent(),
                Value<String?> reimbursesId = const Value.absent(),
                Value<String?> taxCommitmentId = const Value.absent(),
                Value<bool> isDeleted = const Value.absent(),
                Value<DateTime?> lastUpdated = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TransactionsCompanion.insert(
                id: id,
                userId: userId,
                accountId: accountId,
                toAccountId: toAccountId,
                amount: amount,
                description: description,
                category: category,
                type: type,
                date: date,
                tags: tags,
                installmentId: installmentId,
                othersShare: othersShare,
                reimbursesId: reimbursesId,
                taxCommitmentId: taxCommitmentId,
                isDeleted: isDeleted,
                lastUpdated: lastUpdated,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TransactionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TransactionsTable,
      Transaction,
      $$TransactionsTableFilterComposer,
      $$TransactionsTableOrderingComposer,
      $$TransactionsTableAnnotationComposer,
      $$TransactionsTableCreateCompanionBuilder,
      $$TransactionsTableUpdateCompanionBuilder,
      (
        Transaction,
        BaseReferences<_$AppDatabase, $TransactionsTable, Transaction>,
      ),
      Transaction,
      PrefetchHooks Function()
    >;
typedef $$BudgetsTableCreateCompanionBuilder =
    BudgetsCompanion Function({
      required String id,
      Value<String?> userId,
      required String category,
      required double limitAmount,
      required String period,
      Value<bool> isDeleted,
      Value<DateTime?> lastUpdated,
      Value<int> rowid,
    });
typedef $$BudgetsTableUpdateCompanionBuilder =
    BudgetsCompanion Function({
      Value<String> id,
      Value<String?> userId,
      Value<String> category,
      Value<double> limitAmount,
      Value<String> period,
      Value<bool> isDeleted,
      Value<DateTime?> lastUpdated,
      Value<int> rowid,
    });

class $$BudgetsTableFilterComposer
    extends Composer<_$AppDatabase, $BudgetsTable> {
  $$BudgetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get limitAmount => $composableBuilder(
    column: $table.limitAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get period => $composableBuilder(
    column: $table.period,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastUpdated => $composableBuilder(
    column: $table.lastUpdated,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BudgetsTableOrderingComposer
    extends Composer<_$AppDatabase, $BudgetsTable> {
  $$BudgetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get limitAmount => $composableBuilder(
    column: $table.limitAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get period => $composableBuilder(
    column: $table.period,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastUpdated => $composableBuilder(
    column: $table.lastUpdated,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BudgetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BudgetsTable> {
  $$BudgetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<double> get limitAmount => $composableBuilder(
    column: $table.limitAmount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get period =>
      $composableBuilder(column: $table.period, builder: (column) => column);

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<DateTime> get lastUpdated => $composableBuilder(
    column: $table.lastUpdated,
    builder: (column) => column,
  );
}

class $$BudgetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BudgetsTable,
          Budget,
          $$BudgetsTableFilterComposer,
          $$BudgetsTableOrderingComposer,
          $$BudgetsTableAnnotationComposer,
          $$BudgetsTableCreateCompanionBuilder,
          $$BudgetsTableUpdateCompanionBuilder,
          (Budget, BaseReferences<_$AppDatabase, $BudgetsTable, Budget>),
          Budget,
          PrefetchHooks Function()
        > {
  $$BudgetsTableTableManager(_$AppDatabase db, $BudgetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BudgetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BudgetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BudgetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> userId = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<double> limitAmount = const Value.absent(),
                Value<String> period = const Value.absent(),
                Value<bool> isDeleted = const Value.absent(),
                Value<DateTime?> lastUpdated = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BudgetsCompanion(
                id: id,
                userId: userId,
                category: category,
                limitAmount: limitAmount,
                period: period,
                isDeleted: isDeleted,
                lastUpdated: lastUpdated,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> userId = const Value.absent(),
                required String category,
                required double limitAmount,
                required String period,
                Value<bool> isDeleted = const Value.absent(),
                Value<DateTime?> lastUpdated = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BudgetsCompanion.insert(
                id: id,
                userId: userId,
                category: category,
                limitAmount: limitAmount,
                period: period,
                isDeleted: isDeleted,
                lastUpdated: lastUpdated,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BudgetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BudgetsTable,
      Budget,
      $$BudgetsTableFilterComposer,
      $$BudgetsTableOrderingComposer,
      $$BudgetsTableAnnotationComposer,
      $$BudgetsTableCreateCompanionBuilder,
      $$BudgetsTableUpdateCompanionBuilder,
      (Budget, BaseReferences<_$AppDatabase, $BudgetsTable, Budget>),
      Budget,
      PrefetchHooks Function()
    >;
typedef $$InstallmentsTableCreateCompanionBuilder =
    InstallmentsCompanion Function({
      required String id,
      Value<String?> userId,
      required String description,
      required double totalAmount,
      required int installmentCount,
      required DateTime startDate,
      Value<String?> category,
      Value<String?> accountId,
      Value<double> downPayment,
      Value<List<Rate>?> schedule,
      Value<bool> isDeleted,
      Value<DateTime?> lastUpdated,
      Value<int> rowid,
    });
typedef $$InstallmentsTableUpdateCompanionBuilder =
    InstallmentsCompanion Function({
      Value<String> id,
      Value<String?> userId,
      Value<String> description,
      Value<double> totalAmount,
      Value<int> installmentCount,
      Value<DateTime> startDate,
      Value<String?> category,
      Value<String?> accountId,
      Value<double> downPayment,
      Value<List<Rate>?> schedule,
      Value<bool> isDeleted,
      Value<DateTime?> lastUpdated,
      Value<int> rowid,
    });

class $$InstallmentsTableFilterComposer
    extends Composer<_$AppDatabase, $InstallmentsTable> {
  $$InstallmentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalAmount => $composableBuilder(
    column: $table.totalAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get installmentCount => $composableBuilder(
    column: $table.installmentCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get downPayment => $composableBuilder(
    column: $table.downPayment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<Rate>?, List<Rate>, String>
  get schedule => $composableBuilder(
    column: $table.schedule,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastUpdated => $composableBuilder(
    column: $table.lastUpdated,
    builder: (column) => ColumnFilters(column),
  );
}

class $$InstallmentsTableOrderingComposer
    extends Composer<_$AppDatabase, $InstallmentsTable> {
  $$InstallmentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalAmount => $composableBuilder(
    column: $table.totalAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get installmentCount => $composableBuilder(
    column: $table.installmentCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get downPayment => $composableBuilder(
    column: $table.downPayment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get schedule => $composableBuilder(
    column: $table.schedule,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastUpdated => $composableBuilder(
    column: $table.lastUpdated,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$InstallmentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $InstallmentsTable> {
  $$InstallmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<double> get totalAmount => $composableBuilder(
    column: $table.totalAmount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get installmentCount => $composableBuilder(
    column: $table.installmentCount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<double> get downPayment => $composableBuilder(
    column: $table.downPayment,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<List<Rate>?, String> get schedule =>
      $composableBuilder(column: $table.schedule, builder: (column) => column);

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<DateTime> get lastUpdated => $composableBuilder(
    column: $table.lastUpdated,
    builder: (column) => column,
  );
}

class $$InstallmentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InstallmentsTable,
          Installment,
          $$InstallmentsTableFilterComposer,
          $$InstallmentsTableOrderingComposer,
          $$InstallmentsTableAnnotationComposer,
          $$InstallmentsTableCreateCompanionBuilder,
          $$InstallmentsTableUpdateCompanionBuilder,
          (
            Installment,
            BaseReferences<_$AppDatabase, $InstallmentsTable, Installment>,
          ),
          Installment,
          PrefetchHooks Function()
        > {
  $$InstallmentsTableTableManager(_$AppDatabase db, $InstallmentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InstallmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InstallmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InstallmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> userId = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<double> totalAmount = const Value.absent(),
                Value<int> installmentCount = const Value.absent(),
                Value<DateTime> startDate = const Value.absent(),
                Value<String?> category = const Value.absent(),
                Value<String?> accountId = const Value.absent(),
                Value<double> downPayment = const Value.absent(),
                Value<List<Rate>?> schedule = const Value.absent(),
                Value<bool> isDeleted = const Value.absent(),
                Value<DateTime?> lastUpdated = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InstallmentsCompanion(
                id: id,
                userId: userId,
                description: description,
                totalAmount: totalAmount,
                installmentCount: installmentCount,
                startDate: startDate,
                category: category,
                accountId: accountId,
                downPayment: downPayment,
                schedule: schedule,
                isDeleted: isDeleted,
                lastUpdated: lastUpdated,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> userId = const Value.absent(),
                required String description,
                required double totalAmount,
                required int installmentCount,
                required DateTime startDate,
                Value<String?> category = const Value.absent(),
                Value<String?> accountId = const Value.absent(),
                Value<double> downPayment = const Value.absent(),
                Value<List<Rate>?> schedule = const Value.absent(),
                Value<bool> isDeleted = const Value.absent(),
                Value<DateTime?> lastUpdated = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InstallmentsCompanion.insert(
                id: id,
                userId: userId,
                description: description,
                totalAmount: totalAmount,
                installmentCount: installmentCount,
                startDate: startDate,
                category: category,
                accountId: accountId,
                downPayment: downPayment,
                schedule: schedule,
                isDeleted: isDeleted,
                lastUpdated: lastUpdated,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$InstallmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InstallmentsTable,
      Installment,
      $$InstallmentsTableFilterComposer,
      $$InstallmentsTableOrderingComposer,
      $$InstallmentsTableAnnotationComposer,
      $$InstallmentsTableCreateCompanionBuilder,
      $$InstallmentsTableUpdateCompanionBuilder,
      (
        Installment,
        BaseReferences<_$AppDatabase, $InstallmentsTable, Installment>,
      ),
      Installment,
      PrefetchHooks Function()
    >;
typedef $$PivaProfilesTableCreateCompanionBuilder =
    PivaProfilesCompanion Function({
      required String id,
      Value<String?> userId,
      Value<String> atecoCode,
      Value<double> coefficient,
      Value<int> startYear,
      Value<bool> startupRate,
      Value<String> fundType,
      Value<String> fundName,
      Value<double> subjectiveRate,
      Value<double> integrativeRate,
      Value<double> minSubjective,
      Value<double> minIntegrative,
      Value<bool> inpsReduction,
      Value<List<String>?> incomeCategories,
      Value<Map<String, double?>?> declaredIncome,
      Value<int> fundYear,
      Value<bool> under35,
      Value<bool> isDeleted,
      Value<DateTime?> lastUpdated,
      Value<int> rowid,
    });
typedef $$PivaProfilesTableUpdateCompanionBuilder =
    PivaProfilesCompanion Function({
      Value<String> id,
      Value<String?> userId,
      Value<String> atecoCode,
      Value<double> coefficient,
      Value<int> startYear,
      Value<bool> startupRate,
      Value<String> fundType,
      Value<String> fundName,
      Value<double> subjectiveRate,
      Value<double> integrativeRate,
      Value<double> minSubjective,
      Value<double> minIntegrative,
      Value<bool> inpsReduction,
      Value<List<String>?> incomeCategories,
      Value<Map<String, double?>?> declaredIncome,
      Value<int> fundYear,
      Value<bool> under35,
      Value<bool> isDeleted,
      Value<DateTime?> lastUpdated,
      Value<int> rowid,
    });

class $$PivaProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $PivaProfilesTable> {
  $$PivaProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get atecoCode => $composableBuilder(
    column: $table.atecoCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get coefficient => $composableBuilder(
    column: $table.coefficient,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startYear => $composableBuilder(
    column: $table.startYear,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get startupRate => $composableBuilder(
    column: $table.startupRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fundType => $composableBuilder(
    column: $table.fundType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fundName => $composableBuilder(
    column: $table.fundName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get subjectiveRate => $composableBuilder(
    column: $table.subjectiveRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get integrativeRate => $composableBuilder(
    column: $table.integrativeRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get minSubjective => $composableBuilder(
    column: $table.minSubjective,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get minIntegrative => $composableBuilder(
    column: $table.minIntegrative,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get inpsReduction => $composableBuilder(
    column: $table.inpsReduction,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>?, List<String>, String>
  get incomeCategories => $composableBuilder(
    column: $table.incomeCategories,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<
    Map<String, double?>?,
    Map<String, double>?,
    String
  >
  get declaredIncome => $composableBuilder(
    column: $table.declaredIncome,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get fundYear => $composableBuilder(
    column: $table.fundYear,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get under35 => $composableBuilder(
    column: $table.under35,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastUpdated => $composableBuilder(
    column: $table.lastUpdated,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PivaProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $PivaProfilesTable> {
  $$PivaProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get atecoCode => $composableBuilder(
    column: $table.atecoCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get coefficient => $composableBuilder(
    column: $table.coefficient,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startYear => $composableBuilder(
    column: $table.startYear,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get startupRate => $composableBuilder(
    column: $table.startupRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fundType => $composableBuilder(
    column: $table.fundType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fundName => $composableBuilder(
    column: $table.fundName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get subjectiveRate => $composableBuilder(
    column: $table.subjectiveRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get integrativeRate => $composableBuilder(
    column: $table.integrativeRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get minSubjective => $composableBuilder(
    column: $table.minSubjective,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get minIntegrative => $composableBuilder(
    column: $table.minIntegrative,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get inpsReduction => $composableBuilder(
    column: $table.inpsReduction,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get incomeCategories => $composableBuilder(
    column: $table.incomeCategories,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get declaredIncome => $composableBuilder(
    column: $table.declaredIncome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fundYear => $composableBuilder(
    column: $table.fundYear,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get under35 => $composableBuilder(
    column: $table.under35,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastUpdated => $composableBuilder(
    column: $table.lastUpdated,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PivaProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PivaProfilesTable> {
  $$PivaProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get atecoCode =>
      $composableBuilder(column: $table.atecoCode, builder: (column) => column);

  GeneratedColumn<double> get coefficient => $composableBuilder(
    column: $table.coefficient,
    builder: (column) => column,
  );

  GeneratedColumn<int> get startYear =>
      $composableBuilder(column: $table.startYear, builder: (column) => column);

  GeneratedColumn<bool> get startupRate => $composableBuilder(
    column: $table.startupRate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fundType =>
      $composableBuilder(column: $table.fundType, builder: (column) => column);

  GeneratedColumn<String> get fundName =>
      $composableBuilder(column: $table.fundName, builder: (column) => column);

  GeneratedColumn<double> get subjectiveRate => $composableBuilder(
    column: $table.subjectiveRate,
    builder: (column) => column,
  );

  GeneratedColumn<double> get integrativeRate => $composableBuilder(
    column: $table.integrativeRate,
    builder: (column) => column,
  );

  GeneratedColumn<double> get minSubjective => $composableBuilder(
    column: $table.minSubjective,
    builder: (column) => column,
  );

  GeneratedColumn<double> get minIntegrative => $composableBuilder(
    column: $table.minIntegrative,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get inpsReduction => $composableBuilder(
    column: $table.inpsReduction,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<List<String>?, String>
  get incomeCategories => $composableBuilder(
    column: $table.incomeCategories,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Map<String, double?>?, String>
  get declaredIncome => $composableBuilder(
    column: $table.declaredIncome,
    builder: (column) => column,
  );

  GeneratedColumn<int> get fundYear =>
      $composableBuilder(column: $table.fundYear, builder: (column) => column);

  GeneratedColumn<bool> get under35 =>
      $composableBuilder(column: $table.under35, builder: (column) => column);

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<DateTime> get lastUpdated => $composableBuilder(
    column: $table.lastUpdated,
    builder: (column) => column,
  );
}

class $$PivaProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PivaProfilesTable,
          PivaProfile,
          $$PivaProfilesTableFilterComposer,
          $$PivaProfilesTableOrderingComposer,
          $$PivaProfilesTableAnnotationComposer,
          $$PivaProfilesTableCreateCompanionBuilder,
          $$PivaProfilesTableUpdateCompanionBuilder,
          (
            PivaProfile,
            BaseReferences<_$AppDatabase, $PivaProfilesTable, PivaProfile>,
          ),
          PivaProfile,
          PrefetchHooks Function()
        > {
  $$PivaProfilesTableTableManager(_$AppDatabase db, $PivaProfilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PivaProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PivaProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PivaProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> userId = const Value.absent(),
                Value<String> atecoCode = const Value.absent(),
                Value<double> coefficient = const Value.absent(),
                Value<int> startYear = const Value.absent(),
                Value<bool> startupRate = const Value.absent(),
                Value<String> fundType = const Value.absent(),
                Value<String> fundName = const Value.absent(),
                Value<double> subjectiveRate = const Value.absent(),
                Value<double> integrativeRate = const Value.absent(),
                Value<double> minSubjective = const Value.absent(),
                Value<double> minIntegrative = const Value.absent(),
                Value<bool> inpsReduction = const Value.absent(),
                Value<List<String>?> incomeCategories = const Value.absent(),
                Value<Map<String, double?>?> declaredIncome =
                    const Value.absent(),
                Value<int> fundYear = const Value.absent(),
                Value<bool> under35 = const Value.absent(),
                Value<bool> isDeleted = const Value.absent(),
                Value<DateTime?> lastUpdated = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PivaProfilesCompanion(
                id: id,
                userId: userId,
                atecoCode: atecoCode,
                coefficient: coefficient,
                startYear: startYear,
                startupRate: startupRate,
                fundType: fundType,
                fundName: fundName,
                subjectiveRate: subjectiveRate,
                integrativeRate: integrativeRate,
                minSubjective: minSubjective,
                minIntegrative: minIntegrative,
                inpsReduction: inpsReduction,
                incomeCategories: incomeCategories,
                declaredIncome: declaredIncome,
                fundYear: fundYear,
                under35: under35,
                isDeleted: isDeleted,
                lastUpdated: lastUpdated,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> userId = const Value.absent(),
                Value<String> atecoCode = const Value.absent(),
                Value<double> coefficient = const Value.absent(),
                Value<int> startYear = const Value.absent(),
                Value<bool> startupRate = const Value.absent(),
                Value<String> fundType = const Value.absent(),
                Value<String> fundName = const Value.absent(),
                Value<double> subjectiveRate = const Value.absent(),
                Value<double> integrativeRate = const Value.absent(),
                Value<double> minSubjective = const Value.absent(),
                Value<double> minIntegrative = const Value.absent(),
                Value<bool> inpsReduction = const Value.absent(),
                Value<List<String>?> incomeCategories = const Value.absent(),
                Value<Map<String, double?>?> declaredIncome =
                    const Value.absent(),
                Value<int> fundYear = const Value.absent(),
                Value<bool> under35 = const Value.absent(),
                Value<bool> isDeleted = const Value.absent(),
                Value<DateTime?> lastUpdated = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PivaProfilesCompanion.insert(
                id: id,
                userId: userId,
                atecoCode: atecoCode,
                coefficient: coefficient,
                startYear: startYear,
                startupRate: startupRate,
                fundType: fundType,
                fundName: fundName,
                subjectiveRate: subjectiveRate,
                integrativeRate: integrativeRate,
                minSubjective: minSubjective,
                minIntegrative: minIntegrative,
                inpsReduction: inpsReduction,
                incomeCategories: incomeCategories,
                declaredIncome: declaredIncome,
                fundYear: fundYear,
                under35: under35,
                isDeleted: isDeleted,
                lastUpdated: lastUpdated,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PivaProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PivaProfilesTable,
      PivaProfile,
      $$PivaProfilesTableFilterComposer,
      $$PivaProfilesTableOrderingComposer,
      $$PivaProfilesTableAnnotationComposer,
      $$PivaProfilesTableCreateCompanionBuilder,
      $$PivaProfilesTableUpdateCompanionBuilder,
      (
        PivaProfile,
        BaseReferences<_$AppDatabase, $PivaProfilesTable, PivaProfile>,
      ),
      PivaProfile,
      PrefetchHooks Function()
    >;
typedef $$PivaPaymentsTableCreateCompanionBuilder =
    PivaPaymentsCompanion Function({
      required String id,
      Value<String?> userId,
      Value<String> key,
      Value<String> kind,
      Value<String> label,
      Value<DateTime?> dueDate,
      Value<double> amount,
      Value<DateTime?> paidDate,
      Value<String> note,
      Value<bool> isDeleted,
      Value<DateTime?> lastUpdated,
      Value<int> rowid,
    });
typedef $$PivaPaymentsTableUpdateCompanionBuilder =
    PivaPaymentsCompanion Function({
      Value<String> id,
      Value<String?> userId,
      Value<String> key,
      Value<String> kind,
      Value<String> label,
      Value<DateTime?> dueDate,
      Value<double> amount,
      Value<DateTime?> paidDate,
      Value<String> note,
      Value<bool> isDeleted,
      Value<DateTime?> lastUpdated,
      Value<int> rowid,
    });

class $$PivaPaymentsTableFilterComposer
    extends Composer<_$AppDatabase, $PivaPaymentsTable> {
  $$PivaPaymentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get paidDate => $composableBuilder(
    column: $table.paidDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastUpdated => $composableBuilder(
    column: $table.lastUpdated,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PivaPaymentsTableOrderingComposer
    extends Composer<_$AppDatabase, $PivaPaymentsTable> {
  $$PivaPaymentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get paidDate => $composableBuilder(
    column: $table.paidDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastUpdated => $composableBuilder(
    column: $table.lastUpdated,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PivaPaymentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PivaPaymentsTable> {
  $$PivaPaymentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<DateTime> get dueDate =>
      $composableBuilder(column: $table.dueDate, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<DateTime> get paidDate =>
      $composableBuilder(column: $table.paidDate, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<DateTime> get lastUpdated => $composableBuilder(
    column: $table.lastUpdated,
    builder: (column) => column,
  );
}

class $$PivaPaymentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PivaPaymentsTable,
          PivaPayment,
          $$PivaPaymentsTableFilterComposer,
          $$PivaPaymentsTableOrderingComposer,
          $$PivaPaymentsTableAnnotationComposer,
          $$PivaPaymentsTableCreateCompanionBuilder,
          $$PivaPaymentsTableUpdateCompanionBuilder,
          (
            PivaPayment,
            BaseReferences<_$AppDatabase, $PivaPaymentsTable, PivaPayment>,
          ),
          PivaPayment,
          PrefetchHooks Function()
        > {
  $$PivaPaymentsTableTableManager(_$AppDatabase db, $PivaPaymentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PivaPaymentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PivaPaymentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PivaPaymentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> userId = const Value.absent(),
                Value<String> key = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<DateTime?> dueDate = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<DateTime?> paidDate = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<bool> isDeleted = const Value.absent(),
                Value<DateTime?> lastUpdated = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PivaPaymentsCompanion(
                id: id,
                userId: userId,
                key: key,
                kind: kind,
                label: label,
                dueDate: dueDate,
                amount: amount,
                paidDate: paidDate,
                note: note,
                isDeleted: isDeleted,
                lastUpdated: lastUpdated,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> userId = const Value.absent(),
                Value<String> key = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<DateTime?> dueDate = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<DateTime?> paidDate = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<bool> isDeleted = const Value.absent(),
                Value<DateTime?> lastUpdated = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PivaPaymentsCompanion.insert(
                id: id,
                userId: userId,
                key: key,
                kind: kind,
                label: label,
                dueDate: dueDate,
                amount: amount,
                paidDate: paidDate,
                note: note,
                isDeleted: isDeleted,
                lastUpdated: lastUpdated,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PivaPaymentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PivaPaymentsTable,
      PivaPayment,
      $$PivaPaymentsTableFilterComposer,
      $$PivaPaymentsTableOrderingComposer,
      $$PivaPaymentsTableAnnotationComposer,
      $$PivaPaymentsTableCreateCompanionBuilder,
      $$PivaPaymentsTableUpdateCompanionBuilder,
      (
        PivaPayment,
        BaseReferences<_$AppDatabase, $PivaPaymentsTable, PivaPayment>,
      ),
      PivaPayment,
      PrefetchHooks Function()
    >;
typedef $$PendingTransactionsTableCreateCompanionBuilder =
    PendingTransactionsCompanion Function({
      required String id,
      Value<String?> userId,
      required String gmailMessageId,
      Value<String> source,
      required String emailSubject,
      required DateTime emailReceivedAt,
      required double parsedAmount,
      required String parsedDescription,
      required DateTime parsedDate,
      Value<String> suggestedType,
      Value<String?> suggestedCategory,
      Value<String?> counterparty,
      Value<String> rawSnippet,
      Value<String> status,
      required DateTime createdAt,
      Value<String?> duplicateOfId,
      Value<double?> duplicateScore,
      Value<bool> duplicateDismissed,
      Value<int> rowid,
    });
typedef $$PendingTransactionsTableUpdateCompanionBuilder =
    PendingTransactionsCompanion Function({
      Value<String> id,
      Value<String?> userId,
      Value<String> gmailMessageId,
      Value<String> source,
      Value<String> emailSubject,
      Value<DateTime> emailReceivedAt,
      Value<double> parsedAmount,
      Value<String> parsedDescription,
      Value<DateTime> parsedDate,
      Value<String> suggestedType,
      Value<String?> suggestedCategory,
      Value<String?> counterparty,
      Value<String> rawSnippet,
      Value<String> status,
      Value<DateTime> createdAt,
      Value<String?> duplicateOfId,
      Value<double?> duplicateScore,
      Value<bool> duplicateDismissed,
      Value<int> rowid,
    });

class $$PendingTransactionsTableFilterComposer
    extends Composer<_$AppDatabase, $PendingTransactionsTable> {
  $$PendingTransactionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gmailMessageId => $composableBuilder(
    column: $table.gmailMessageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get emailSubject => $composableBuilder(
    column: $table.emailSubject,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get emailReceivedAt => $composableBuilder(
    column: $table.emailReceivedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get parsedAmount => $composableBuilder(
    column: $table.parsedAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get parsedDescription => $composableBuilder(
    column: $table.parsedDescription,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get parsedDate => $composableBuilder(
    column: $table.parsedDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get suggestedType => $composableBuilder(
    column: $table.suggestedType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get suggestedCategory => $composableBuilder(
    column: $table.suggestedCategory,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get counterparty => $composableBuilder(
    column: $table.counterparty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rawSnippet => $composableBuilder(
    column: $table.rawSnippet,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get duplicateOfId => $composableBuilder(
    column: $table.duplicateOfId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get duplicateScore => $composableBuilder(
    column: $table.duplicateScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get duplicateDismissed => $composableBuilder(
    column: $table.duplicateDismissed,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PendingTransactionsTableOrderingComposer
    extends Composer<_$AppDatabase, $PendingTransactionsTable> {
  $$PendingTransactionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gmailMessageId => $composableBuilder(
    column: $table.gmailMessageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get emailSubject => $composableBuilder(
    column: $table.emailSubject,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get emailReceivedAt => $composableBuilder(
    column: $table.emailReceivedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get parsedAmount => $composableBuilder(
    column: $table.parsedAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parsedDescription => $composableBuilder(
    column: $table.parsedDescription,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get parsedDate => $composableBuilder(
    column: $table.parsedDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get suggestedType => $composableBuilder(
    column: $table.suggestedType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get suggestedCategory => $composableBuilder(
    column: $table.suggestedCategory,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get counterparty => $composableBuilder(
    column: $table.counterparty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rawSnippet => $composableBuilder(
    column: $table.rawSnippet,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get duplicateOfId => $composableBuilder(
    column: $table.duplicateOfId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get duplicateScore => $composableBuilder(
    column: $table.duplicateScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get duplicateDismissed => $composableBuilder(
    column: $table.duplicateDismissed,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PendingTransactionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PendingTransactionsTable> {
  $$PendingTransactionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get gmailMessageId => $composableBuilder(
    column: $table.gmailMessageId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get emailSubject => $composableBuilder(
    column: $table.emailSubject,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get emailReceivedAt => $composableBuilder(
    column: $table.emailReceivedAt,
    builder: (column) => column,
  );

  GeneratedColumn<double> get parsedAmount => $composableBuilder(
    column: $table.parsedAmount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get parsedDescription => $composableBuilder(
    column: $table.parsedDescription,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get parsedDate => $composableBuilder(
    column: $table.parsedDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get suggestedType => $composableBuilder(
    column: $table.suggestedType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get suggestedCategory => $composableBuilder(
    column: $table.suggestedCategory,
    builder: (column) => column,
  );

  GeneratedColumn<String> get counterparty => $composableBuilder(
    column: $table.counterparty,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rawSnippet => $composableBuilder(
    column: $table.rawSnippet,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get duplicateOfId => $composableBuilder(
    column: $table.duplicateOfId,
    builder: (column) => column,
  );

  GeneratedColumn<double> get duplicateScore => $composableBuilder(
    column: $table.duplicateScore,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get duplicateDismissed => $composableBuilder(
    column: $table.duplicateDismissed,
    builder: (column) => column,
  );
}

class $$PendingTransactionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PendingTransactionsTable,
          PendingTransaction,
          $$PendingTransactionsTableFilterComposer,
          $$PendingTransactionsTableOrderingComposer,
          $$PendingTransactionsTableAnnotationComposer,
          $$PendingTransactionsTableCreateCompanionBuilder,
          $$PendingTransactionsTableUpdateCompanionBuilder,
          (
            PendingTransaction,
            BaseReferences<
              _$AppDatabase,
              $PendingTransactionsTable,
              PendingTransaction
            >,
          ),
          PendingTransaction,
          PrefetchHooks Function()
        > {
  $$PendingTransactionsTableTableManager(
    _$AppDatabase db,
    $PendingTransactionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PendingTransactionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PendingTransactionsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PendingTransactionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> userId = const Value.absent(),
                Value<String> gmailMessageId = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> emailSubject = const Value.absent(),
                Value<DateTime> emailReceivedAt = const Value.absent(),
                Value<double> parsedAmount = const Value.absent(),
                Value<String> parsedDescription = const Value.absent(),
                Value<DateTime> parsedDate = const Value.absent(),
                Value<String> suggestedType = const Value.absent(),
                Value<String?> suggestedCategory = const Value.absent(),
                Value<String?> counterparty = const Value.absent(),
                Value<String> rawSnippet = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> duplicateOfId = const Value.absent(),
                Value<double?> duplicateScore = const Value.absent(),
                Value<bool> duplicateDismissed = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PendingTransactionsCompanion(
                id: id,
                userId: userId,
                gmailMessageId: gmailMessageId,
                source: source,
                emailSubject: emailSubject,
                emailReceivedAt: emailReceivedAt,
                parsedAmount: parsedAmount,
                parsedDescription: parsedDescription,
                parsedDate: parsedDate,
                suggestedType: suggestedType,
                suggestedCategory: suggestedCategory,
                counterparty: counterparty,
                rawSnippet: rawSnippet,
                status: status,
                createdAt: createdAt,
                duplicateOfId: duplicateOfId,
                duplicateScore: duplicateScore,
                duplicateDismissed: duplicateDismissed,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> userId = const Value.absent(),
                required String gmailMessageId,
                Value<String> source = const Value.absent(),
                required String emailSubject,
                required DateTime emailReceivedAt,
                required double parsedAmount,
                required String parsedDescription,
                required DateTime parsedDate,
                Value<String> suggestedType = const Value.absent(),
                Value<String?> suggestedCategory = const Value.absent(),
                Value<String?> counterparty = const Value.absent(),
                Value<String> rawSnippet = const Value.absent(),
                Value<String> status = const Value.absent(),
                required DateTime createdAt,
                Value<String?> duplicateOfId = const Value.absent(),
                Value<double?> duplicateScore = const Value.absent(),
                Value<bool> duplicateDismissed = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PendingTransactionsCompanion.insert(
                id: id,
                userId: userId,
                gmailMessageId: gmailMessageId,
                source: source,
                emailSubject: emailSubject,
                emailReceivedAt: emailReceivedAt,
                parsedAmount: parsedAmount,
                parsedDescription: parsedDescription,
                parsedDate: parsedDate,
                suggestedType: suggestedType,
                suggestedCategory: suggestedCategory,
                counterparty: counterparty,
                rawSnippet: rawSnippet,
                status: status,
                createdAt: createdAt,
                duplicateOfId: duplicateOfId,
                duplicateScore: duplicateScore,
                duplicateDismissed: duplicateDismissed,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PendingTransactionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PendingTransactionsTable,
      PendingTransaction,
      $$PendingTransactionsTableFilterComposer,
      $$PendingTransactionsTableOrderingComposer,
      $$PendingTransactionsTableAnnotationComposer,
      $$PendingTransactionsTableCreateCompanionBuilder,
      $$PendingTransactionsTableUpdateCompanionBuilder,
      (
        PendingTransaction,
        BaseReferences<
          _$AppDatabase,
          $PendingTransactionsTable,
          PendingTransaction
        >,
      ),
      PendingTransaction,
      PrefetchHooks Function()
    >;
typedef $$SyncLocksTableCreateCompanionBuilder =
    SyncLocksCompanion Function({
      required String id,
      Value<bool> running,
      Value<DateTime?> acquiredAt,
      Value<int> rowid,
    });
typedef $$SyncLocksTableUpdateCompanionBuilder =
    SyncLocksCompanion Function({
      Value<String> id,
      Value<bool> running,
      Value<DateTime?> acquiredAt,
      Value<int> rowid,
    });

class $$SyncLocksTableFilterComposer
    extends Composer<_$AppDatabase, $SyncLocksTable> {
  $$SyncLocksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get running => $composableBuilder(
    column: $table.running,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get acquiredAt => $composableBuilder(
    column: $table.acquiredAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncLocksTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncLocksTable> {
  $$SyncLocksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get running => $composableBuilder(
    column: $table.running,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get acquiredAt => $composableBuilder(
    column: $table.acquiredAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncLocksTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncLocksTable> {
  $$SyncLocksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get running =>
      $composableBuilder(column: $table.running, builder: (column) => column);

  GeneratedColumn<DateTime> get acquiredAt => $composableBuilder(
    column: $table.acquiredAt,
    builder: (column) => column,
  );
}

class $$SyncLocksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncLocksTable,
          SyncLock,
          $$SyncLocksTableFilterComposer,
          $$SyncLocksTableOrderingComposer,
          $$SyncLocksTableAnnotationComposer,
          $$SyncLocksTableCreateCompanionBuilder,
          $$SyncLocksTableUpdateCompanionBuilder,
          (SyncLock, BaseReferences<_$AppDatabase, $SyncLocksTable, SyncLock>),
          SyncLock,
          PrefetchHooks Function()
        > {
  $$SyncLocksTableTableManager(_$AppDatabase db, $SyncLocksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncLocksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncLocksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncLocksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<bool> running = const Value.absent(),
                Value<DateTime?> acquiredAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncLocksCompanion(
                id: id,
                running: running,
                acquiredAt: acquiredAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<bool> running = const Value.absent(),
                Value<DateTime?> acquiredAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncLocksCompanion.insert(
                id: id,
                running: running,
                acquiredAt: acquiredAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncLocksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncLocksTable,
      SyncLock,
      $$SyncLocksTableFilterComposer,
      $$SyncLocksTableOrderingComposer,
      $$SyncLocksTableAnnotationComposer,
      $$SyncLocksTableCreateCompanionBuilder,
      $$SyncLocksTableUpdateCompanionBuilder,
      (SyncLock, BaseReferences<_$AppDatabase, $SyncLocksTable, SyncLock>),
      SyncLock,
      PrefetchHooks Function()
    >;
typedef $$SyncFailuresTableCreateCompanionBuilder =
    SyncFailuresCompanion Function({
      required String collection,
      required String recordId,
      Value<int> lastUpdatedMs,
      Value<int> attempts,
      Value<String> lastError,
      Value<DateTime?> lastAttemptAt,
      Value<int> rowid,
    });
typedef $$SyncFailuresTableUpdateCompanionBuilder =
    SyncFailuresCompanion Function({
      Value<String> collection,
      Value<String> recordId,
      Value<int> lastUpdatedMs,
      Value<int> attempts,
      Value<String> lastError,
      Value<DateTime?> lastAttemptAt,
      Value<int> rowid,
    });

class $$SyncFailuresTableFilterComposer
    extends Composer<_$AppDatabase, $SyncFailuresTable> {
  $$SyncFailuresTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get collection => $composableBuilder(
    column: $table.collection,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recordId => $composableBuilder(
    column: $table.recordId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastUpdatedMs => $composableBuilder(
    column: $table.lastUpdatedMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastAttemptAt => $composableBuilder(
    column: $table.lastAttemptAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncFailuresTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncFailuresTable> {
  $$SyncFailuresTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get collection => $composableBuilder(
    column: $table.collection,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recordId => $composableBuilder(
    column: $table.recordId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastUpdatedMs => $composableBuilder(
    column: $table.lastUpdatedMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastAttemptAt => $composableBuilder(
    column: $table.lastAttemptAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncFailuresTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncFailuresTable> {
  $$SyncFailuresTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get collection => $composableBuilder(
    column: $table.collection,
    builder: (column) => column,
  );

  GeneratedColumn<String> get recordId =>
      $composableBuilder(column: $table.recordId, builder: (column) => column);

  GeneratedColumn<int> get lastUpdatedMs => $composableBuilder(
    column: $table.lastUpdatedMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<DateTime> get lastAttemptAt => $composableBuilder(
    column: $table.lastAttemptAt,
    builder: (column) => column,
  );
}

class $$SyncFailuresTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncFailuresTable,
          SyncFailure,
          $$SyncFailuresTableFilterComposer,
          $$SyncFailuresTableOrderingComposer,
          $$SyncFailuresTableAnnotationComposer,
          $$SyncFailuresTableCreateCompanionBuilder,
          $$SyncFailuresTableUpdateCompanionBuilder,
          (
            SyncFailure,
            BaseReferences<_$AppDatabase, $SyncFailuresTable, SyncFailure>,
          ),
          SyncFailure,
          PrefetchHooks Function()
        > {
  $$SyncFailuresTableTableManager(_$AppDatabase db, $SyncFailuresTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncFailuresTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncFailuresTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncFailuresTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> collection = const Value.absent(),
                Value<String> recordId = const Value.absent(),
                Value<int> lastUpdatedMs = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String> lastError = const Value.absent(),
                Value<DateTime?> lastAttemptAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncFailuresCompanion(
                collection: collection,
                recordId: recordId,
                lastUpdatedMs: lastUpdatedMs,
                attempts: attempts,
                lastError: lastError,
                lastAttemptAt: lastAttemptAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String collection,
                required String recordId,
                Value<int> lastUpdatedMs = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String> lastError = const Value.absent(),
                Value<DateTime?> lastAttemptAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncFailuresCompanion.insert(
                collection: collection,
                recordId: recordId,
                lastUpdatedMs: lastUpdatedMs,
                attempts: attempts,
                lastError: lastError,
                lastAttemptAt: lastAttemptAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncFailuresTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncFailuresTable,
      SyncFailure,
      $$SyncFailuresTableFilterComposer,
      $$SyncFailuresTableOrderingComposer,
      $$SyncFailuresTableAnnotationComposer,
      $$SyncFailuresTableCreateCompanionBuilder,
      $$SyncFailuresTableUpdateCompanionBuilder,
      (
        SyncFailure,
        BaseReferences<_$AppDatabase, $SyncFailuresTable, SyncFailure>,
      ),
      SyncFailure,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db, _db.categories);
  $$TagsTableTableManager get tags => $$TagsTableTableManager(_db, _db.tags);
  $$AccountsTableTableManager get accounts =>
      $$AccountsTableTableManager(_db, _db.accounts);
  $$TransactionsTableTableManager get transactions =>
      $$TransactionsTableTableManager(_db, _db.transactions);
  $$BudgetsTableTableManager get budgets =>
      $$BudgetsTableTableManager(_db, _db.budgets);
  $$InstallmentsTableTableManager get installments =>
      $$InstallmentsTableTableManager(_db, _db.installments);
  $$PivaProfilesTableTableManager get pivaProfiles =>
      $$PivaProfilesTableTableManager(_db, _db.pivaProfiles);
  $$PivaPaymentsTableTableManager get pivaPayments =>
      $$PivaPaymentsTableTableManager(_db, _db.pivaPayments);
  $$PendingTransactionsTableTableManager get pendingTransactions =>
      $$PendingTransactionsTableTableManager(_db, _db.pendingTransactions);
  $$SyncLocksTableTableManager get syncLocks =>
      $$SyncLocksTableTableManager(_db, _db.syncLocks);
  $$SyncFailuresTableTableManager get syncFailures =>
      $$SyncFailuresTableTableManager(_db, _db.syncFailures);
}
