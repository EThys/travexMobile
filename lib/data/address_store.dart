import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:travex/data/app_database.dart';
import 'package:travex/models/json_helpers.dart';
import 'package:travex/models/user_address_model.dart';

/// Adresses de livraison conservées sur l'appareil.
class AddressStore {
  AddressStore({AppDatabase? database}) : _db = database ?? AppDatabase.instance;

  static final AddressStore instance = AddressStore();

  final AppDatabase _db;

  Future<List<UserAddressModel>> all() async {
    final rows = await (_db.select(_db.localAddresses)
          ..orderBy([
            (table) => OrderingTerm.desc(table.isDefault),
            (table) => OrderingTerm.asc(table.id),
          ]))
        .get();
    return rows
        .map((row) {
          final map = asMap(jsonDecode(row.payload));
          if (map == null) return null;
          return UserAddressModel.fromJson(map);
        })
        .whereType<UserAddressModel>()
        .toList();
  }

  Future<void> replaceAll(List<UserAddressModel> items) async {
    await _db.transaction(() async {
      await _db.delete(_db.localAddresses).go();
      await _db.batch((batch) {
        batch.insertAll(
          _db.localAddresses,
          [
            for (final address in items)
              if (address.id != 0)
                LocalAddressesCompanion.insert(
                  id: Value(address.id),
                  userId: Value(address.userId),
                  isDefault: Value(address.isDefault),
                  payload: jsonEncode(address.toJson()),
                ),
          ],
        );
      });
    });
  }

  Future<void> clear() async {
    await _db.delete(_db.localAddresses).go();
  }
}
