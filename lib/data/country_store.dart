import 'package:drift/drift.dart';
import 'package:travex/data/app_database.dart';
import 'package:travex/models/country_model.dart';

/// Cache local des pays, alimenté au lancement et à la connexion.
class CountryStore {
  CountryStore({AppDatabase? database}) : _db = database ?? AppDatabase.instance;

  static final CountryStore instance = CountryStore();

  final AppDatabase _db;

  Future<List<CountryModel>> all() async {
    final rows = await _db.select(_db.countries).get();
    rows.sort((a, b) => a.name.compareTo(b.name));
    return rows
        .map(
          (row) => CountryModel(
            id: row.id,
            name: row.name,
            phoneCode: row.phoneCode,
            flag: row.flag,
          ),
        )
        .toList();
  }

  Future<void> replaceAll(List<CountryModel> items) async {
    await _db.transaction(() async {
      await _db.delete(_db.countries).go();
      await _db.batch((batch) {
        batch.insertAll(
          _db.countries,
          [
            for (final country in items)
              if (country.id != 0)
                CountriesCompanion.insert(
                  id: Value(country.id),
                  name: country.name,
                  phoneCode: Value(country.phoneCode),
                  flag: Value(country.flag),
                ),
          ],
        );
      });
    });
  }
}
