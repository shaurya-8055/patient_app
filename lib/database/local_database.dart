import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';
import 'package:sqlite3_flutter_libs/sqlite3_flutter_libs.dart';

import 'tables.dart';

part 'local_database.g.dart';

/// Local SQLite database for offline-first architecture
@DriftDatabase(
  tables: [
    LocalPatientProfiles,
    LocalDoctors,
    LocalAppointments,
    LocalHealthRecords,
    SyncOperations,
    LocalAppSettings,
  ],
)
class LocalDatabase extends _$LocalDatabase {
  LocalDatabase() : super(_openConnection());

  // Test constructor for in-memory database
  LocalDatabase.test() : super(NativeDatabase.memory(logStatements: true));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (details) async {
      // Enable foreign keys
      await customStatement('PRAGMA foreign_keys = ON');

      // Create indexes for better performance
      await _createIndexes();
    },
    onCreate: (Migrator m) async {
      await m.createAll();
      await _createIndexes();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      // Handle database migrations here
      if (from < 2) {
        // Example migration for version 2
        // await m.addColumn(localPatientProfiles, localPatientProfiles.newColumn);
      }
    },
  );

  /// Create database indexes for performance optimization
  Future<void> _createIndexes() async {
    // Patient profiles indexes
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_patient_profiles_email ON local_patient_profiles(email)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_patient_profiles_sync ON local_patient_profiles(is_synced, last_sync_at)',
    );

    // Doctors indexes
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_doctors_specialization ON local_doctors(specialization)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_doctors_availability ON local_doctors(is_available, is_online)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_doctors_sync ON local_doctors(is_synced, last_sync_at)',
    );

    // Appointments indexes
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_appointments_patient ON local_appointments(patient_id)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_appointments_doctor ON local_appointments(doctor_id)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_appointments_date ON local_appointments(appointment_date)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_appointments_status ON local_appointments(status)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_appointments_sync ON local_appointments(is_synced, last_sync_at)',
    );

    // Health records indexes
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_health_records_patient ON local_health_records(patient_id)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_health_records_type ON local_health_records(record_type)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_health_records_date ON local_health_records(record_date DESC)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_health_records_sync ON local_health_records(is_synced, last_sync_at)',
    );

    // Sync operations indexes
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_sync_operations_table ON sync_operations(table_name)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_sync_operations_completed ON sync_operations(is_completed)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_sync_operations_retry ON sync_operations(retry_count, last_retry_at)',
    );
  }

  // ==========================================
  // PATIENT PROFILES QUERIES
  // ==========================================

  /// Get patient profile by ID
  Future<LocalPatientProfile?> getPatientProfile(String id) {
    return (select(localPatientProfiles)
          ..where((p) => p.id.equals(id) & p.pendingDelete.equals(false)))
        .getSingleOrNull();
  }

  /// Get all patient profiles
  Future<List<LocalPatientProfile>> getAllPatientProfiles() {
    return (select(localPatientProfiles)
          ..where((p) => p.pendingDelete.equals(false))
          ..orderBy([(p) => OrderingTerm.desc(p.updatedAt)]))
        .get();
  }

  /// Insert or update patient profile
  Future<void> upsertPatientProfile(LocalPatientProfile profile) {
    return into(localPatientProfiles).insertOnConflictUpdate(profile);
  }

  /// Mark patient profile for deletion
  Future<void> markPatientProfileForDeletion(String id) {
    return (update(localPatientProfiles)..where((p) => p.id.equals(id))).write(
      LocalPatientProfilesCompanion(
        pendingDelete: const Value(true),
        updatedAt: Value(DateTime.now()),
        isSynced: const Value(false),
      ),
    );
  }

  /// Get unsynced patient profiles
  Future<List<LocalPatientProfile>> getUnsyncedPatientProfiles() {
    return (select(
      localPatientProfiles,
    )..where((p) => p.isSynced.equals(false))).get();
  }

  // ==========================================
  // DOCTORS QUERIES
  // ==========================================

  /// Get doctor by ID
  Future<LocalDoctor?> getDoctor(String id) {
    return (select(localDoctors)
          ..where((d) => d.id.equals(id) & d.pendingDelete.equals(false)))
        .getSingleOrNull();
  }

  /// Get all doctors
  Future<List<LocalDoctor>> getAllDoctors() {
    return (select(localDoctors)
          ..where((d) => d.pendingDelete.equals(false))
          ..orderBy([(d) => OrderingTerm.desc(d.rating)]))
        .get();
  }

  /// Get doctors by specialization
  Future<List<LocalDoctor>> getDoctorsBySpecialization(String specialization) {
    return (select(localDoctors)
          ..where(
            (d) =>
                d.specialization.like('%$specialization%') &
                d.pendingDelete.equals(false),
          )
          ..orderBy([(d) => OrderingTerm.desc(d.rating)]))
        .get();
  }

  /// Get available doctors
  Future<List<LocalDoctor>> getAvailableDoctors() {
    return (select(localDoctors)
          ..where(
            (d) => d.isAvailable.equals(true) & d.pendingDelete.equals(false),
          )
          ..orderBy([(d) => OrderingTerm.desc(d.rating)]))
        .get();
  }

  /// Insert or update doctor
  Future<void> upsertDoctor(LocalDoctor doctor) {
    return into(localDoctors).insertOnConflictUpdate(doctor);
  }

  /// Get unsynced doctors
  Future<List<LocalDoctor>> getUnsyncedDoctors() {
    return (select(localDoctors)..where((d) => d.isSynced.equals(false))).get();
  }

  // ==========================================
  // APPOINTMENTS QUERIES
  // ==========================================

  /// Get appointment by ID
  Future<LocalAppointment?> getAppointment(String id) {
    return (select(localAppointments)
          ..where((a) => a.id.equals(id) & a.pendingDelete.equals(false)))
        .getSingleOrNull();
  }

  /// Get appointments for patient
  Future<List<LocalAppointment>> getPatientAppointments(String patientId) {
    return (select(localAppointments)
          ..where(
            (a) =>
                a.patientId.equals(patientId) & a.pendingDelete.equals(false),
          )
          ..orderBy([(a) => OrderingTerm.desc(a.appointmentDate)]))
        .get();
  }

  /// Get appointments for doctor
  Future<List<LocalAppointment>> getDoctorAppointments(String doctorId) {
    return (select(localAppointments)
          ..where(
            (a) => a.doctorId.equals(doctorId) & a.pendingDelete.equals(false),
          )
          ..orderBy([(a) => OrderingTerm.asc(a.appointmentDate)]))
        .get();
  }

  /// Get upcoming appointments
  Future<List<LocalAppointment>> getUpcomingAppointments(String patientId) {
    final now = DateTime.now();
    return (select(localAppointments)
          ..where(
            (a) =>
                a.patientId.equals(patientId) &
                a.appointmentDate.isBiggerThanValue(now) &
                a.status.isNotIn(['cancelled', 'completed']) &
                a.pendingDelete.equals(false),
          )
          ..orderBy([(a) => OrderingTerm.asc(a.appointmentDate)]))
        .get();
  }

  /// Insert or update appointment
  Future<void> upsertAppointment(LocalAppointment appointment) {
    return into(localAppointments).insertOnConflictUpdate(appointment);
  }

  /// Mark appointment for deletion
  Future<void> markAppointmentForDeletion(String id) {
    return (update(localAppointments)..where((a) => a.id.equals(id))).write(
      LocalAppointmentsCompanion(
        pendingDelete: const Value(true),
        updatedAt: Value(DateTime.now()),
        isSynced: const Value(false),
      ),
    );
  }

  /// Get unsynced appointments
  Future<List<LocalAppointment>> getUnsyncedAppointments() {
    return (select(
      localAppointments,
    )..where((a) => a.isSynced.equals(false))).get();
  }

  // ==========================================
  // HEALTH RECORDS QUERIES
  // ==========================================

  /// Get health record by ID
  Future<LocalHealthRecord?> getHealthRecord(String id) {
    return (select(localHealthRecords)
          ..where((h) => h.id.equals(id) & h.pendingDelete.equals(false)))
        .getSingleOrNull();
  }

  /// Get health records for patient
  Future<List<LocalHealthRecord>> getPatientHealthRecords(String patientId) {
    return (select(localHealthRecords)
          ..where(
            (h) =>
                h.patientId.equals(patientId) & h.pendingDelete.equals(false),
          )
          ..orderBy([(h) => OrderingTerm.desc(h.recordDate)]))
        .get();
  }

  /// Get health records by type
  Future<List<LocalHealthRecord>> getHealthRecordsByType(
    String patientId,
    String recordType,
  ) {
    return (select(localHealthRecords)
          ..where(
            (h) =>
                h.patientId.equals(patientId) &
                h.recordType.equals(recordType) &
                h.pendingDelete.equals(false),
          )
          ..orderBy([(h) => OrderingTerm.desc(h.recordDate)]))
        .get();
  }

  /// Insert or update health record
  Future<void> upsertHealthRecord(LocalHealthRecord record) {
    return into(localHealthRecords).insertOnConflictUpdate(record);
  }

  /// Mark health record for deletion
  Future<void> markHealthRecordForDeletion(String id) {
    return (update(localHealthRecords)..where((h) => h.id.equals(id))).write(
      LocalHealthRecordsCompanion(
        pendingDelete: const Value(true),
        updatedAt: Value(DateTime.now()),
        isSynced: const Value(false),
      ),
    );
  }

  /// Get unsynced health records
  Future<List<LocalHealthRecord>> getUnsyncedHealthRecords() {
    return (select(
      localHealthRecords,
    )..where((h) => h.isSynced.equals(false))).get();
  }

  // ==========================================
  // SYNC OPERATIONS QUERIES
  // ==========================================

  /// Add sync operation
  Future<void> addSyncOperation({
    required String tableName,
    required String recordId,
    required String operation,
    String? data,
  }) {
    return into(syncOperations).insert(
      SyncOperationsCompanion(
        tableNameColumn: Value(tableName),
        recordId: Value(recordId),
        operation: Value(operation),
        data: Value(data),
        createdAt: Value(DateTime.now()),
      ),
    );
  }

  /// Get pending sync operations
  Future<List<SyncOperation>> getPendingSyncOperations() {
    return (select(syncOperations)
          ..where((s) => s.isCompleted.equals(false))
          ..orderBy([(s) => OrderingTerm.asc(s.createdAt)]))
        .get();
  }

  /// Mark sync operation as completed
  Future<void> markSyncOperationCompleted(int id) {
    return (update(syncOperations)..where((s) => s.id.equals(id))).write(
      SyncOperationsCompanion(isCompleted: const Value(true)),
    );
  }

  /// Update sync operation retry
  Future<void> updateSyncOperationRetry(int id, String errorMessage) async {
    final currentOp = await (select(
      syncOperations,
    )..where((s) => s.id.equals(id))).getSingle();
    await (update(syncOperations)..where((s) => s.id.equals(id))).write(
      SyncOperationsCompanion(
        retryCount: Value(currentOp.retryCount + 1),
        lastRetryAt: Value(DateTime.now()),
        errorMessage: Value(errorMessage),
      ),
    );
  }

  /// Clear completed sync operations
  Future<void> clearCompletedSyncOperations() {
    return (delete(
      syncOperations,
    )..where((s) => s.isCompleted.equals(true))).go();
  }

  // ==========================================
  // APP SETTINGS QUERIES
  // ==========================================

  /// Get app setting by key
  Future<LocalAppSetting?> getAppSetting(String key) {
    return (select(
      localAppSettings,
    )..where((s) => s.key.equals(key))).getSingleOrNull();
  }

  /// Set app setting
  Future<void> setAppSetting(String key, String value) {
    return into(localAppSettings).insertOnConflictUpdate(
      LocalAppSettingsCompanion(
        key: Value(key),
        value: Value(value),
        updatedAt: Value(DateTime.now()),
        isSynced: const Value(false),
      ),
    );
  }

  /// Get unsynced app settings
  Future<List<LocalAppSetting>> getUnsyncedAppSettings() {
    return (select(
      localAppSettings,
    )..where((s) => s.isSynced.equals(false))).get();
  }

  // ==========================================
  // UTILITY METHODS
  // ==========================================

  /// Clear all data (for logout)
  Future<void> clearAllData() async {
    await delete(localPatientProfiles).go();
    await delete(localDoctors).go();
    await delete(localAppointments).go();
    await delete(localHealthRecords).go();
    await delete(syncOperations).go();
    await delete(localAppSettings).go();
  }

  /// Get database file size
  Future<int> getDatabaseSize() async {
    final file = File(await _getDatabasePath());
    if (await file.exists()) {
      return await file.length();
    }
    return 0;
  }

  /// Vacuum database (optimize storage)
  Future<void> vacuumDatabase() async {
    await customStatement('VACUUM');
  }
}

/// Get database file path
Future<String> _getDatabasePath() async {
  final dbFolder = await getApplicationDocumentsDirectory();
  return p.join(dbFolder.path, 'telemed_local.db');
}

/// Open database connection
LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    // Make sure the sqlite3 library is available
    if (Platform.isAndroid) {
      await applyWorkaroundToOpenSqlite3OnOldAndroidVersions();
    }

    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'telemed_local.db'));

    // Make sqlite3 pick a more suitable location for temporary files
    sqlite3.tempDirectory = (await getTemporaryDirectory()).path;

    return NativeDatabase.createInBackground(file, logStatements: true);
  });
}
