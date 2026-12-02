class DeviceModel {
  final String idDevice;
  final String userId;
  final String nameDevice;
  final int roomId;
  final int catId;
  final num? value;
  final int isOn;

  const DeviceModel({
    required this.idDevice,
    required this.userId,
    required this.nameDevice,
    required this.roomId,
    required this.catId,
    this.value,
    this.isOn = 1,
  });

  bool get isActive => isOn == 1;
  bool get hasSensorValue => value != null;

  DeviceModel copyWith({
    String? idDevice,
    String? userId,
    String? nameDevice,
    int? roomId,
    int? catId,
    num? value,
    int? isOn,
  }) {
    return DeviceModel(
      idDevice: idDevice ?? this.idDevice,
      userId: userId ?? this.userId,
      nameDevice: nameDevice ?? this.nameDevice,
      roomId: roomId ?? this.roomId,
      catId: catId ?? this.catId,
      value: value ?? this.value,
      isOn: isOn ?? this.isOn,
    );
  }

  /// Dari Firebase Realtime Database: `<userId>/devices/<idDevice>`
  factory DeviceModel.fromJson({
    required String idDevice,
    required String userId,
    required Map<dynamic, dynamic> json,
  }) {
    final rawValue = json['value'];
    final num? parsedValue = rawValue is num
        ? rawValue
        : (rawValue is String ? num.tryParse(rawValue) : null);

    final rawIsOn = json['isOn'];
    final int parsedIsOn = rawIsOn is int
        ? rawIsOn
        : (rawIsOn is bool ? (rawIsOn ? 1 : 0) : 1);

    return DeviceModel(
      idDevice: idDevice,
      userId: userId,
      nameDevice: (json['name'] ?? '').toString(),
      catId: (json['cat'] as num?)?.toInt() ?? 1,
      roomId: (json['room'] as num?)?.toInt() ?? 1,
      value: parsedValue,
      isOn: parsedIsOn,
    );
  }

  /// Ke Firebase Realtime Database
  Map<String, dynamic> toJson() {
    return {
      'name': nameDevice,
      'cat': catId,
      'room': roomId,
      'value': value,
      'isOn': isOn,
    };
  }

  /// Dari sqflite
  factory DeviceModel.fromMap(Map<String, dynamic> map) {
    return DeviceModel(
      idDevice: map['id_device'] as String,
      userId: map['user_id'] as String,
      nameDevice: map['name_device'] as String,
      roomId: map['room_id'] as int,
      catId: map['cat_id'] as int,
      value: map['value'] as num?,
      isOn: (map['is_on'] as int?) ?? 1,
    );
  }

  /// Ke sqflite
  Map<String, dynamic> toMap() {
    return {
      'id_device': idDevice,
      'user_id': userId,
      'name_device': nameDevice,
      'room_id': roomId,
      'cat_id': catId,
      'value': value,
      'is_on': isOn,
    };
  }
}