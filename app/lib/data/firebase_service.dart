import 'dart:async';
import 'dart:math';

import 'package:app/core/app_config.dart';
import 'package:app/data/elensap_database.dart';
import 'package:app/data/model/account_model.dart';
import 'package:app/data/model/device_model.dart';
import 'package:app/data/model/schedule_model.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';

class FirebaseService {
  FirebaseService._();
  static final FirebaseService instance = FirebaseService._();

  bool _initialized = false;
  FirebaseDatabase? _database;
  final List<StreamSubscription<DatabaseEvent>> _deviceSubs = [];

  FirebaseDatabase get database {
    if (_database != null) return _database!;
    final url = AppConfig.databaseUrl.trim();
    _database = url.isNotEmpty
        ? FirebaseDatabase.instanceFor(app: Firebase.app(), databaseURL: url)
        : FirebaseDatabase.instance;
    return _database!;
  }
Future<AccountModel> updateUserProfile({
    required String userId,
    required String username,
    required String password,
    String gender = '',
    bool isActive = true,
  }) async {
    final cleanUserId = userId.trim();
    final cleanUsername = username.trim();

    await _userNodeRef(cleanUserId).update({
      'username': cleanUsername,
      'password': password,
      if (gender.trim().isNotEmpty) 'gender': gender.trim(),
    });

    final updatedAccount = AccountModel(
      userId: cleanUserId,
      username: cleanUsername,
      password: password,
      gender: gender.trim(),
      isActive: isActive,
    );

    await ElensapDatabase.instance.upsertAccount(
      updatedAccount,
      setActive: isActive,
    );

    return updatedAccount;
  }
  /// Panggil sekali di main() sebelum runApp()
  Future<void> init() async {
    if (_initialized) return;

    await Firebase.initializeApp(
      options: FirebaseOptions(
        apiKey: AppConfig.apiKey,
        appId: AppConfig.appId,
        messagingSenderId: AppConfig.messagingSenderI,
        projectId: AppConfig.projectId,
        authDomain: AppConfig.authDomain,
        databaseURL: AppConfig.databaseUrl,
        storageBucket: AppConfig.storageBucket,
      ),
    );

    _database = null;
    _initialized = true;
  }

  DatabaseReference _rootRef() => database.ref();
  DatabaseReference _userNodeRef(String userId) => database.ref('$userId/user');
  DatabaseReference _devicesNodeRef(String userId) => database.ref('$userId/devices');
  DatabaseReference _deviceItemRef(String userId, String idDevice) =>
      database.ref('$userId/devices/$idDevice');

  Map<dynamic, dynamic>? _asMap(Object? raw) {
    if (raw is Map) {
      return Map<dynamic, dynamic>.from(raw);
    }
    return null;
  }

  /// Login berdasarkan username (atau userId) + password ke Firebase Realtime Database
  Future<AccountModel?> signIn({
    required String identifier,
    required String password,
  }) async {
    final cleanId = identifier.trim();
    if (cleanId.isEmpty || password.isEmpty) return null;

    final snap = await _rootRef().get();
    final rootMap = _asMap(snap.value);
    if (!snap.exists || rootMap == null) return null;

    final needle = cleanId.toLowerCase();

    for (final entry in rootMap.entries) {
      final userId = entry.key.toString();
      final nodeMap = _asMap(entry.value);
      final userMap = _asMap(nodeMap?['user']);
      if (userMap == null) continue;

      final storedUsername = (userMap['username'] ?? '').toString().trim();
      final storedPassword = (userMap['password'] ?? '').toString();
      final storedGender = (userMap['gender'] ?? '').toString();

      final isMatch =
          userId.toLowerCase() == needle ||
          storedUsername.toLowerCase() == needle;

      if (isMatch && storedPassword == password) {
        final account = AccountModel(
          userId: userId,
          username: storedUsername.isNotEmpty ? storedUsername : userId,
          password: storedPassword,
          gender: storedGender,
          isActive: true,
        );

        await ElensapDatabase.instance.upsertAccount(account, setActive: true);
        await syncDevicesOnce(userId);
        return account;
      }
    }

    return null;
  }

  /// Registrasi akun baru ke Firebase Realtime Database & simpan ke sqflite
/// Generate userId: 3 huruf awal username (uppercase) + 4 digit angka acak
  Future<String> generateUserId(String username) async {
    final cleanedLetters =
        username.trim().toUpperCase().replaceAll(RegExp(r'[^A-Z]'), '');
    final prefix = cleanedLetters.padRight(3, 'X').substring(0, 3);
    final rand = Random.secure();

    for (int attempt = 0; attempt < 20; attempt++) {
      final fourDigits = (rand.nextInt(9000) + 1000).toString();
      final candidate = '$prefix$fourDigits';
      final snap = await database.ref(candidate).get();
      if (!snap.exists) {
        return candidate;
      }
    }

    final fallbackDigits = (DateTime.now().millisecondsSinceEpoch % 9000 + 1000)
        .toString();
    return '$prefix$fallbackDigits';
  }

  /// Registrasi akun baru ke Firebase Realtime Database & simpan ke sqflite
  Future<AccountModel> signUp({
    required String username,
    required String password,
    String gender = '',
  }) async {
    final cleanUsername = username.trim();
    final userId = await generateUserId(cleanUsername);

    final userPayload = {
      'username': cleanUsername,
      'password': password,
      'gender': gender.trim(),
    };

    await _userNodeRef(userId).set(userPayload);

    final account = AccountModel(
      userId: userId,
      username: cleanUsername,
      password: password,
      gender: gender.trim(),
      isActive: true,
    );

    await ElensapDatabase.instance.upsertAccount(account, setActive: true);
    return account;
  }

