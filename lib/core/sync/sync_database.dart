import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'sync_database.g.dart';

/// Where an outgoing operation stands.
enum OperationStatus {
  /// Waiting to be sent (or re-sent after a transport failure).
  pending,

  /// The server holds a different version; the rep must choose.
  conflict,

  /// The server refused it (validation); the rep must review and discard.
  rejected,
}

/// Every change the rep makes offline, in the order it was made. An entry is
/// deleted once the server has applied it.
@DataClassName('SyncOperation')
class SyncOperations extends Table {
  /// Local order of the operations; replay follows it.
  IntColumn get seq => integer().autoIncrement()();

  /// Client-generated UUID; the server uses it to ignore repeats.
  TextColumn get clientId => text().unique()();

  /// What the operation does, e.g. `visit.create`.
  TextColumn get kind => text()();

  /// JSON body of the operation.
  TextColumn get payload => text()();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get status => textEnum<OperationStatus>().withDefault(
    Constant(OperationStatus.pending.name),
  )();

  /// Failed sending attempts (transport errors), for the sync centre.
  IntColumn get attempts => integer().withDefault(const Constant(0))();

  /// Server reason for a rejection, or the last transport error.
  TextColumn get lastError => text().nullable()();

  /// JSON of the server's version when in conflict.
  TextColumn get serverVersion => text().nullable()();

  /// Set when the rep chose to keep their version of a conflict.
  TextColumn get resolution => text().nullable()();
}

/// Read-only copy of server data pulled for offline use, one row per record.
@DataClassName('SyncedRecord')
class SyncedRecords extends Table {
  TextColumn get entity => text()();
  TextColumn get id => text()();

  /// JSON of the record as the server sent it.
  TextColumn get data => text()();
  DateTimeColumn get receivedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {entity, id};
}

/// Small key/value settings of the sync engine, such as the pull cursor.
class SyncMeta extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

/// The rep's unsent weekly plan drafts (AXILR-109), one per week; personal
/// data, cleared on sign-out.
@DataClassName('PlanDraft')
class PlanDrafts extends Table {
  /// Week start date, `YYYY-MM-DD`.
  TextColumn get weekStart => text()();

  /// JSON of the plan.
  TextColumn get data => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {weekStart};
}

/// Visits the rep recorded on this phone (AXILR-82): the check-in and the
/// report while it is being written. What the BE must know goes through the
/// sync queue; this table only lets the rep leave a visit and come back.
class VisitRecords extends Table {
  /// Client-generated visit ID, also used in the queued operations.
  TextColumn get id => text()();

  /// Local date of the visit, `YYYY-MM-DD`.
  TextColumn get day => text()();

  /// JSON of the visit.
  TextColumn get data => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Device settings that are not personal data and survive sign-out: the
/// cached company config and the language the rep picked (AXILR-99).
@DataClassName('AppSetting')
class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

/// The device's offline store (AXILR-97). Feature tasks add their own tables
/// here; personal data in it is cleared on sign-out.
@DriftDatabase(
  tables: [
    SyncOperations,
    SyncedRecords,
    SyncMeta,
    AppSettings,
    PlanDrafts,
    VisitRecords,
  ],
)
class SyncDatabase extends _$SyncDatabase {
  SyncDatabase(super.e);

  /// The on-device database file. The web options only apply to the
  /// development web preview (AXILR-161); the files live in `web/`.
  factory SyncDatabase.onDevice() => SyncDatabase(
    driftDatabase(
      name: 'axil_rep_field',
      web: DriftWebOptions(
        sqlite3Wasm: Uri.parse('sqlite3.wasm'),
        driftWorker: Uri.parse('drift_worker.js'),
      ),
    ),
  );

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.createTable(appSettings);
      if (from < 3) await m.createTable(planDrafts);
      if (from < 4) await m.createTable(visitRecords);
    },
  );

  /// Removes the rep's data; used on sign-out so the next user starts empty.
  /// [appSettings] stays: it holds no personal data.
  Future<void> clearAll() => transaction(() async {
    await delete(syncOperations).go();
    await delete(syncedRecords).go();
    await delete(syncMeta).go();
    await delete(planDrafts).go();
    await delete(visitRecords).go();
  });
}
