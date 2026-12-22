import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

class Countries extends Table {
  IntColumn get id => integer()();
  TextColumn get name => text()();
  TextColumn get phoneCode => text().nullable()();
  TextColumn get flag => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Profil utilisateur sérialisé, une ligne par compte.
class LocalProfiles extends Table {
  IntColumn get userId => integer()();
  TextColumn get payload => text()();
  DateTimeColumn get savedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {userId};
}

/// Adresses de livraison sérialisées.
class LocalAddresses extends Table {
  IntColumn get id => integer()();
  IntColumn get userId => integer().withDefault(const Constant(0))();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();
  TextColumn get payload => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Profil vendeur sérialisé, une ligne par compte.
class LocalSellerProfiles extends Table {
  IntColumn get id => integer()();
  IntColumn get userId => integer().withDefault(const Constant(0))();
  TextColumn get payload => text()();
  DateTimeColumn get savedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// Boutiques du vendeur connecté.
class LocalShops extends Table {
  IntColumn get id => integer()();
  IntColumn get sellerProfileId => integer().withDefault(const Constant(0))();
  TextColumn get payload => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Produits du vendeur, avec images et variantes dans le JSON.
class LocalProducts extends Table {
  IntColumn get id => integer()();
  IntColumn get shopId => integer().withDefault(const Constant(0))();
  TextColumn get payload => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Catégories de produits.
class LocalCategories extends Table {
  IntColumn get id => integer()();
  TextColumn get payload => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Devises du catalogue.
class LocalCurrencies extends Table {
  IntColumn get id => integer()();
  TextColumn get payload => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Publications publiques de la marketplace, lisibles hors connexion.
class LocalMarketplaceProducts extends Table {
  IntColumn get id => integer()();
  IntColumn get shopId => integer().withDefault(const Constant(0))();
  IntColumn get categoryId => integer().nullable()();
  IntColumn get position => integer().withDefault(const Constant(0))();
  TextColumn get payload => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Boutiques publiques du Market, lisibles hors connexion.
class LocalCatalogShops extends Table {
  IntColumn get id => integer()();
  TextColumn get payload => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [
  Countries,
  LocalProfiles,
  LocalAddresses,
  LocalSellerProfiles,
  LocalShops,
  LocalProducts,
  LocalCategories,
  LocalCurrencies,
  LocalMarketplaceProducts,
  LocalCatalogShops,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? driftDatabase(name: 'travex'));

  static AppDatabase? _instance;

  static AppDatabase get instance => _instance ??= AppDatabase();

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (migrator) async {
          await migrator.createAll();
        },
        onUpgrade: (migrator, from, to) async {
          if (from < 2) {
            await migrator.createTable(localProfiles);
            await migrator.createTable(localAddresses);
          }
          if (from < 3) {
            await migrator.createTable(localSellerProfiles);
            await migrator.createTable(localShops);
          }
          if (from < 4) {
            await migrator.createTable(localProducts);
            await migrator.createTable(localCategories);
            await migrator.createTable(localCurrencies);
          }
          if (from < 5) {
            await migrator.createTable(localMarketplaceProducts);
            await migrator.createTable(localCatalogShops);
          }
        },
      );
}