  /// Ambil data user tertentu dari Firebase
  Future<AccountModel?> fetchUser(String userId) async {
    final cleanUserId = userId.trim();
    if (cleanUserId.isEmpty) return null;

    final snap = await _userNodeRef(cleanUserId).get();
    final userMap = _asMap(snap.value);
    if (!snap.exists || userMap == null) return null;

    return AccountModel.fromFirebase(
      userId: cleanUserId,
      json: userMap,
      isActive: true,
    );
  }

  /// Sinkronisasi awal daftar device user sekali ke sqflite
  Future<void> syncDevicesOnce(String userId) async {
    final snap = await _devicesNodeRef(userId).get();
    final devicesMap = _asMap(snap.value);

    if (!snap.exists || devicesMap == null) {
      await ElensapDatabase.instance.replaceUserDevices(userId, []);
      return;
    }

    final parsed = <DeviceModel>[];
    devicesMap.forEach((key, val) {
      final itemMap = _asMap(val);
      if (itemMap != null) {
        parsed.add(
          DeviceModel.fromJson(
            idDevice: key.toString(),
            userId: userId,
            json: itemMap,
          ),
        );
      }
    });

    await ElensapDatabase.instance.replaceUserDevices(userId, parsed);
  }

  Future<void> listenDevices(
    String userId, {
    required Future<void> Function() onUpdated,
  }) async {
    await stopListenDevices();
    final ref = _devicesNodeRef(userId);

    _deviceSubs.add(
      ref.onChildAdded.listen((event) async {
        final key = event.snapshot.key;
        final itemMap = _asMap(event.snapshot.value);
        if (key == null || itemMap == null) return;

        final device = DeviceModel.fromJson(
          idDevice: key,
          userId: userId,
          json: itemMap,
        );
        await ElensapDatabase.instance.upsertDevice(device);
        await onUpdated();
      }),
    );

    _deviceSubs.add(
      ref.onChildChanged.listen((event) async {
        final key = event.snapshot.key;
        final itemMap = _asMap(event.snapshot.value);
        if (key == null || itemMap == null) return;

        final device = DeviceModel.fromJson(
          idDevice: key,
          userId: userId,
          json: itemMap,
        );
        await ElensapDatabase.instance.upsertDevice(device);
        await onUpdated();
      }),
    );

    _deviceSubs.add(
      ref.onChildRemoved.listen((event) async {
        final key = event.snapshot.key;
        if (key == null) return;

        await ElensapDatabase.instance.deleteDevice(userId, key);
        await onUpdated();
      }),
    );
  }

  Future<void> stopListenDevices() async {
    for (final sub in _deviceSubs) {
      await sub.cancel();
    }
    _deviceSubs.clear();
  }

  Future<String> nextDeviceId(String userId) async {
    final existing = await ElensapDatabase.instance.getDevicesByUser(userId);
    int maxIndex = 0;

    for (final d in existing) {
      final match = RegExp(r'^device_(\d+)$').firstMatch(d.idDevice);
      if (match != null) {
        final numVal = int.tryParse(match.group(1)!) ?? 0;
        if (numVal > maxIndex) maxIndex = numVal;
      }
    }

    return 'device_${maxIndex + 1}';
  }

  /// Tambah / edit / toggle device ke Firebase & sqflite
  Future<void> saveDevice(DeviceModel device) async {
    await _deviceItemRef(device.userId, device.idDevice).set(device.toJson());
    await ElensapDatabase.instance.upsertDevice(device);
  }

  /// Hapus device dari Firebase & sqflite
  Future<void> deleteDevice({
    required String userId,
    required String idDevice,
  }) async {
    await _deviceItemRef(userId, idDevice).remove();
    await ElensapDatabase.instance.deleteDevice(userId, idDevice);
  }

  /// Hapus seluruh device milik user dari Firebase & sqflite
  Future<void> deleteAllUserDevices(String userId) async {
    await _devicesNodeRef(userId).remove();
    await ElensapDatabase.instance.replaceUserDevices(userId, []);
  }

  /// Hapus node user beserta devices-nya di Firebase
  Future<void> deleteUserAccount(String userId) async {
    await stopListenDevices();
    await database.ref(userId).remove();
  }
  DatabaseReference _schedulesNodeRef(String userId) =>
      database.ref('$userId/schedules');

  Future<List<ScheduleModel>> fetchSchedules(String userId) async {
    final snap = await _schedulesNodeRef(userId).get();
    final map = _asMap(snap.value);
    if (!snap.exists || map == null) return [];

    final list = <ScheduleModel>[];
    map.forEach((key, val) {
      final item = _asMap(val);
      if (item != null) {
        list.add(
          ScheduleModel.fromJson(
            idSchedule: key.toString(),
            userId: userId,
            json: item,
          ),
        );
      }
    });
    return list;
  }

  Future<void> saveSchedule(ScheduleModel schedule) async {
    await _schedulesNodeRef(schedule.userId)
        .child(schedule.idSchedule)
        .set(schedule.toJson());
  }

  Future<void> deleteSchedule({
    required String userId,
    required String idSchedule,
  }) async {
    await _schedulesNodeRef(userId).child(idSchedule).remove();
  }
}