import 'package:app/data/model/account_model.dart';
import 'package:app/data/model/device_model.dart';
import 'package:app/data/model/schedule_model.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class ElensapDatabase {
  ElensapDatabase._();
  static final ElensapDatabase instance = ElensapDatabase._();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'elensap_iot.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE accounts (
            user_id TEXT PRIMARY KEY,
            username TEXT NOT NULL,
            password TEXT,
            gender TEXT,
            is_active INTEGER NOT NULL DEFAULT 0
          )
        ''');

        await db.execute('''
          CREATE TABLE devices (
            id_device TEXT NOT NULL,
            user_id TEXT NOT NULL,
            name_device TEXT NOT NULL,
            room_id INTEGER NOT NULL,
            cat_id INTEGER NOT NULL,
            value REAL,
            is_on INTEGER NOT NULL DEFAULT 1,
            PRIMARY KEY (id_device, user_id)
          )
        ''');

        await db.execute('''
          CREATE TABLE IF NOT EXISTS schedules (
            id_schedule TEXT NOT NULL,
            user_id TEXT NOT NULL,
            id_device TEXT NOT NULL,
            device_name TEXT NOT NULL,
            time_on TEXT NOT NULL,
            time_off TEXT NOT NULL,
            days TEXT NOT NULL,
            is_enabled INTEGER NOT NULL DEFAULT 1,
            PRIMARY KEY (id_schedule, user_id)
          )
        ''');
      },
    );
  }

  // --- ACCOUNTS ---

  Future<void> upsertAccount(AccountModel account, {bool setActive = true}) async {
    final db = await database;
    await db.transaction((txn) async {
      if (setActive) {
        await txn.update('accounts', {'is_active': 0});
      }
      await txn.insert(
        'accounts',
        account.toMap()..['is_active'] = setActive ? 1 : (account.isActive ? 1 : 0),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
  }

  Future<AccountModel?> getActiveAccount() async {
    final db = await database;
    final rows = await db.query(
      'accounts',
      where: 'is_active = ?',
      whereArgs: [1],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return AccountModel.fromMap(rows.first);
  }

  Future<List<AccountModel>> getAllAccounts() async {
    final db = await database;
    final rows = await db.query('accounts', orderBy: 'is_active DESC, username ASC');
    return rows.map(AccountModel.fromMap).toList();
  }

  Future<void> switchActiveAccount(String userId) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.update('accounts', {'is_active': 0});
      await txn.update(
        'accounts',
        {'is_active': 1},
        where: 'user_id = ?',
        whereArgs: [userId],
      );
    });
  }

  // --- DEVICES ---

  Future<List<DeviceModel>> getDevicesByUser(String userId) async {
    final db = await database;
    final rows = await db.query(
      'devices',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'id_device ASC',
    );
    return rows.map(DeviceModel.fromMap).toList();
  }

  Future<void> upsertDevice(DeviceModel device) async {
    final db = await database;
    await db.insert(
      'devices',
      device.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> replaceUserDevices(String userId, List<DeviceModel> devices) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('devices', where: 'user_id = ?', whereArgs: [userId]);
      for (final device in devices) {
        await txn.insert(
          'devices',
          device.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  Future<void> deleteDevice(String userId, String idDevice) async {
    final db = await database;
    await db.delete(
      'devices',
      where: 'user_id = ? AND id_device = ?',
      whereArgs: [userId, idDevice],
    );
  }
  Future<void> clearAllData() async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('devices');
      await txn.delete('accounts');
    });
  }
  /// Logout: tandai semua akun nonaktif (is_active = 0), data akun & device tetap tersimpan untuk swap account
  Future<void> clearActiveSession() async {
    final db = await database;
    await db.update('accounts', {'is_active': 0});
  }

  Future<List<ScheduleModel>> getSchedulesByUser(String userId) async {
    final db = await database;
    final rows = await db.query(
      'schedules',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    return rows.map((row) {
      final rawDays = (row['days'] ?? '1,2,3,4,5,6,7').toString();
      final daysList = rawDays
          .split(',')
          .map((e) => int.tryParse(e.trim()))
          .whereType<int>()
          .toList();
      return ScheduleModel(
        idSchedule: row['id_schedule'].toString(),
        userId: row['user_id'].toString(),
        idDevice: row['id_device'].toString(),
        deviceName: row['device_name'].toString(),
        timeOn: row['time_on'].toString(),
        timeOff: row['time_off'].toString(),
        days: daysList.isEmpty ? [1, 2, 3, 4, 5, 6, 7] : daysList,
        isEnabled: (row['is_enabled'] as int? ?? 1) == 1,
      );
    }).toList();
  }

  Future<void> upsertSchedule(ScheduleModel item) async {
    final db = await database;
    await db.insert(
      'schedules',
      {
        'id_schedule': item.idSchedule,
        'user_id': item.userId,
        'id_device': item.idDevice,
        'device_name': item.deviceName,
        'time_on': item.timeOn,
        'time_off': item.timeOff,
        'days': item.days.join(','),
        'is_enabled': item.isEnabled ? 1 : 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> replaceUserSchedules(
    String userId,
    List<ScheduleModel> items,
  ) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('schedules', where: 'user_id = ?', whereArgs: [userId]);
      for (final item in items) {
        await txn.insert('schedules', {
          'id_schedule': item.idSchedule,
          'user_id': item.userId,
          'id_device': item.idDevice,
          'device_name': item.deviceName,
          'time_on': item.timeOn,
          'time_off': item.timeOff,
          'days': item.days.join(','),
          'is_enabled': item.isEnabled ? 1 : 0,
        });
      }
    });
  }

  Future<void> deleteScheduleLocal(String userId, String idSchedule) async {
    final db = await database;
    await db.delete(
      'schedules',
      where: 'user_id = ? AND id_schedule = ?',
      whereArgs: [userId, idSchedule],
    );
  }
}