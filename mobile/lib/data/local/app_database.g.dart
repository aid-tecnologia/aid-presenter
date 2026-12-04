// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $MediaAssetEntriesTable extends MediaAssetEntries
    with TableInfo<$MediaAssetEntriesTable, MediaAssetEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MediaAssetEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  @override
  late final GeneratedColumnWithTypeConverter<domain.MediaType, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<domain.MediaType>($MediaAssetEntriesTable.$convertertype);
  static const VerificationMeta _localPathMeta = const VerificationMeta(
    'localPath',
  );
  @override
  late final GeneratedColumn<String> localPath = GeneratedColumn<String>(
    'local_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fileSizeMeta = const VerificationMeta(
    'fileSize',
  );
  @override
  late final GeneratedColumn<int> fileSize = GeneratedColumn<int>(
    'file_size',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _checksumMeta = const VerificationMeta(
    'checksum',
  );
  @override
  late final GeneratedColumn<String> checksum = GeneratedColumn<String>(
    'checksum',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pageCountMeta = const VerificationMeta(
    'pageCount',
  );
  @override
  late final GeneratedColumn<int> pageCount = GeneratedColumn<int>(
    'page_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _thumbnailPathMeta = const VerificationMeta(
    'thumbnailPath',
  );
  @override
  late final GeneratedColumn<String> thumbnailPath = GeneratedColumn<String>(
    'thumbnail_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    type,
    localPath,
    fileSize,
    checksum,
    pageCount,
    thumbnailPath,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'media_asset_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<MediaAssetEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('local_path')) {
      context.handle(
        _localPathMeta,
        localPath.isAcceptableOrUnknown(data['local_path']!, _localPathMeta),
      );
    } else if (isInserting) {
      context.missing(_localPathMeta);
    }
    if (data.containsKey('file_size')) {
      context.handle(
        _fileSizeMeta,
        fileSize.isAcceptableOrUnknown(data['file_size']!, _fileSizeMeta),
      );
    } else if (isInserting) {
      context.missing(_fileSizeMeta);
    }
    if (data.containsKey('checksum')) {
      context.handle(
        _checksumMeta,
        checksum.isAcceptableOrUnknown(data['checksum']!, _checksumMeta),
      );
    } else if (isInserting) {
      context.missing(_checksumMeta);
    }
    if (data.containsKey('page_count')) {
      context.handle(
        _pageCountMeta,
        pageCount.isAcceptableOrUnknown(data['page_count']!, _pageCountMeta),
      );
    } else if (isInserting) {
      context.missing(_pageCountMeta);
    }
    if (data.containsKey('thumbnail_path')) {
      context.handle(
        _thumbnailPathMeta,
        thumbnailPath.isAcceptableOrUnknown(
          data['thumbnail_path']!,
          _thumbnailPathMeta,
        ),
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MediaAssetEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MediaAssetEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      type: $MediaAssetEntriesTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      localPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_path'],
      )!,
      fileSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}file_size'],
      )!,
      checksum: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}checksum'],
      )!,
      pageCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page_count'],
      )!,
      thumbnailPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}thumbnail_path'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $MediaAssetEntriesTable createAlias(String alias) {
    return $MediaAssetEntriesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<domain.MediaType, String, String> $convertertype =
      const EnumNameConverter<domain.MediaType>(domain.MediaType.values);
}

