import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:travex/data/app_database.dart';
import 'package:travex/models/json_helpers.dart';
import 'package:travex/models/user_model.dart';

/// Profil conservé sur l'appareil.
class ProfileStore {
  ProfileStore({AppDatabase? database}) : _db = database ?? AppDatabase.instance;

  static final ProfileStore instance = ProfileStore();

  final AppDatabase _db;

  Future<UserModel?> read() async {
    final row = await (_db.select(_db.localProfiles)
          ..orderBy([(table) => OrderingTerm.desc(table.savedAt)])
          ..limit(1))
        .getSingleOrNull();
    if (row == null) return null;
    final map = asMap(jsonDecode(row.payload));
    if (map == null) return null;
    return UserModel.fromJson(map);
  }

  Future<void> save(UserModel user) async {
    if (user.id == 0) return;
    await _db.into(_db.localProfiles).insertOnConflictUpdate(
          LocalProfilesCompanion.insert(
            userId: Value(user.id),
            payload: jsonEncode(user.toJson()),
            savedAt: Value(DateTime.now()),
          ),
        );
  }

  Future<void> clear() async {
    await _db.delete(_db.localProfiles).go();
  }
}
