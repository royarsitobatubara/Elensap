import 'dart:async';

import 'package:app/core/app_config.dart';
import 'package:app/data/elensap_database.dart';
import 'package:app/data/model/account_model.dart';
import 'package:app/data/model/device_model.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';

class DeviceSyncService {
  DeviceSyncService._();
  static final DeviceSyncService instance = DeviceSyncService._();

  final FirebaseDatabase _rtdb = AppConfig.databaseUrl.trim().isNotEmpty
    ? FirebaseDatabase.instanceFor(
        app: Firebase.app(),
        databaseURL: AppConfig.databaseUrl.trim(),
      )
    : FirebaseDatabase.instance;
  final List<StreamSubscription<DatabaseEvent>> _subs = [];

  DatabaseReference _devicesRef(String userId) => _rtdb.ref('$userId/devices');
  DatabaseReference _userRef(String userId) => _rtdb.ref('$userId/user');

  Map<dynamic, dynamic>? _asMap(Object? raw) {
    if (raw is Map) {
      return Map<dynamic, dynamic>.from(raw);
    }
    return null;
  }

  Future<void> stopListening() async {
    for (final sub in _subs) {
      await sub.cancel();
    }
    _subs.clear();
  }

  /// Login / ambil info user dari Firebase & simpan ke sqflite
  Future<AccountModel?> loginWithUserId(String userId) async {
    final cleanId = userId.trim();
    if (cleanId.isEmpty) return null;

    final snap = await _userRef(cleanId).get();
    final userMap = _asMap(snap.value);
    if (!snap.exists || userMap == null) return null;

    final account = AccountModel.fromFirebase(
      userId: cleanId,
      json: userMap,
      isActive: true,
    );
    await ElensapDatabase.instance.upsertAccount(account, setActive: true);
    await syncOnceFromServer(cleanId);
    return account;
  }

  /// Ambil snapshot awal sekali saat buka / ganti akun & simpan ke sqflite
  Future<void> syncOnceFromServer(String userId) async {
    final snap = await _devicesRef(userId).get();
    final devicesMap = _asMap(snap.value);
    if (!snap.exists || devicesMap == null) {
      await ElensapDatabase.instance.replaceUserDevices(userId, []);
      return;
    }

    final list = <DeviceModel>[];
    devicesMap.forEach((key, val) {
      final itemMap = _asMap(val);
      if (itemMap != null) {
        list.add(
          DeviceModel.fromJson(
            idDevice: key.toString(),
            userId: userId,
            json: itemMap,
          ),
        );
      }
    });

    await ElensapDatabase.instance.replaceUserDevices(userId, list);
  }

  /// Dengarkan perubahan real-time dari device/HP lain saja (child added/changed/removed)
  Future<void> startListening(
    String userId, {
    required Future<void> Function() onLocalDataUpdated,
  }) async {
    await stopListening();
    final ref = _devicesRef(userId);

    _subs.add(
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
        await onLocalDataUpdated();
      }),
    );

    _subs.add(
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
        await onLocalDataUpdated();
      }),
    );

    _subs.add(
      ref.onChildRemoved.listen((event) async {
        final key = event.snapshot.key;
        if (key == null) return;
        await ElensapDatabase.instance.deleteDevice(userId, key);
        await onLocalDataUpdated();
      }),
    );
  }

  Future<String> generateNextDeviceId(String userId) async {
    final existing = await ElensapDatabase.instance.getDevicesByUser(userId);
    int maxNum = 0;
    for (final d in existing) {
      final match = RegExp(r'^device_(\d+)$').firstMatch(d.idDevice);
      if (match != null) {
        final n = int.tryParse(match.group(1)!) ?? 0;
        if (n > maxNum) maxNum = n;
      }
    }
    return 'device_${maxNum + 1}';
  }

  Future<void> saveDevice(DeviceModel device) async {
    await _devicesRef(device.userId).child(device.idDevice).set(device.toJson());
    await ElensapDatabase.instance.upsertDevice(device);
  }

  Future<void> deleteDevice(String userId, String idDevice) async {
    await _devicesRef(userId).child(idDevice).remove();
    await ElensapDatabase.instance.deleteDevice(userId, idDevice);
  }
}