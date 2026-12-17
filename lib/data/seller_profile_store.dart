import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:travex/data/app_database.dart';
import 'package:travex/models/json_helpers.dart';
import 'package:travex/models/seller_profile_model.dart';

/// Profil vendeur conservé sur l'appareil.
class SellerProfileStore {
  SellerProfileStore({AppDatabase? database})
      : _db = database ?? AppDatabase.instance;

  static final SellerProfileStore instance = SellerProfileStore();

  final AppDatabase _db;

  Future<SellerProfileModel?> read() async {
    final row = await (_db.select(_db.localSellerProfiles)
          ..orderBy([(table) => OrderingTerm.desc(table.savedAt)])
          ..limit(1))
        .getSingleOrNull();
    if (row == null) return null;
    final map = asMap(jsonDecode(row.payload));
    if (map == null) return null;
    return SellerProfileModel.fromJson(map);
  }

  Future<void> save(SellerProfileModel profile) async {
    if (profile.id == 0) return;
    await _db.into(_db.localSellerProfiles).insertOnConflictUpdate(
          LocalSellerProfilesCompanion.insert(
            id: Value(profile.id),
            userId: Value(profile.userId),
            payload: jsonEncode(profile.toJson()),
            savedAt: Value(DateTime.now()),
          ),
        );
  }

  Future<void> clear() async {
    await _db.delete(_db.localSellerProfiles).go();
  }
}
