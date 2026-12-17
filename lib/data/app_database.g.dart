// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CountriesTable extends Countries
    with TableInfo<$CountriesTable, Country> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CountriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  static const VerificationMeta _phoneCodeMeta = const VerificationMeta(
    'phoneCode',
  );
  @override
  late final GeneratedColumn<String> phoneCode = GeneratedColumn<String>(
    'phone_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _flagMeta = const VerificationMeta('flag');
  @override
  late final GeneratedColumn<String> flag = GeneratedColumn<String>(
    'flag',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, phoneCode, flag];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'countries';
  @override
  VerificationContext validateIntegrity(
    Insertable<Country> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('phone_code')) {
      context.handle(
        _phoneCodeMeta,
        phoneCode.isAcceptableOrUnknown(data['phone_code']!, _phoneCodeMeta),
      );
    }
    if (data.containsKey('flag')) {
      context.handle(
        _flagMeta,
        flag.isAcceptableOrUnknown(data['flag']!, _flagMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Country map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Country(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      phoneCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone_code'],
      ),
      flag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}flag'],
      ),
    );
  }

  @override
  $CountriesTable createAlias(String alias) {
    return $CountriesTable(attachedDatabase, alias);
  }
}

class Country extends DataClass implements Insertable<Country> {
  final int id;
  final String name;
  final String? phoneCode;
  final String? flag;
  const Country({
    required this.id,
    required this.name,
    this.phoneCode,
    this.flag,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || phoneCode != null) {
      map['phone_code'] = Variable<String>(phoneCode);
    }
    if (!nullToAbsent || flag != null) {
      map['flag'] = Variable<String>(flag);
    }
    return map;
  }

  CountriesCompanion toCompanion(bool nullToAbsent) {
    return CountriesCompanion(
      id: Value(id),
      name: Value(name),
      phoneCode: phoneCode == null && nullToAbsent
          ? const Value.absent()
          : Value(phoneCode),
      flag: flag == null && nullToAbsent ? const Value.absent() : Value(flag),
    );
  }

  factory Country.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Country(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      phoneCode: serializer.fromJson<String?>(json['phoneCode']),
      flag: serializer.fromJson<String?>(json['flag']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'phoneCode': serializer.toJson<String?>(phoneCode),
      'flag': serializer.toJson<String?>(flag),
    };
  }

  Country copyWith({
    int? id,
    String? name,
    Value<String?> phoneCode = const Value.absent(),
    Value<String?> flag = const Value.absent(),
  }) => Country(
    id: id ?? this.id,
    name: name ?? this.name,
    phoneCode: phoneCode.present ? phoneCode.value : this.phoneCode,
    flag: flag.present ? flag.value : this.flag,
  );
  Country copyWithCompanion(CountriesCompanion data) {
    return Country(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      phoneCode: data.phoneCode.present ? data.phoneCode.value : this.phoneCode,
      flag: data.flag.present ? data.flag.value : this.flag,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Country(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('phoneCode: $phoneCode, ')
          ..write('flag: $flag')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, phoneCode, flag);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Country &&
          other.id == this.id &&
          other.name == this.name &&
          other.phoneCode == this.phoneCode &&
          other.flag == this.flag);
}

class CountriesCompanion extends UpdateCompanion<Country> {
  final Value<int> id;
  final Value<String> name;
  final Value<String?> phoneCode;
  final Value<String?> flag;
  const CountriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.phoneCode = const Value.absent(),
    this.flag = const Value.absent(),
  });
  CountriesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.phoneCode = const Value.absent(),
    this.flag = const Value.absent(),
  }) : name = Value(name);
  static Insertable<Country> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? phoneCode,
    Expression<String>? flag,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (phoneCode != null) 'phone_code': phoneCode,
      if (flag != null) 'flag': flag,
    });
  }

  CountriesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String?>? phoneCode,
    Value<String?>? flag,
  }) {
    return CountriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      phoneCode: phoneCode ?? this.phoneCode,
      flag: flag ?? this.flag,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (phoneCode.present) {
      map['phone_code'] = Variable<String>(phoneCode.value);
    }
    if (flag.present) {
      map['flag'] = Variable<String>(flag.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CountriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('phoneCode: $phoneCode, ')
          ..write('flag: $flag')
          ..write(')'))
        .toString();
  }
}