class MediaAssetEntry extends DataClass implements Insertable<MediaAssetEntry> {
  final String id;
  final String name;
  final domain.MediaType type;
  final String localPath;
  final int fileSize;
  final String checksum;
  final int pageCount;
  final String? thumbnailPath;
  final DateTime createdAt;
  const MediaAssetEntry({
    required this.id,
    required this.name,
    required this.type,
    required this.localPath,
    required this.fileSize,
    required this.checksum,
    required this.pageCount,
    this.thumbnailPath,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    {
      map['type'] = Variable<String>(
        $MediaAssetEntriesTable.$convertertype.toSql(type),
      );
    }
    map['local_path'] = Variable<String>(localPath);
    map['file_size'] = Variable<int>(fileSize);
    map['checksum'] = Variable<String>(checksum);
    map['page_count'] = Variable<int>(pageCount);
    if (!nullToAbsent || thumbnailPath != null) {
      map['thumbnail_path'] = Variable<String>(thumbnailPath);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  MediaAssetEntriesCompanion toCompanion(bool nullToAbsent) {
    return MediaAssetEntriesCompanion(
      id: Value(id),
      name: Value(name),
      type: Value(type),
      localPath: Value(localPath),
      fileSize: Value(fileSize),
      checksum: Value(checksum),
      pageCount: Value(pageCount),
      thumbnailPath: thumbnailPath == null && nullToAbsent
          ? const Value.absent()
          : Value(thumbnailPath),
      createdAt: Value(createdAt),
    );
  }

  factory MediaAssetEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MediaAssetEntry(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      type: $MediaAssetEntriesTable.$convertertype.fromJson(
        serializer.fromJson<String>(json['type']),
      ),
      localPath: serializer.fromJson<String>(json['localPath']),
      fileSize: serializer.fromJson<int>(json['fileSize']),
      checksum: serializer.fromJson<String>(json['checksum']),
      pageCount: serializer.fromJson<int>(json['pageCount']),
      thumbnailPath: serializer.fromJson<String?>(json['thumbnailPath']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'type': serializer.toJson<String>(
        $MediaAssetEntriesTable.$convertertype.toJson(type),
      ),
      'localPath': serializer.toJson<String>(localPath),
      'fileSize': serializer.toJson<int>(fileSize),
      'checksum': serializer.toJson<String>(checksum),
      'pageCount': serializer.toJson<int>(pageCount),
      'thumbnailPath': serializer.toJson<String?>(thumbnailPath),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  MediaAssetEntry copyWith({
    String? id,
    String? name,
    domain.MediaType? type,
    String? localPath,
    int? fileSize,
    String? checksum,
    int? pageCount,
    Value<String?> thumbnailPath = const Value.absent(),
    DateTime? createdAt,
  }) => MediaAssetEntry(
    id: id ?? this.id,
    name: name ?? this.name,
    type: type ?? this.type,
    localPath: localPath ?? this.localPath,
    fileSize: fileSize ?? this.fileSize,
    checksum: checksum ?? this.checksum,
    pageCount: pageCount ?? this.pageCount,
    thumbnailPath: thumbnailPath.present
        ? thumbnailPath.value
        : this.thumbnailPath,
    createdAt: createdAt ?? this.createdAt,
  );
  MediaAssetEntry copyWithCompanion(MediaAssetEntriesCompanion data) {
    return MediaAssetEntry(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      type: data.type.present ? data.type.value : this.type,
      localPath: data.localPath.present ? data.localPath.value : this.localPath,
      fileSize: data.fileSize.present ? data.fileSize.value : this.fileSize,
      checksum: data.checksum.present ? data.checksum.value : this.checksum,
      pageCount: data.pageCount.present ? data.pageCount.value : this.pageCount,
      thumbnailPath: data.thumbnailPath.present
          ? data.thumbnailPath.value
          : this.thumbnailPath,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MediaAssetEntry(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('localPath: $localPath, ')
          ..write('fileSize: $fileSize, ')
          ..write('checksum: $checksum, ')
          ..write('pageCount: $pageCount, ')
          ..write('thumbnailPath: $thumbnailPath, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    type,
    localPath,
    fileSize,
    checksum,
    pageCount,
    thumbnailPath,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MediaAssetEntry &&
          other.id == this.id &&
          other.name == this.name &&
          other.type == this.type &&
          other.localPath == this.localPath &&
          other.fileSize == this.fileSize &&
          other.checksum == this.checksum &&
          other.pageCount == this.pageCount &&
          other.thumbnailPath == this.thumbnailPath &&
          other.createdAt == this.createdAt);
}

class MediaAssetEntriesCompanion extends UpdateCompanion<MediaAssetEntry> {
  final Value<String> id;
  final Value<String> name;
  final Value<domain.MediaType> type;
  final Value<String> localPath;
  final Value<int> fileSize;
  final Value<String> checksum;
  final Value<int> pageCount;
  final Value<String?> thumbnailPath;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const MediaAssetEntriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.type = const Value.absent(),
    this.localPath = const Value.absent(),
    this.fileSize = const Value.absent(),
    this.checksum = const Value.absent(),
    this.pageCount = const Value.absent(),
    this.thumbnailPath = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MediaAssetEntriesCompanion.insert({
    required String id,
    required String name,
    required domain.MediaType type,
    required String localPath,
    required int fileSize,
    required String checksum,
    required int pageCount,
    this.thumbnailPath = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       type = Value(type),
       localPath = Value(localPath),
       fileSize = Value(fileSize),
       checksum = Value(checksum),
       pageCount = Value(pageCount),
       createdAt = Value(createdAt);
  static Insertable<MediaAssetEntry> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? type,
    Expression<String>? localPath,
    Expression<int>? fileSize,
    Expression<String>? checksum,
    Expression<int>? pageCount,
    Expression<String>? thumbnailPath,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (type != null) 'type': type,
      if (localPath != null) 'local_path': localPath,
      if (fileSize != null) 'file_size': fileSize,
      if (checksum != null) 'checksum': checksum,
      if (pageCount != null) 'page_count': pageCount,
      if (thumbnailPath != null) 'thumbnail_path': thumbnailPath,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MediaAssetEntriesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<domain.MediaType>? type,
    Value<String>? localPath,
    Value<int>? fileSize,
    Value<String>? checksum,
    Value<int>? pageCount,
    Value<String?>? thumbnailPath,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return MediaAssetEntriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      localPath: localPath ?? this.localPath,
      fileSize: fileSize ?? this.fileSize,
      checksum: checksum ?? this.checksum,
      pageCount: pageCount ?? this.pageCount,
      thumbnailPath: thumbnailPath ?? this.thumbnailPath,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(
        $MediaAssetEntriesTable.$convertertype.toSql(type.value),
      );
    }
    if (localPath.present) {
      map['local_path'] = Variable<String>(localPath.value);
    }
    if (fileSize.present) {
      map['file_size'] = Variable<int>(fileSize.value);
    }
    if (checksum.present) {
      map['checksum'] = Variable<String>(checksum.value);
    }
    if (pageCount.present) {
      map['page_count'] = Variable<int>(pageCount.value);
    }
    if (thumbnailPath.present) {
      map['thumbnail_path'] = Variable<String>(thumbnailPath.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MediaAssetEntriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('localPath: $localPath, ')
          ..write('fileSize: $fileSize, ')
          ..write('checksum: $checksum, ')
          ..write('pageCount: $pageCount, ')
          ..write('thumbnailPath: $thumbnailPath, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PresentationEntriesTable extends PresentationEntries
    with TableInfo<$PresentationEntriesTable, PresentationEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PresentationEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastSlideIndexMeta = const VerificationMeta(
    'lastSlideIndex',
  );
  @override
  late final GeneratedColumn<int> lastSlideIndex = GeneratedColumn<int>(
    'last_slide_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    createdAt,
    updatedAt,
    lastSlideIndex,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'presentation_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<PresentationEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('last_slide_index')) {
      context.handle(
        _lastSlideIndexMeta,
        lastSlideIndex.isAcceptableOrUnknown(
          data['last_slide_index']!,
          _lastSlideIndexMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PresentationEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PresentationEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      lastSlideIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_slide_index'],
      )!,
    );
  }

  @override
  $PresentationEntriesTable createAlias(String alias) {
    return $PresentationEntriesTable(attachedDatabase, alias);
  }
}

class PresentationEntry extends DataClass
    implements Insertable<PresentationEntry> {
  final String id;
  final String name;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int lastSlideIndex;
  const PresentationEntry({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
    required this.lastSlideIndex,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['last_slide_index'] = Variable<int>(lastSlideIndex);
    return map;
  }

  PresentationEntriesCompanion toCompanion(bool nullToAbsent) {
    return PresentationEntriesCompanion(
      id: Value(id),
      name: Value(name),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      lastSlideIndex: Value(lastSlideIndex),
    );
  }

  factory PresentationEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PresentationEntry(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      lastSlideIndex: serializer.fromJson<int>(json['lastSlideIndex']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'lastSlideIndex': serializer.toJson<int>(lastSlideIndex),
    };
  }

  PresentationEntry copyWith({
    String? id,
    String? name,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? lastSlideIndex,
  }) => PresentationEntry(
    id: id ?? this.id,
    name: name ?? this.name,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    lastSlideIndex: lastSlideIndex ?? this.lastSlideIndex,
  );
  PresentationEntry copyWithCompanion(PresentationEntriesCompanion data) {
    return PresentationEntry(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      lastSlideIndex: data.lastSlideIndex.present
          ? data.lastSlideIndex.value
          : this.lastSlideIndex,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PresentationEntry(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('lastSlideIndex: $lastSlideIndex')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, createdAt, updatedAt, lastSlideIndex);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PresentationEntry &&
          other.id == this.id &&
          other.name == this.name &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.lastSlideIndex == this.lastSlideIndex);
}

class PresentationEntriesCompanion extends UpdateCompanion<PresentationEntry> {
  final Value<String> id;
  final Value<String> name;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> lastSlideIndex;
  final Value<int> rowid;
  const PresentationEntriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.lastSlideIndex = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PresentationEntriesCompanion.insert({
    required String id,
    required String name,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.lastSlideIndex = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<PresentationEntry> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? lastSlideIndex,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (lastSlideIndex != null) 'last_slide_index': lastSlideIndex,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PresentationEntriesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? lastSlideIndex,
    Value<int>? rowid,
  }) {
    return PresentationEntriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastSlideIndex: lastSlideIndex ?? this.lastSlideIndex,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (lastSlideIndex.present) {
      map['last_slide_index'] = Variable<int>(lastSlideIndex.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PresentationEntriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('lastSlideIndex: $lastSlideIndex, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PresentationItemEntriesTable extends PresentationItemEntries
    with TableInfo<$PresentationItemEntriesTable, PresentationItemEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PresentationItemEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _presentationIdMeta = const VerificationMeta(
    'presentationId',
  );
  @override
  late final GeneratedColumn<String> presentationId = GeneratedColumn<String>(
    'presentation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mediaAssetIdMeta = const VerificationMeta(
    'mediaAssetId',
  );
  @override
  late final GeneratedColumn<String> mediaAssetId = GeneratedColumn<String>(
    'media_asset_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pageStartMeta = const VerificationMeta(
    'pageStart',
  );
  @override
  late final GeneratedColumn<int> pageStart = GeneratedColumn<int>(
    'page_start',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pageEndMeta = const VerificationMeta(
    'pageEnd',
  );
  @override
  late final GeneratedColumn<int> pageEnd = GeneratedColumn<int>(
    'page_end',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    presentationId,
    mediaAssetId,
    position,
    pageStart,
    pageEnd,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'presentation_item_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<PresentationItemEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('presentation_id')) {
      context.handle(
        _presentationIdMeta,
        presentationId.isAcceptableOrUnknown(
          data['presentation_id']!,
          _presentationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_presentationIdMeta);
    }
    if (data.containsKey('media_asset_id')) {
      context.handle(
        _mediaAssetIdMeta,
        mediaAssetId.isAcceptableOrUnknown(
          data['media_asset_id']!,
          _mediaAssetIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_mediaAssetIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('page_start')) {
      context.handle(
        _pageStartMeta,
        pageStart.isAcceptableOrUnknown(data['page_start']!, _pageStartMeta),
      );
    } else if (isInserting) {
      context.missing(_pageStartMeta);
    }
    if (data.containsKey('page_end')) {
      context.handle(
        _pageEndMeta,
        pageEnd.isAcceptableOrUnknown(data['page_end']!, _pageEndMeta),
      );
    } else if (isInserting) {
      context.missing(_pageEndMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PresentationItemEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PresentationItemEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      presentationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}presentation_id'],
      )!,
      mediaAssetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media_asset_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      pageStart: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page_start'],
      )!,
      pageEnd: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page_end'],
      )!,
    );
  }

  @override
  $PresentationItemEntriesTable createAlias(String alias) {
    return $PresentationItemEntriesTable(attachedDatabase, alias);
  }
}

class PresentationItemEntry extends DataClass
    implements Insertable<PresentationItemEntry> {
  final String id;
  final String presentationId;
  final String mediaAssetId;
  final int position;
  final int pageStart;
  final int pageEnd;
  const PresentationItemEntry({
    required this.id,
    required this.presentationId,
    required this.mediaAssetId,
    required this.position,
    required this.pageStart,
    required this.pageEnd,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['presentation_id'] = Variable<String>(presentationId);
    map['media_asset_id'] = Variable<String>(mediaAssetId);
    map['position'] = Variable<int>(position);
    map['page_start'] = Variable<int>(pageStart);
    map['page_end'] = Variable<int>(pageEnd);
    return map;
  }

  PresentationItemEntriesCompanion toCompanion(bool nullToAbsent) {
    return PresentationItemEntriesCompanion(
      id: Value(id),
      presentationId: Value(presentationId),
      mediaAssetId: Value(mediaAssetId),
      position: Value(position),
      pageStart: Value(pageStart),
      pageEnd: Value(pageEnd),
    );
  }

  factory PresentationItemEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PresentationItemEntry(
      id: serializer.fromJson<String>(json['id']),
      presentationId: serializer.fromJson<String>(json['presentationId']),
      mediaAssetId: serializer.fromJson<String>(json['mediaAssetId']),
      position: serializer.fromJson<int>(json['position']),
      pageStart: serializer.fromJson<int>(json['pageStart']),
      pageEnd: serializer.fromJson<int>(json['pageEnd']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'presentationId': serializer.toJson<String>(presentationId),
      'mediaAssetId': serializer.toJson<String>(mediaAssetId),
      'position': serializer.toJson<int>(position),
      'pageStart': serializer.toJson<int>(pageStart),
      'pageEnd': serializer.toJson<int>(pageEnd),
    };
  }

  PresentationItemEntry copyWith({
    String? id,
    String? presentationId,
    String? mediaAssetId,
    int? position,
    int? pageStart,
    int? pageEnd,
  }) => PresentationItemEntry(
    id: id ?? this.id,
    presentationId: presentationId ?? this.presentationId,
    mediaAssetId: mediaAssetId ?? this.mediaAssetId,
    position: position ?? this.position,
    pageStart: pageStart ?? this.pageStart,
    pageEnd: pageEnd ?? this.pageEnd,
  );
  PresentationItemEntry copyWithCompanion(
    PresentationItemEntriesCompanion data,
  ) {
    return PresentationItemEntry(
      id: data.id.present ? data.id.value : this.id,
      presentationId: data.presentationId.present
          ? data.presentationId.value
          : this.presentationId,
      mediaAssetId: data.mediaAssetId.present
          ? data.mediaAssetId.value
          : this.mediaAssetId,
      position: data.position.present ? data.position.value : this.position,
      pageStart: data.pageStart.present ? data.pageStart.value : this.pageStart,
      pageEnd: data.pageEnd.present ? data.pageEnd.value : this.pageEnd,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PresentationItemEntry(')
          ..write('id: $id, ')
          ..write('presentationId: $presentationId, ')
          ..write('mediaAssetId: $mediaAssetId, ')
          ..write('position: $position, ')
          ..write('pageStart: $pageStart, ')
          ..write('pageEnd: $pageEnd')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    presentationId,
    mediaAssetId,
    position,
    pageStart,
    pageEnd,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PresentationItemEntry &&
          other.id == this.id &&
          other.presentationId == this.presentationId &&
          other.mediaAssetId == this.mediaAssetId &&
          other.position == this.position &&
          other.pageStart == this.pageStart &&
          other.pageEnd == this.pageEnd);
}

class PresentationItemEntriesCompanion
    extends UpdateCompanion<PresentationItemEntry> {
  final Value<String> id;
  final Value<String> presentationId;
  final Value<String> mediaAssetId;
  final Value<int> position;
  final Value<int> pageStart;
  final Value<int> pageEnd;
  final Value<int> rowid;
  const PresentationItemEntriesCompanion({
    this.id = const Value.absent(),
    this.presentationId = const Value.absent(),
    this.mediaAssetId = const Value.absent(),
    this.position = const Value.absent(),
    this.pageStart = const Value.absent(),
    this.pageEnd = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PresentationItemEntriesCompanion.insert({
    required String id,
    required String presentationId,
    required String mediaAssetId,
    required int position,
    required int pageStart,
    required int pageEnd,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       presentationId = Value(presentationId),
       mediaAssetId = Value(mediaAssetId),
       position = Value(position),
       pageStart = Value(pageStart),
       pageEnd = Value(pageEnd);
  static Insertable<PresentationItemEntry> custom({
    Expression<String>? id,
    Expression<String>? presentationId,
    Expression<String>? mediaAssetId,
    Expression<int>? position,
    Expression<int>? pageStart,
    Expression<int>? pageEnd,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (presentationId != null) 'presentation_id': presentationId,
      if (mediaAssetId != null) 'media_asset_id': mediaAssetId,
      if (position != null) 'position': position,
      if (pageStart != null) 'page_start': pageStart,
      if (pageEnd != null) 'page_end': pageEnd,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PresentationItemEntriesCompanion copyWith({
    Value<String>? id,
    Value<String>? presentationId,
    Value<String>? mediaAssetId,
    Value<int>? position,
    Value<int>? pageStart,
    Value<int>? pageEnd,
    Value<int>? rowid,
  }) {
    return PresentationItemEntriesCompanion(
      id: id ?? this.id,
      presentationId: presentationId ?? this.presentationId,
      mediaAssetId: mediaAssetId ?? this.mediaAssetId,
      position: position ?? this.position,
      pageStart: pageStart ?? this.pageStart,
      pageEnd: pageEnd ?? this.pageEnd,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (presentationId.present) {
      map['presentation_id'] = Variable<String>(presentationId.value);
    }
    if (mediaAssetId.present) {
      map['media_asset_id'] = Variable<String>(mediaAssetId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (pageStart.present) {
      map['page_start'] = Variable<int>(pageStart.value);
    }
    if (pageEnd.present) {
      map['page_end'] = Variable<int>(pageEnd.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PresentationItemEntriesCompanion(')
          ..write('id: $id, ')
          ..write('presentationId: $presentationId, ')
          ..write('mediaAssetId: $mediaAssetId, ')
          ..write('position: $position, ')
          ..write('pageStart: $pageStart, ')
          ..write('pageEnd: $pageEnd, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PresentationSessionEntriesTable extends PresentationSessionEntries
    with TableInfo<$PresentationSessionEntriesTable, PresentationSessionEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PresentationSessionEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _presentationIdMeta = const VerificationMeta(
    'presentationId',
  );
  @override
  late final GeneratedColumn<String> presentationId = GeneratedColumn<String>(
    'presentation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _presentationNameMeta = const VerificationMeta(
    'presentationName',
  );
  @override
  late final GeneratedColumn<String> presentationName = GeneratedColumn<String>(
    'presentation_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<int> startedAt = GeneratedColumn<int>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endedAtMeta = const VerificationMeta(
    'endedAt',
  );
  @override
  late final GeneratedColumn<int> endedAt = GeneratedColumn<int>(
    'ended_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastSlideIndexMeta = const VerificationMeta(
    'lastSlideIndex',
  );
  @override
  late final GeneratedColumn<int> lastSlideIndex = GeneratedColumn<int>(
    'last_slide_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalSlidesMeta = const VerificationMeta(
    'totalSlides',
  );
  @override
  late final GeneratedColumn<int> totalSlides = GeneratedColumn<int>(
    'total_slides',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    presentationId,
    presentationName,
    startedAt,
    endedAt,
    lastSlideIndex,
    totalSlides,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'presentation_session_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<PresentationSessionEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('presentation_id')) {
      context.handle(
        _presentationIdMeta,
        presentationId.isAcceptableOrUnknown(
          data['presentation_id']!,
          _presentationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_presentationIdMeta);
    }
    if (data.containsKey('presentation_name')) {
      context.handle(
        _presentationNameMeta,
        presentationName.isAcceptableOrUnknown(
          data['presentation_name']!,
          _presentationNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_presentationNameMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('ended_at')) {
      context.handle(
        _endedAtMeta,
        endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta),
      );
    }
    if (data.containsKey('last_slide_index')) {
      context.handle(
        _lastSlideIndexMeta,
        lastSlideIndex.isAcceptableOrUnknown(
          data['last_slide_index']!,
          _lastSlideIndexMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastSlideIndexMeta);
    }
    if (data.containsKey('total_slides')) {
      context.handle(
        _totalSlidesMeta,
        totalSlides.isAcceptableOrUnknown(
          data['total_slides']!,
          _totalSlidesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalSlidesMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PresentationSessionEntry map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PresentationSessionEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      presentationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}presentation_id'],
      )!,
      presentationName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}presentation_name'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}started_at'],
      )!,
      endedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ended_at'],
      ),
      lastSlideIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_slide_index'],
      )!,
      totalSlides: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_slides'],
      )!,
    );
  }

  @override
  $PresentationSessionEntriesTable createAlias(String alias) {
    return $PresentationSessionEntriesTable(attachedDatabase, alias);
  }
}

class PresentationSessionEntry extends DataClass
    implements Insertable<PresentationSessionEntry> {
  final String id;
  final String presentationId;
  final String presentationName;
  final int startedAt;
  final int? endedAt;
  final int lastSlideIndex;
  final int totalSlides;
  const PresentationSessionEntry({
    required this.id,
    required this.presentationId,
    required this.presentationName,
    required this.startedAt,
    this.endedAt,
    required this.lastSlideIndex,
    required this.totalSlides,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['presentation_id'] = Variable<String>(presentationId);
    map['presentation_name'] = Variable<String>(presentationName);
    map['started_at'] = Variable<int>(startedAt);
    if (!nullToAbsent || endedAt != null) {
      map['ended_at'] = Variable<int>(endedAt);
    }
    map['last_slide_index'] = Variable<int>(lastSlideIndex);
    map['total_slides'] = Variable<int>(totalSlides);
    return map;
  }

  PresentationSessionEntriesCompanion toCompanion(bool nullToAbsent) {
    return PresentationSessionEntriesCompanion(
      id: Value(id),
      presentationId: Value(presentationId),
      presentationName: Value(presentationName),
      startedAt: Value(startedAt),
      endedAt: endedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(endedAt),
      lastSlideIndex: Value(lastSlideIndex),
      totalSlides: Value(totalSlides),
    );
  }

  factory PresentationSessionEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PresentationSessionEntry(
      id: serializer.fromJson<String>(json['id']),
      presentationId: serializer.fromJson<String>(json['presentationId']),
      presentationName: serializer.fromJson<String>(json['presentationName']),
      startedAt: serializer.fromJson<int>(json['startedAt']),
      endedAt: serializer.fromJson<int?>(json['endedAt']),
      lastSlideIndex: serializer.fromJson<int>(json['lastSlideIndex']),
      totalSlides: serializer.fromJson<int>(json['totalSlides']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'presentationId': serializer.toJson<String>(presentationId),
      'presentationName': serializer.toJson<String>(presentationName),
      'startedAt': serializer.toJson<int>(startedAt),
      'endedAt': serializer.toJson<int?>(endedAt),
      'lastSlideIndex': serializer.toJson<int>(lastSlideIndex),
      'totalSlides': serializer.toJson<int>(totalSlides),
    };
  }

  PresentationSessionEntry copyWith({
    String? id,
    String? presentationId,
    String? presentationName,
    int? startedAt,
    Value<int?> endedAt = const Value.absent(),
    int? lastSlideIndex,
    int? totalSlides,
  }) => PresentationSessionEntry(
    id: id ?? this.id,
    presentationId: presentationId ?? this.presentationId,
    presentationName: presentationName ?? this.presentationName,
    startedAt: startedAt ?? this.startedAt,
    endedAt: endedAt.present ? endedAt.value : this.endedAt,
    lastSlideIndex: lastSlideIndex ?? this.lastSlideIndex,
    totalSlides: totalSlides ?? this.totalSlides,
  );
  PresentationSessionEntry copyWithCompanion(
    PresentationSessionEntriesCompanion data,
  ) {
    return PresentationSessionEntry(
      id: data.id.present ? data.id.value : this.id,
      presentationId: data.presentationId.present
          ? data.presentationId.value
          : this.presentationId,
      presentationName: data.presentationName.present
          ? data.presentationName.value
          : this.presentationName,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
      lastSlideIndex: data.lastSlideIndex.present
          ? data.lastSlideIndex.value
          : this.lastSlideIndex,
      totalSlides: data.totalSlides.present
          ? data.totalSlides.value
          : this.totalSlides,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PresentationSessionEntry(')
          ..write('id: $id, ')
          ..write('presentationId: $presentationId, ')
          ..write('presentationName: $presentationName, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('lastSlideIndex: $lastSlideIndex, ')
          ..write('totalSlides: $totalSlides')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    presentationId,
    presentationName,
    startedAt,
    endedAt,
    lastSlideIndex,
    totalSlides,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PresentationSessionEntry &&
          other.id == this.id &&
          other.presentationId == this.presentationId &&
          other.presentationName == this.presentationName &&
          other.startedAt == this.startedAt &&
          other.endedAt == this.endedAt &&
          other.lastSlideIndex == this.lastSlideIndex &&
          other.totalSlides == this.totalSlides);
}

class PresentationSessionEntriesCompanion
    extends UpdateCompanion<PresentationSessionEntry> {
  final Value<String> id;
  final Value<String> presentationId;
  final Value<String> presentationName;
  final Value<int> startedAt;
  final Value<int?> endedAt;
  final Value<int> lastSlideIndex;
  final Value<int> totalSlides;
  final Value<int> rowid;
  const PresentationSessionEntriesCompanion({
    this.id = const Value.absent(),
    this.presentationId = const Value.absent(),
    this.presentationName = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.lastSlideIndex = const Value.absent(),
    this.totalSlides = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PresentationSessionEntriesCompanion.insert({
    required String id,
    required String presentationId,
    required String presentationName,
    required int startedAt,
    this.endedAt = const Value.absent(),
    required int lastSlideIndex,
    required int totalSlides,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       presentationId = Value(presentationId),
       presentationName = Value(presentationName),
       startedAt = Value(startedAt),
       lastSlideIndex = Value(lastSlideIndex),
       totalSlides = Value(totalSlides);
  static Insertable<PresentationSessionEntry> custom({
    Expression<String>? id,
    Expression<String>? presentationId,
    Expression<String>? presentationName,
    Expression<int>? startedAt,
    Expression<int>? endedAt,
    Expression<int>? lastSlideIndex,
    Expression<int>? totalSlides,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (presentationId != null) 'presentation_id': presentationId,
      if (presentationName != null) 'presentation_name': presentationName,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (lastSlideIndex != null) 'last_slide_index': lastSlideIndex,
      if (totalSlides != null) 'total_slides': totalSlides,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PresentationSessionEntriesCompanion copyWith({
    Value<String>? id,
    Value<String>? presentationId,
    Value<String>? presentationName,
    Value<int>? startedAt,
    Value<int?>? endedAt,
    Value<int>? lastSlideIndex,
    Value<int>? totalSlides,
    Value<int>? rowid,
  }) {
    return PresentationSessionEntriesCompanion(
      id: id ?? this.id,
      presentationId: presentationId ?? this.presentationId,
      presentationName: presentationName ?? this.presentationName,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      lastSlideIndex: lastSlideIndex ?? this.lastSlideIndex,
      totalSlides: totalSlides ?? this.totalSlides,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (presentationId.present) {
      map['presentation_id'] = Variable<String>(presentationId.value);
    }
    if (presentationName.present) {
      map['presentation_name'] = Variable<String>(presentationName.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<int>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<int>(endedAt.value);
    }
    if (lastSlideIndex.present) {
      map['last_slide_index'] = Variable<int>(lastSlideIndex.value);
    }
    if (totalSlides.present) {
      map['total_slides'] = Variable<int>(totalSlides.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PresentationSessionEntriesCompanion(')
          ..write('id: $id, ')
          ..write('presentationId: $presentationId, ')
          ..write('presentationName: $presentationName, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('lastSlideIndex: $lastSlideIndex, ')
          ..write('totalSlides: $totalSlides, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $MediaAssetEntriesTable mediaAssetEntries =
      $MediaAssetEntriesTable(this);
  late final $PresentationEntriesTable presentationEntries =
      $PresentationEntriesTable(this);
  late final $PresentationItemEntriesTable presentationItemEntries =
      $PresentationItemEntriesTable(this);
  late final $PresentationSessionEntriesTable presentationSessionEntries =
      $PresentationSessionEntriesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    mediaAssetEntries,
    presentationEntries,
    presentationItemEntries,
    presentationSessionEntries,
  ];
}

typedef $$MediaAssetEntriesTableCreateCompanionBuilder =
    MediaAssetEntriesCompanion Function({
      required String id,
      required String name,
      required domain.MediaType type,
      required String localPath,
      required int fileSize,
      required String checksum,
      required int pageCount,
      Value<String?> thumbnailPath,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$MediaAssetEntriesTableUpdateCompanionBuilder =
    MediaAssetEntriesCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<domain.MediaType> type,
      Value<String> localPath,
      Value<int> fileSize,
      Value<String> checksum,
      Value<int> pageCount,
      Value<String?> thumbnailPath,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$MediaAssetEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $MediaAssetEntriesTable> {
  $$MediaAssetEntriesTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<domain.MediaType, domain.MediaType, String>
  get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fileSize => $composableBuilder(
    column: $table.fileSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get checksum => $composableBuilder(
    column: $table.checksum,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pageCount => $composableBuilder(
    column: $table.pageCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get thumbnailPath => $composableBuilder(
    column: $table.thumbnailPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MediaAssetEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $MediaAssetEntriesTable> {
  $$MediaAssetEntriesTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fileSize => $composableBuilder(
    column: $table.fileSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get checksum => $composableBuilder(
    column: $table.checksum,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pageCount => $composableBuilder(
    column: $table.pageCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get thumbnailPath => $composableBuilder(
    column: $table.thumbnailPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MediaAssetEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MediaAssetEntriesTable> {
  $$MediaAssetEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumnWithTypeConverter<domain.MediaType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get localPath =>
      $composableBuilder(column: $table.localPath, builder: (column) => column);

  GeneratedColumn<int> get fileSize =>
      $composableBuilder(column: $table.fileSize, builder: (column) => column);

  GeneratedColumn<String> get checksum =>
      $composableBuilder(column: $table.checksum, builder: (column) => column);

  GeneratedColumn<int> get pageCount =>
      $composableBuilder(column: $table.pageCount, builder: (column) => column);

  GeneratedColumn<String> get thumbnailPath => $composableBuilder(
    column: $table.thumbnailPath,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$MediaAssetEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MediaAssetEntriesTable,
          MediaAssetEntry,
          $$MediaAssetEntriesTableFilterComposer,
          $$MediaAssetEntriesTableOrderingComposer,
          $$MediaAssetEntriesTableAnnotationComposer,
          $$MediaAssetEntriesTableCreateCompanionBuilder,
          $$MediaAssetEntriesTableUpdateCompanionBuilder,
          (
            MediaAssetEntry,
            BaseReferences<
              _$AppDatabase,
              $MediaAssetEntriesTable,
              MediaAssetEntry
            >,
          ),
          MediaAssetEntry,
          PrefetchHooks Function()
        > {
  $$MediaAssetEntriesTableTableManager(
    _$AppDatabase db,
    $MediaAssetEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MediaAssetEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MediaAssetEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MediaAssetEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<domain.MediaType> type = const Value.absent(),
                Value<String> localPath = const Value.absent(),
                Value<int> fileSize = const Value.absent(),
                Value<String> checksum = const Value.absent(),
                Value<int> pageCount = const Value.absent(),
                Value<String?> thumbnailPath = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MediaAssetEntriesCompanion(
                id: id,
                name: name,
                type: type,
                localPath: localPath,
                fileSize: fileSize,
                checksum: checksum,
                pageCount: pageCount,
                thumbnailPath: thumbnailPath,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required domain.MediaType type,
                required String localPath,
                required int fileSize,
                required String checksum,
                required int pageCount,
                Value<String?> thumbnailPath = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => MediaAssetEntriesCompanion.insert(
                id: id,
                name: name,
                type: type,
                localPath: localPath,
                fileSize: fileSize,
                checksum: checksum,
                pageCount: pageCount,
                thumbnailPath: thumbnailPath,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MediaAssetEntriesTable, MediaAssetEntry>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $MediaAssetEntriesTable,
                    MediaAssetEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MediaAssetEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MediaAssetEntriesTable,
      MediaAssetEntry,
      $$MediaAssetEntriesTableFilterComposer,
      $$MediaAssetEntriesTableOrderingComposer,
      $$MediaAssetEntriesTableAnnotationComposer,
      $$MediaAssetEntriesTableCreateCompanionBuilder,
      $$MediaAssetEntriesTableUpdateCompanionBuilder,
      (
        MediaAssetEntry,
        BaseReferences<_$AppDatabase, $MediaAssetEntriesTable, MediaAssetEntry>,
      ),
      MediaAssetEntry,
      PrefetchHooks Function()
    >;
typedef $$PresentationEntriesTableCreateCompanionBuilder =
    PresentationEntriesCompanion Function({
      required String id,
      required String name,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> lastSlideIndex,
      Value<int> rowid,
    });
typedef $$PresentationEntriesTableUpdateCompanionBuilder =
    PresentationEntriesCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> lastSlideIndex,
      Value<int> rowid,
    });

class $$PresentationEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $PresentationEntriesTable> {
  $$PresentationEntriesTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastSlideIndex => $composableBuilder(
    column: $table.lastSlideIndex,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PresentationEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $PresentationEntriesTable> {
  $$PresentationEntriesTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastSlideIndex => $composableBuilder(
    column: $table.lastSlideIndex,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PresentationEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PresentationEntriesTable> {
  $$PresentationEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get lastSlideIndex => $composableBuilder(
    column: $table.lastSlideIndex,
    builder: (column) => column,
  );
}

class $$PresentationEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PresentationEntriesTable,
          PresentationEntry,
          $$PresentationEntriesTableFilterComposer,
          $$PresentationEntriesTableOrderingComposer,
          $$PresentationEntriesTableAnnotationComposer,
          $$PresentationEntriesTableCreateCompanionBuilder,
          $$PresentationEntriesTableUpdateCompanionBuilder,
          (
            PresentationEntry,
            BaseReferences<
              _$AppDatabase,
              $PresentationEntriesTable,
              PresentationEntry
            >,
          ),
          PresentationEntry,
          PrefetchHooks Function()
        > {
  $$PresentationEntriesTableTableManager(
    _$AppDatabase db,
    $PresentationEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PresentationEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PresentationEntriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PresentationEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> lastSlideIndex = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PresentationEntriesCompanion(
                id: id,
                name: name,
                createdAt: createdAt,
                updatedAt: updatedAt,
                lastSlideIndex: lastSlideIndex,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> lastSlideIndex = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PresentationEntriesCompanion.insert(
                id: id,
                name: name,
                createdAt: createdAt,
                updatedAt: updatedAt,
                lastSlideIndex: lastSlideIndex,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PresentationEntriesTable, PresentationEntry>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $PresentationEntriesTable,
                    PresentationEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PresentationEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PresentationEntriesTable,
      PresentationEntry,
      $$PresentationEntriesTableFilterComposer,
      $$PresentationEntriesTableOrderingComposer,
      $$PresentationEntriesTableAnnotationComposer,
      $$PresentationEntriesTableCreateCompanionBuilder,
      $$PresentationEntriesTableUpdateCompanionBuilder,
      (
        PresentationEntry,
        BaseReferences<
          _$AppDatabase,
          $PresentationEntriesTable,
          PresentationEntry
        >,
      ),
      PresentationEntry,
      PrefetchHooks Function()
    >;
typedef $$PresentationItemEntriesTableCreateCompanionBuilder =
    PresentationItemEntriesCompanion Function({
      required String id,
      required String presentationId,
      required String mediaAssetId,
      required int position,
      required int pageStart,
      required int pageEnd,
      Value<int> rowid,
    });
typedef $$PresentationItemEntriesTableUpdateCompanionBuilder =
    PresentationItemEntriesCompanion Function({
      Value<String> id,
      Value<String> presentationId,
      Value<String> mediaAssetId,
      Value<int> position,
      Value<int> pageStart,
      Value<int> pageEnd,
      Value<int> rowid,
    });

class $$PresentationItemEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $PresentationItemEntriesTable> {
  $$PresentationItemEntriesTableFilterComposer({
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

  ColumnFilters<String> get presentationId => $composableBuilder(
    column: $table.presentationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mediaAssetId => $composableBuilder(
    column: $table.mediaAssetId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pageStart => $composableBuilder(
    column: $table.pageStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pageEnd => $composableBuilder(
    column: $table.pageEnd,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PresentationItemEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $PresentationItemEntriesTable> {
  $$PresentationItemEntriesTableOrderingComposer({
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

  ColumnOrderings<String> get presentationId => $composableBuilder(
    column: $table.presentationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mediaAssetId => $composableBuilder(
    column: $table.mediaAssetId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pageStart => $composableBuilder(
    column: $table.pageStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pageEnd => $composableBuilder(
    column: $table.pageEnd,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PresentationItemEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PresentationItemEntriesTable> {
  $$PresentationItemEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get presentationId => $composableBuilder(
    column: $table.presentationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mediaAssetId => $composableBuilder(
    column: $table.mediaAssetId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<int> get pageStart =>
      $composableBuilder(column: $table.pageStart, builder: (column) => column);

  GeneratedColumn<int> get pageEnd =>
      $composableBuilder(column: $table.pageEnd, builder: (column) => column);
}

class $$PresentationItemEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PresentationItemEntriesTable,
          PresentationItemEntry,
          $$PresentationItemEntriesTableFilterComposer,
          $$PresentationItemEntriesTableOrderingComposer,
          $$PresentationItemEntriesTableAnnotationComposer,
          $$PresentationItemEntriesTableCreateCompanionBuilder,
          $$PresentationItemEntriesTableUpdateCompanionBuilder,
          (
            PresentationItemEntry,
            BaseReferences<
              _$AppDatabase,
              $PresentationItemEntriesTable,
              PresentationItemEntry
            >,
          ),
          PresentationItemEntry,
          PrefetchHooks Function()
        > {
  $$PresentationItemEntriesTableTableManager(
    _$AppDatabase db,
    $PresentationItemEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PresentationItemEntriesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$PresentationItemEntriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PresentationItemEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> presentationId = const Value.absent(),
                Value<String> mediaAssetId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> pageStart = const Value.absent(),
                Value<int> pageEnd = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PresentationItemEntriesCompanion(
                id: id,
                presentationId: presentationId,
                mediaAssetId: mediaAssetId,
                position: position,
                pageStart: pageStart,
                pageEnd: pageEnd,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String presentationId,
                required String mediaAssetId,
                required int position,
                required int pageStart,
                required int pageEnd,
                Value<int> rowid = const Value.absent(),
              }) => PresentationItemEntriesCompanion.insert(
                id: id,
                presentationId: presentationId,
                mediaAssetId: mediaAssetId,
                position: position,
                pageStart: pageStart,
                pageEnd: pageEnd,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $PresentationItemEntriesTable,
                    PresentationItemEntry
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PresentationItemEntriesTable,
                    PresentationItemEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PresentationItemEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PresentationItemEntriesTable,
      PresentationItemEntry,
      $$PresentationItemEntriesTableFilterComposer,
      $$PresentationItemEntriesTableOrderingComposer,
      $$PresentationItemEntriesTableAnnotationComposer,
      $$PresentationItemEntriesTableCreateCompanionBuilder,
      $$PresentationItemEntriesTableUpdateCompanionBuilder,
      (
        PresentationItemEntry,
        BaseReferences<
          _$AppDatabase,
          $PresentationItemEntriesTable,
          PresentationItemEntry
        >,
      ),
      PresentationItemEntry,
      PrefetchHooks Function()
    >;
typedef $$PresentationSessionEntriesTableCreateCompanionBuilder =
    PresentationSessionEntriesCompanion Function({
      required String id,
      required String presentationId,
      required String presentationName,
      required int startedAt,
      Value<int?> endedAt,
      required int lastSlideIndex,
      required int totalSlides,
      Value<int> rowid,
    });
typedef $$PresentationSessionEntriesTableUpdateCompanionBuilder =
    PresentationSessionEntriesCompanion Function({
      Value<String> id,
      Value<String> presentationId,
      Value<String> presentationName,
      Value<int> startedAt,
      Value<int?> endedAt,
      Value<int> lastSlideIndex,
      Value<int> totalSlides,
      Value<int> rowid,
    });

class $$PresentationSessionEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $PresentationSessionEntriesTable> {
  $$PresentationSessionEntriesTableFilterComposer({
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

  ColumnFilters<String> get presentationId => $composableBuilder(
    column: $table.presentationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get presentationName => $composableBuilder(
    column: $table.presentationName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastSlideIndex => $composableBuilder(
    column: $table.lastSlideIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalSlides => $composableBuilder(
    column: $table.totalSlides,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PresentationSessionEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $PresentationSessionEntriesTable> {
  $$PresentationSessionEntriesTableOrderingComposer({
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

  ColumnOrderings<String> get presentationId => $composableBuilder(
    column: $table.presentationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get presentationName => $composableBuilder(
    column: $table.presentationName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastSlideIndex => $composableBuilder(
    column: $table.lastSlideIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalSlides => $composableBuilder(
    column: $table.totalSlides,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PresentationSessionEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PresentationSessionEntriesTable> {
  $$PresentationSessionEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get presentationId => $composableBuilder(
    column: $table.presentationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get presentationName => $composableBuilder(
    column: $table.presentationName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<int> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);

  GeneratedColumn<int> get lastSlideIndex => $composableBuilder(
    column: $table.lastSlideIndex,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalSlides => $composableBuilder(
    column: $table.totalSlides,
    builder: (column) => column,
  );
}

class $$PresentationSessionEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PresentationSessionEntriesTable,
          PresentationSessionEntry,
          $$PresentationSessionEntriesTableFilterComposer,
          $$PresentationSessionEntriesTableOrderingComposer,
          $$PresentationSessionEntriesTableAnnotationComposer,
          $$PresentationSessionEntriesTableCreateCompanionBuilder,
          $$PresentationSessionEntriesTableUpdateCompanionBuilder,
          (
            PresentationSessionEntry,
            BaseReferences<
              _$AppDatabase,
              $PresentationSessionEntriesTable,
              PresentationSessionEntry
            >,
          ),
          PresentationSessionEntry,
          PrefetchHooks Function()
        > {
  $$PresentationSessionEntriesTableTableManager(
    _$AppDatabase db,
    $PresentationSessionEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PresentationSessionEntriesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$PresentationSessionEntriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PresentationSessionEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> presentationId = const Value.absent(),
                Value<String> presentationName = const Value.absent(),
                Value<int> startedAt = const Value.absent(),
                Value<int?> endedAt = const Value.absent(),
                Value<int> lastSlideIndex = const Value.absent(),
                Value<int> totalSlides = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PresentationSessionEntriesCompanion(
                id: id,
                presentationId: presentationId,
                presentationName: presentationName,
                startedAt: startedAt,
                endedAt: endedAt,
                lastSlideIndex: lastSlideIndex,
                totalSlides: totalSlides,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String presentationId,
                required String presentationName,
                required int startedAt,
                Value<int?> endedAt = const Value.absent(),
                required int lastSlideIndex,
                required int totalSlides,
                Value<int> rowid = const Value.absent(),
              }) => PresentationSessionEntriesCompanion.insert(
                id: id,
                presentationId: presentationId,
                presentationName: presentationName,
                startedAt: startedAt,
                endedAt: endedAt,
                lastSlideIndex: lastSlideIndex,
                totalSlides: totalSlides,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $PresentationSessionEntriesTable,
                    PresentationSessionEntry
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PresentationSessionEntriesTable,
                    PresentationSessionEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PresentationSessionEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PresentationSessionEntriesTable,
      PresentationSessionEntry,
      $$PresentationSessionEntriesTableFilterComposer,
      $$PresentationSessionEntriesTableOrderingComposer,
      $$PresentationSessionEntriesTableAnnotationComposer,
      $$PresentationSessionEntriesTableCreateCompanionBuilder,
      $$PresentationSessionEntriesTableUpdateCompanionBuilder,
      (
        PresentationSessionEntry,
        BaseReferences<
          _$AppDatabase,
          $PresentationSessionEntriesTable,
          PresentationSessionEntry
        >,
      ),
      PresentationSessionEntry,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$MediaAssetEntriesTableTableManager get mediaAssetEntries =>
      $$MediaAssetEntriesTableTableManager(_db, _db.mediaAssetEntries);
  $$PresentationEntriesTableTableManager get presentationEntries =>
      $$PresentationEntriesTableTableManager(_db, _db.presentationEntries);
  $$PresentationItemEntriesTableTableManager get presentationItemEntries =>
      $$PresentationItemEntriesTableTableManager(
        _db,
        _db.presentationItemEntries,
      );
  $$PresentationSessionEntriesTableTableManager
  get presentationSessionEntries =>
      $$PresentationSessionEntriesTableTableManager(
        _db,
        _db.presentationSessionEntries,
      );
}
