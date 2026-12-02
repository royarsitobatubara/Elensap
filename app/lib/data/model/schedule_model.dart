class ScheduleModel {
  final String idSchedule;
  final String userId;
  final String idDevice;
  final String deviceName;
  final String timeOn; // format "HH:mm"
  final String timeOff; // format "HH:mm"
  final List<int> days; // 1 = Mon ... 7 = Sun
  final bool isEnabled;

  const ScheduleModel({
    required this.idSchedule,
    required this.userId,
    required this.idDevice,
    required this.deviceName,
    required this.timeOn,
    required this.timeOff,
    required this.days,
    this.isEnabled = true,
  });

  ScheduleModel copyWith({
    String? idSchedule,
    String? userId,
    String? idDevice,
    String? deviceName,
    String? timeOn,
    String? timeOff,
    List<int>? days,
    bool? isEnabled,
  }) {
    return ScheduleModel(
      idSchedule: idSchedule ?? this.idSchedule,
      userId: userId ?? this.userId,
      idDevice: idDevice ?? this.idDevice,
      deviceName: deviceName ?? this.deviceName,
      timeOn: timeOn ?? this.timeOn,
      timeOff: timeOff ?? this.timeOff,
      days: days ?? this.days,
      isEnabled: isEnabled ?? this.isEnabled,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_device': idDevice,
      'device_name': deviceName,
      'time_on': timeOn,
      'time_off': timeOff,
      'days': days,
      'is_enabled': isEnabled ? 1 : 0,
    };
  }

  factory ScheduleModel.fromJson({
    required String idSchedule,
    required String userId,
    required Map<dynamic, dynamic> json,
  }) {
    final rawDays = json['days'];
    final parsedDays = <int>[];
    if (rawDays is List) {
      for (final d in rawDays) {
        final v = int.tryParse(d.toString());
        if (v != null && v >= 1 && v <= 7) parsedDays.add(v);
      }
    }

    final enabledRaw = json['is_enabled'];
    final enabled = enabledRaw == true || enabledRaw == 1 || enabledRaw == '1';

    return ScheduleModel(
      idSchedule: idSchedule,
      userId: userId,
      idDevice: (json['id_device'] ?? '').toString(),
      deviceName: (json['device_name'] ?? 'Smart Device').toString(),
      timeOn: (json['time_on'] ?? '18:00').toString(),
      timeOff: (json['time_off'] ?? '06:00').toString(),
      days: parsedDays.isEmpty ? [1, 2, 3, 4, 5, 6, 7] : parsedDays,
      isEnabled: enabled,
    );
  }
}