class $LocalProfilesTable extends LocalProfiles
    with TableInfo<$LocalProfilesTable, LocalProfile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<int> userId = GeneratedColumn<int>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _savedAtMeta = const VerificationMeta(
    'savedAt',
  );
  @override
  late final GeneratedColumn<DateTime> savedAt = GeneratedColumn<DateTime>(
    'saved_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [userId, payload, savedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalProfile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('saved_at')) {
      context.handle(
        _savedAtMeta,
        savedAt.isAcceptableOrUnknown(data['saved_at']!, _savedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userId};
  @override
  LocalProfile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalProfile(
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}user_id'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      savedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}saved_at'],
      )!,
    );
  }

  @override
  $LocalProfilesTable createAlias(String alias) {
    return $LocalProfilesTable(attachedDatabase, alias);
  }
}

class LocalProfile extends DataClass implements Insertable<LocalProfile> {
  final int userId;
  final String payload;
  final DateTime savedAt;
  const LocalProfile({
    required this.userId,
    required this.payload,
    required this.savedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<int>(userId);
    map['payload'] = Variable<String>(payload);
    map['saved_at'] = Variable<DateTime>(savedAt);
    return map;
  }

  LocalProfilesCompanion toCompanion(bool nullToAbsent) {
    return LocalProfilesCompanion(
      userId: Value(userId),
      payload: Value(payload),
      savedAt: Value(savedAt),
    );
  }

  factory LocalProfile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalProfile(
      userId: serializer.fromJson<int>(json['userId']),
      payload: serializer.fromJson<String>(json['payload']),
      savedAt: serializer.fromJson<DateTime>(json['savedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<int>(userId),
      'payload': serializer.toJson<String>(payload),
      'savedAt': serializer.toJson<DateTime>(savedAt),
    };
  }

  LocalProfile copyWith({int? userId, String? payload, DateTime? savedAt}) =>
      LocalProfile(
        userId: userId ?? this.userId,
        payload: payload ?? this.payload,
        savedAt: savedAt ?? this.savedAt,
      );
  LocalProfile copyWithCompanion(LocalProfilesCompanion data) {
    return LocalProfile(
      userId: data.userId.present ? data.userId.value : this.userId,
      payload: data.payload.present ? data.payload.value : this.payload,
      savedAt: data.savedAt.present ? data.savedAt.value : this.savedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalProfile(')
          ..write('userId: $userId, ')
          ..write('payload: $payload, ')
          ..write('savedAt: $savedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(userId, payload, savedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalProfile &&
          other.userId == this.userId &&
          other.payload == this.payload &&
          other.savedAt == this.savedAt);
}

class LocalProfilesCompanion extends UpdateCompanion<LocalProfile> {
  final Value<int> userId;
  final Value<String> payload;
  final Value<DateTime> savedAt;
  const LocalProfilesCompanion({
    this.userId = const Value.absent(),
    this.payload = const Value.absent(),
    this.savedAt = const Value.absent(),
  });
  LocalProfilesCompanion.insert({
    this.userId = const Value.absent(),
    required String payload,
    this.savedAt = const Value.absent(),
  }) : payload = Value(payload);
  static Insertable<LocalProfile> custom({
    Expression<int>? userId,
    Expression<String>? payload,
    Expression<DateTime>? savedAt,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (payload != null) 'payload': payload,
      if (savedAt != null) 'saved_at': savedAt,
    });
  }

  LocalProfilesCompanion copyWith({
    Value<int>? userId,
    Value<String>? payload,
    Value<DateTime>? savedAt,
  }) {
    return LocalProfilesCompanion(
      userId: userId ?? this.userId,
      payload: payload ?? this.payload,
      savedAt: savedAt ?? this.savedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<int>(userId.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (savedAt.present) {
      map['saved_at'] = Variable<DateTime>(savedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalProfilesCompanion(')
          ..write('userId: $userId, ')
          ..write('payload: $payload, ')
          ..write('savedAt: $savedAt')
          ..write(')'))
        .toString();
  }
}

class $LocalAddressesTable extends LocalAddresses
    with TableInfo<$LocalAddressesTable, LocalAddressesData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalAddressesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<int> userId = GeneratedColumn<int>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, userId, isDefault, payload];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_addresses';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalAddressesData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    }
    if (data.containsKey('is_default')) {
      context.handle(
        _isDefaultMeta,
        isDefault.isAcceptableOrUnknown(data['is_default']!, _isDefaultMeta),
      );
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalAddressesData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalAddressesData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}user_id'],
      )!,
      isDefault: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_default'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
    );
  }

  @override
  $LocalAddressesTable createAlias(String alias) {
    return $LocalAddressesTable(attachedDatabase, alias);
  }
}

class LocalAddressesData extends DataClass
    implements Insertable<LocalAddressesData> {
  final int id;
  final int userId;
  final bool isDefault;
  final String payload;
  const LocalAddressesData({
    required this.id,
    required this.userId,
    required this.isDefault,
    required this.payload,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['user_id'] = Variable<int>(userId);
    map['is_default'] = Variable<bool>(isDefault);
    map['payload'] = Variable<String>(payload);
    return map;
  }

  LocalAddressesCompanion toCompanion(bool nullToAbsent) {
    return LocalAddressesCompanion(
      id: Value(id),
      userId: Value(userId),
      isDefault: Value(isDefault),
      payload: Value(payload),
    );
  }

  factory LocalAddressesData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalAddressesData(
      id: serializer.fromJson<int>(json['id']),
      userId: serializer.fromJson<int>(json['userId']),
      isDefault: serializer.fromJson<bool>(json['isDefault']),
      payload: serializer.fromJson<String>(json['payload']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'userId': serializer.toJson<int>(userId),
      'isDefault': serializer.toJson<bool>(isDefault),
      'payload': serializer.toJson<String>(payload),
    };
  }

  LocalAddressesData copyWith({
    int? id,
    int? userId,
    bool? isDefault,
    String? payload,
  }) => LocalAddressesData(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    isDefault: isDefault ?? this.isDefault,
    payload: payload ?? this.payload,
  );
  LocalAddressesData copyWithCompanion(LocalAddressesCompanion data) {
    return LocalAddressesData(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      isDefault: data.isDefault.present ? data.isDefault.value : this.isDefault,
      payload: data.payload.present ? data.payload.value : this.payload,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalAddressesData(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('isDefault: $isDefault, ')
          ..write('payload: $payload')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, userId, isDefault, payload);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalAddressesData &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.isDefault == this.isDefault &&
          other.payload == this.payload);
}

class LocalAddressesCompanion extends UpdateCompanion<LocalAddressesData> {
  final Value<int> id;
  final Value<int> userId;
  final Value<bool> isDefault;
  final Value<String> payload;
  const LocalAddressesCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.isDefault = const Value.absent(),
    this.payload = const Value.absent(),
  });
  LocalAddressesCompanion.insert({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.isDefault = const Value.absent(),
    required String payload,
  }) : payload = Value(payload);
  static Insertable<LocalAddressesData> custom({
    Expression<int>? id,
    Expression<int>? userId,
    Expression<bool>? isDefault,
    Expression<String>? payload,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (isDefault != null) 'is_default': isDefault,
      if (payload != null) 'payload': payload,
    });
  }

  LocalAddressesCompanion copyWith({
    Value<int>? id,
    Value<int>? userId,
    Value<bool>? isDefault,
    Value<String>? payload,
  }) {
    return LocalAddressesCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      isDefault: isDefault ?? this.isDefault,
      payload: payload ?? this.payload,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<int>(userId.value);
    }
    if (isDefault.present) {
      map['is_default'] = Variable<bool>(isDefault.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalAddressesCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('isDefault: $isDefault, ')
          ..write('payload: $payload')
          ..write(')'))
        .toString();
  }
}

class $LocalSellerProfilesTable extends LocalSellerProfiles
    with TableInfo<$LocalSellerProfilesTable, LocalSellerProfile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalSellerProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<int> userId = GeneratedColumn<int>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _savedAtMeta = const VerificationMeta(
    'savedAt',
  );
  @override
  late final GeneratedColumn<DateTime> savedAt = GeneratedColumn<DateTime>(
    'saved_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [id, userId, payload, savedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_seller_profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalSellerProfile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('saved_at')) {
      context.handle(
        _savedAtMeta,
        savedAt.isAcceptableOrUnknown(data['saved_at']!, _savedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalSellerProfile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalSellerProfile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}user_id'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      savedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}saved_at'],
      )!,
    );
  }

  @override
  $LocalSellerProfilesTable createAlias(String alias) {
    return $LocalSellerProfilesTable(attachedDatabase, alias);
  }
}

class LocalSellerProfile extends DataClass
    implements Insertable<LocalSellerProfile> {
  final int id;
  final int userId;
  final String payload;
  final DateTime savedAt;
  const LocalSellerProfile({
    required this.id,
    required this.userId,
    required this.payload,
    required this.savedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['user_id'] = Variable<int>(userId);
    map['payload'] = Variable<String>(payload);
    map['saved_at'] = Variable<DateTime>(savedAt);
    return map;
  }

  LocalSellerProfilesCompanion toCompanion(bool nullToAbsent) {
    return LocalSellerProfilesCompanion(
      id: Value(id),
      userId: Value(userId),
      payload: Value(payload),
      savedAt: Value(savedAt),
    );
  }

  factory LocalSellerProfile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalSellerProfile(
      id: serializer.fromJson<int>(json['id']),
      userId: serializer.fromJson<int>(json['userId']),
      payload: serializer.fromJson<String>(json['payload']),
      savedAt: serializer.fromJson<DateTime>(json['savedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'userId': serializer.toJson<int>(userId),
      'payload': serializer.toJson<String>(payload),
      'savedAt': serializer.toJson<DateTime>(savedAt),
    };
  }

  LocalSellerProfile copyWith({
    int? id,
    int? userId,
    String? payload,
    DateTime? savedAt,
  }) => LocalSellerProfile(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    payload: payload ?? this.payload,
    savedAt: savedAt ?? this.savedAt,
  );
  LocalSellerProfile copyWithCompanion(LocalSellerProfilesCompanion data) {
    return LocalSellerProfile(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      payload: data.payload.present ? data.payload.value : this.payload,
      savedAt: data.savedAt.present ? data.savedAt.value : this.savedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalSellerProfile(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('payload: $payload, ')
          ..write('savedAt: $savedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, userId, payload, savedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalSellerProfile &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.payload == this.payload &&
          other.savedAt == this.savedAt);
}

class LocalSellerProfilesCompanion extends UpdateCompanion<LocalSellerProfile> {
  final Value<int> id;
  final Value<int> userId;
  final Value<String> payload;
  final Value<DateTime> savedAt;
  const LocalSellerProfilesCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.payload = const Value.absent(),
    this.savedAt = const Value.absent(),
  });
  LocalSellerProfilesCompanion.insert({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    required String payload,
    this.savedAt = const Value.absent(),
  }) : payload = Value(payload);
  static Insertable<LocalSellerProfile> custom({
    Expression<int>? id,
    Expression<int>? userId,
    Expression<String>? payload,
    Expression<DateTime>? savedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (payload != null) 'payload': payload,
      if (savedAt != null) 'saved_at': savedAt,
    });
  }

  LocalSellerProfilesCompanion copyWith({
    Value<int>? id,
    Value<int>? userId,
    Value<String>? payload,
    Value<DateTime>? savedAt,
  }) {
    return LocalSellerProfilesCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      payload: payload ?? this.payload,
      savedAt: savedAt ?? this.savedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<int>(userId.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (savedAt.present) {
      map['saved_at'] = Variable<DateTime>(savedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalSellerProfilesCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('payload: $payload, ')
          ..write('savedAt: $savedAt')
          ..write(')'))
        .toString();
  }
}

class $LocalShopsTable extends LocalShops
    with TableInfo<$LocalShopsTable, LocalShop> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalShopsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sellerProfileIdMeta = const VerificationMeta(
    'sellerProfileId',
  );
  @override
  late final GeneratedColumn<int> sellerProfileId = GeneratedColumn<int>(
    'seller_profile_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, sellerProfileId, payload];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_shops';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalShop> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('seller_profile_id')) {
      context.handle(
        _sellerProfileIdMeta,
        sellerProfileId.isAcceptableOrUnknown(
          data['seller_profile_id']!,
          _sellerProfileIdMeta,
        ),
      );
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalShop map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalShop(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sellerProfileId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seller_profile_id'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
    );
  }

  @override
  $LocalShopsTable createAlias(String alias) {
    return $LocalShopsTable(attachedDatabase, alias);
  }
}

class LocalShop extends DataClass implements Insertable<LocalShop> {
  final int id;
  final int sellerProfileId;
  final String payload;
  const LocalShop({
    required this.id,
    required this.sellerProfileId,
    required this.payload,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['seller_profile_id'] = Variable<int>(sellerProfileId);
    map['payload'] = Variable<String>(payload);
    return map;
  }

  LocalShopsCompanion toCompanion(bool nullToAbsent) {
    return LocalShopsCompanion(
      id: Value(id),
      sellerProfileId: Value(sellerProfileId),
      payload: Value(payload),
    );
  }

  factory LocalShop.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalShop(
      id: serializer.fromJson<int>(json['id']),
      sellerProfileId: serializer.fromJson<int>(json['sellerProfileId']),
      payload: serializer.fromJson<String>(json['payload']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sellerProfileId': serializer.toJson<int>(sellerProfileId),
      'payload': serializer.toJson<String>(payload),
    };
  }

  LocalShop copyWith({int? id, int? sellerProfileId, String? payload}) =>
      LocalShop(
        id: id ?? this.id,
        sellerProfileId: sellerProfileId ?? this.sellerProfileId,
        payload: payload ?? this.payload,
      );
  LocalShop copyWithCompanion(LocalShopsCompanion data) {
    return LocalShop(
      id: data.id.present ? data.id.value : this.id,
      sellerProfileId: data.sellerProfileId.present
          ? data.sellerProfileId.value
          : this.sellerProfileId,
      payload: data.payload.present ? data.payload.value : this.payload,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalShop(')
          ..write('id: $id, ')
          ..write('sellerProfileId: $sellerProfileId, ')
          ..write('payload: $payload')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, sellerProfileId, payload);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalShop &&
          other.id == this.id &&
          other.sellerProfileId == this.sellerProfileId &&
          other.payload == this.payload);
}

class LocalShopsCompanion extends UpdateCompanion<LocalShop> {
  final Value<int> id;
  final Value<int> sellerProfileId;
  final Value<String> payload;
  const LocalShopsCompanion({
    this.id = const Value.absent(),
    this.sellerProfileId = const Value.absent(),
    this.payload = const Value.absent(),
  });
  LocalShopsCompanion.insert({
    this.id = const Value.absent(),
    this.sellerProfileId = const Value.absent(),
    required String payload,
  }) : payload = Value(payload);
  static Insertable<LocalShop> custom({
    Expression<int>? id,
    Expression<int>? sellerProfileId,
    Expression<String>? payload,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sellerProfileId != null) 'seller_profile_id': sellerProfileId,
      if (payload != null) 'payload': payload,
    });
  }

  LocalShopsCompanion copyWith({
    Value<int>? id,
    Value<int>? sellerProfileId,
    Value<String>? payload,
  }) {
    return LocalShopsCompanion(
      id: id ?? this.id,
      sellerProfileId: sellerProfileId ?? this.sellerProfileId,
      payload: payload ?? this.payload,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sellerProfileId.present) {
      map['seller_profile_id'] = Variable<int>(sellerProfileId.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalShopsCompanion(')
          ..write('id: $id, ')
          ..write('sellerProfileId: $sellerProfileId, ')
          ..write('payload: $payload')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CountriesTable countries = $CountriesTable(this);
  late final $LocalProfilesTable localProfiles = $LocalProfilesTable(this);
  late final $LocalAddressesTable localAddresses = $LocalAddressesTable(this);
  late final $LocalSellerProfilesTable localSellerProfiles =
      $LocalSellerProfilesTable(this);
  late final $LocalShopsTable localShops = $LocalShopsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    countries,
    localProfiles,
    localAddresses,
    localSellerProfiles,
    localShops,
  ];
}

typedef $$CountriesTableCreateCompanionBuilder =
    CountriesCompanion Function({
      Value<int> id,
      required String name,
      Value<String?> phoneCode,
      Value<String?> flag,
    });
typedef $$CountriesTableUpdateCompanionBuilder =
    CountriesCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String?> phoneCode,
      Value<String?> flag,
    });

class $$CountriesTableFilterComposer
    extends Composer<_$AppDatabase, $CountriesTable> {
  $$CountriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phoneCode => $composableBuilder(
    column: $table.phoneCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get flag => $composableBuilder(
    column: $table.flag,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CountriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CountriesTable> {
  $$CountriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phoneCode => $composableBuilder(
    column: $table.phoneCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get flag => $composableBuilder(
    column: $table.flag,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CountriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CountriesTable> {
  $$CountriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get phoneCode =>
      $composableBuilder(column: $table.phoneCode, builder: (column) => column);

  GeneratedColumn<String> get flag =>
      $composableBuilder(column: $table.flag, builder: (column) => column);
}

class $$CountriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CountriesTable,
          Country,
          $$CountriesTableFilterComposer,
          $$CountriesTableOrderingComposer,
          $$CountriesTableAnnotationComposer,
          $$CountriesTableCreateCompanionBuilder,
          $$CountriesTableUpdateCompanionBuilder,
          (Country, BaseReferences<_$AppDatabase, $CountriesTable, Country>),
          Country,
          PrefetchHooks Function()
        > {
  $$CountriesTableTableManager(_$AppDatabase db, $CountriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CountriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CountriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CountriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> phoneCode = const Value.absent(),
                Value<String?> flag = const Value.absent(),
              }) => CountriesCompanion(
                id: id,
                name: name,
                phoneCode: phoneCode,
                flag: flag,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String?> phoneCode = const Value.absent(),
                Value<String?> flag = const Value.absent(),
              }) => CountriesCompanion.insert(
                id: id,
                name: name,
                phoneCode: phoneCode,
                flag: flag,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CountriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CountriesTable,
      Country,
      $$CountriesTableFilterComposer,
      $$CountriesTableOrderingComposer,
      $$CountriesTableAnnotationComposer,
      $$CountriesTableCreateCompanionBuilder,
      $$CountriesTableUpdateCompanionBuilder,
      (Country, BaseReferences<_$AppDatabase, $CountriesTable, Country>),
      Country,
      PrefetchHooks Function()
    >;
typedef $$LocalProfilesTableCreateCompanionBuilder =
    LocalProfilesCompanion Function({
      Value<int> userId,
      required String payload,
      Value<DateTime> savedAt,
    });
typedef $$LocalProfilesTableUpdateCompanionBuilder =
    LocalProfilesCompanion Function({
      Value<int> userId,
      Value<String> payload,
      Value<DateTime> savedAt,
    });

class $$LocalProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $LocalProfilesTable> {
  $$LocalProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get savedAt => $composableBuilder(
    column: $table.savedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalProfilesTable> {
  $$LocalProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get savedAt => $composableBuilder(
    column: $table.savedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalProfilesTable> {
  $$LocalProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<DateTime> get savedAt =>
      $composableBuilder(column: $table.savedAt, builder: (column) => column);
}

class $$LocalProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalProfilesTable,
          LocalProfile,
          $$LocalProfilesTableFilterComposer,
          $$LocalProfilesTableOrderingComposer,
          $$LocalProfilesTableAnnotationComposer,
          $$LocalProfilesTableCreateCompanionBuilder,
          $$LocalProfilesTableUpdateCompanionBuilder,
          (
            LocalProfile,
            BaseReferences<_$AppDatabase, $LocalProfilesTable, LocalProfile>,
          ),
          LocalProfile,
          PrefetchHooks Function()
        > {
  $$LocalProfilesTableTableManager(_$AppDatabase db, $LocalProfilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> userId = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<DateTime> savedAt = const Value.absent(),
              }) => LocalProfilesCompanion(
                userId: userId,
                payload: payload,
                savedAt: savedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> userId = const Value.absent(),
                required String payload,
                Value<DateTime> savedAt = const Value.absent(),
              }) => LocalProfilesCompanion.insert(
                userId: userId,
                payload: payload,
                savedAt: savedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalProfilesTable,
      LocalProfile,
      $$LocalProfilesTableFilterComposer,
      $$LocalProfilesTableOrderingComposer,
      $$LocalProfilesTableAnnotationComposer,
      $$LocalProfilesTableCreateCompanionBuilder,
      $$LocalProfilesTableUpdateCompanionBuilder,
      (
        LocalProfile,
        BaseReferences<_$AppDatabase, $LocalProfilesTable, LocalProfile>,
      ),
      LocalProfile,
      PrefetchHooks Function()
    >;
typedef $$LocalAddressesTableCreateCompanionBuilder =
    LocalAddressesCompanion Function({
      Value<int> id,
      Value<int> userId,
      Value<bool> isDefault,
      required String payload,
    });
typedef $$LocalAddressesTableUpdateCompanionBuilder =
    LocalAddressesCompanion Function({
      Value<int> id,
      Value<int> userId,
      Value<bool> isDefault,
      Value<String> payload,
    });

class $$LocalAddressesTableFilterComposer
    extends Composer<_$AppDatabase, $LocalAddressesTable> {
  $$LocalAddressesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalAddressesTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalAddressesTable> {
  $$LocalAddressesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalAddressesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalAddressesTable> {
  $$LocalAddressesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<bool> get isDefault =>
      $composableBuilder(column: $table.isDefault, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);
}

class $$LocalAddressesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalAddressesTable,
          LocalAddressesData,
          $$LocalAddressesTableFilterComposer,
          $$LocalAddressesTableOrderingComposer,
          $$LocalAddressesTableAnnotationComposer,
          $$LocalAddressesTableCreateCompanionBuilder,
          $$LocalAddressesTableUpdateCompanionBuilder,
          (
            LocalAddressesData,
            BaseReferences<
              _$AppDatabase,
              $LocalAddressesTable,
              LocalAddressesData
            >,
          ),
          LocalAddressesData,
          PrefetchHooks Function()
        > {
  $$LocalAddressesTableTableManager(
    _$AppDatabase db,
    $LocalAddressesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalAddressesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalAddressesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalAddressesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> userId = const Value.absent(),
                Value<bool> isDefault = const Value.absent(),
                Value<String> payload = const Value.absent(),
              }) => LocalAddressesCompanion(
                id: id,
                userId: userId,
                isDefault: isDefault,
                payload: payload,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> userId = const Value.absent(),
                Value<bool> isDefault = const Value.absent(),
                required String payload,
              }) => LocalAddressesCompanion.insert(
                id: id,
                userId: userId,
                isDefault: isDefault,
                payload: payload,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalAddressesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalAddressesTable,
      LocalAddressesData,
      $$LocalAddressesTableFilterComposer,
      $$LocalAddressesTableOrderingComposer,
      $$LocalAddressesTableAnnotationComposer,
      $$LocalAddressesTableCreateCompanionBuilder,
      $$LocalAddressesTableUpdateCompanionBuilder,
      (
        LocalAddressesData,
        BaseReferences<_$AppDatabase, $LocalAddressesTable, LocalAddressesData>,
      ),
      LocalAddressesData,
      PrefetchHooks Function()
    >;
typedef $$LocalSellerProfilesTableCreateCompanionBuilder =
    LocalSellerProfilesCompanion Function({
      Value<int> id,
      Value<int> userId,
      required String payload,
      Value<DateTime> savedAt,
    });
typedef $$LocalSellerProfilesTableUpdateCompanionBuilder =
    LocalSellerProfilesCompanion Function({
      Value<int> id,
      Value<int> userId,
      Value<String> payload,
      Value<DateTime> savedAt,
    });

class $$LocalSellerProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $LocalSellerProfilesTable> {
  $$LocalSellerProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get savedAt => $composableBuilder(
    column: $table.savedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalSellerProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalSellerProfilesTable> {
  $$LocalSellerProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get savedAt => $composableBuilder(
    column: $table.savedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalSellerProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalSellerProfilesTable> {
  $$LocalSellerProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<DateTime> get savedAt =>
      $composableBuilder(column: $table.savedAt, builder: (column) => column);
}

class $$LocalSellerProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalSellerProfilesTable,
          LocalSellerProfile,
          $$LocalSellerProfilesTableFilterComposer,
          $$LocalSellerProfilesTableOrderingComposer,
          $$LocalSellerProfilesTableAnnotationComposer,
          $$LocalSellerProfilesTableCreateCompanionBuilder,
          $$LocalSellerProfilesTableUpdateCompanionBuilder,
          (
            LocalSellerProfile,
            BaseReferences<
              _$AppDatabase,
              $LocalSellerProfilesTable,
              LocalSellerProfile
            >,
          ),
          LocalSellerProfile,
          PrefetchHooks Function()
        > {
  $$LocalSellerProfilesTableTableManager(
    _$AppDatabase db,
    $LocalSellerProfilesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalSellerProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalSellerProfilesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$LocalSellerProfilesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> userId = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<DateTime> savedAt = const Value.absent(),
              }) => LocalSellerProfilesCompanion(
                id: id,
                userId: userId,
                payload: payload,
                savedAt: savedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> userId = const Value.absent(),
                required String payload,
                Value<DateTime> savedAt = const Value.absent(),
              }) => LocalSellerProfilesCompanion.insert(
                id: id,
                userId: userId,
                payload: payload,
                savedAt: savedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalSellerProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalSellerProfilesTable,
      LocalSellerProfile,
      $$LocalSellerProfilesTableFilterComposer,
      $$LocalSellerProfilesTableOrderingComposer,
      $$LocalSellerProfilesTableAnnotationComposer,
      $$LocalSellerProfilesTableCreateCompanionBuilder,
      $$LocalSellerProfilesTableUpdateCompanionBuilder,
      (
        LocalSellerProfile,
        BaseReferences<
          _$AppDatabase,
          $LocalSellerProfilesTable,
          LocalSellerProfile
        >,
      ),
      LocalSellerProfile,
      PrefetchHooks Function()
    >;
typedef $$LocalShopsTableCreateCompanionBuilder =
    LocalShopsCompanion Function({
      Value<int> id,
      Value<int> sellerProfileId,
      required String payload,
    });
typedef $$LocalShopsTableUpdateCompanionBuilder =
    LocalShopsCompanion Function({
      Value<int> id,
      Value<int> sellerProfileId,
      Value<String> payload,
    });

class $$LocalShopsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalShopsTable> {
  $$LocalShopsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sellerProfileId => $composableBuilder(
    column: $table.sellerProfileId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalShopsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalShopsTable> {
  $$LocalShopsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sellerProfileId => $composableBuilder(
    column: $table.sellerProfileId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalShopsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalShopsTable> {
  $$LocalShopsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get sellerProfileId => $composableBuilder(
    column: $table.sellerProfileId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);
}

class $$LocalShopsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalShopsTable,
          LocalShop,
          $$LocalShopsTableFilterComposer,
          $$LocalShopsTableOrderingComposer,
          $$LocalShopsTableAnnotationComposer,
          $$LocalShopsTableCreateCompanionBuilder,
          $$LocalShopsTableUpdateCompanionBuilder,
          (
            LocalShop,
            BaseReferences<_$AppDatabase, $LocalShopsTable, LocalShop>,
          ),
          LocalShop,
          PrefetchHooks Function()
        > {
  $$LocalShopsTableTableManager(_$AppDatabase db, $LocalShopsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalShopsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalShopsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalShopsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> sellerProfileId = const Value.absent(),
                Value<String> payload = const Value.absent(),
              }) => LocalShopsCompanion(
                id: id,
                sellerProfileId: sellerProfileId,
                payload: payload,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> sellerProfileId = const Value.absent(),
                required String payload,
              }) => LocalShopsCompanion.insert(
                id: id,
                sellerProfileId: sellerProfileId,
                payload: payload,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalShopsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalShopsTable,
      LocalShop,
      $$LocalShopsTableFilterComposer,
      $$LocalShopsTableOrderingComposer,
      $$LocalShopsTableAnnotationComposer,
      $$LocalShopsTableCreateCompanionBuilder,
      $$LocalShopsTableUpdateCompanionBuilder,
      (LocalShop, BaseReferences<_$AppDatabase, $LocalShopsTable, LocalShop>),
      LocalShop,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CountriesTableTableManager get countries =>
      $$CountriesTableTableManager(_db, _db.countries);
  $$LocalProfilesTableTableManager get localProfiles =>
      $$LocalProfilesTableTableManager(_db, _db.localProfiles);
  $$LocalAddressesTableTableManager get localAddresses =>
      $$LocalAddressesTableTableManager(_db, _db.localAddresses);
  $$LocalSellerProfilesTableTableManager get localSellerProfiles =>
      $$LocalSellerProfilesTableTableManager(_db, _db.localSellerProfiles);
  $$LocalShopsTableTableManager get localShops =>
      $$LocalShopsTableTableManager(_db, _db.localShops);
}
