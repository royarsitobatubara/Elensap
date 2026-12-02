import 'package:app/core/app_color.dart';
import 'package:app/data/app_preferences.dart';
import 'package:app/data/elensap_database.dart';
import 'package:app/data/firebase_service.dart';
import 'package:app/data/model/device_model.dart';
import 'package:app/data/model/schedule_model.dart';
import 'package:app/presentation/widget/elensap_ambient_background.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AutomationScheduleScreen extends StatefulWidget {
  const AutomationScheduleScreen({super.key});

  @override
  State<AutomationScheduleScreen> createState() =>
      _AutomationScheduleScreenState();
}

class _AutomationScheduleScreenState extends State<AutomationScheduleScreen> {
  static const List<String> _dayLabels = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  String _userId = AppPreferences.userId;
  List<DeviceModel> _devices = [];
  List<ScheduleModel> _schedules = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    final activeAcc = await ElensapDatabase.instance.getActiveAccount();
    final resolvedUserId = activeAcc?.userId.trim().isNotEmpty == true
        ? activeAcc!.userId.trim()
        : AppPreferences.userId.trim();

    final localDevices = resolvedUserId.isNotEmpty
        ? await ElensapDatabase.instance.getDevicesByUser(resolvedUserId)
        : <DeviceModel>[];

    List<ScheduleModel> remoteSchedules = [];
    if (resolvedUserId.isNotEmpty) {
      try {
        remoteSchedules =
            await FirebaseService.instance.fetchSchedules(resolvedUserId);
      } catch (_) {}
    }

    if (!mounted) return;
    setState(() {
      _userId = resolvedUserId;
      _devices = localDevices;
      _schedules = remoteSchedules;
      _isLoading = false;
    });
  }

  void _showSnack(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? Colors.redAccent : AppColor.surface,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  String _formatTimeOfDay(TimeOfDay t) {
    final hh = t.hour.toString().padLeft(2, '0');
    final mm = t.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  TimeOfDay _parseTimeOfDay(String hhmm) {
    final parts = hhmm.split(':');
    final h = int.tryParse(parts.isNotEmpty ? parts[0] : '') ?? 18;
    final m = int.tryParse(parts.length > 1 ? parts[1] : '') ?? 0;
    return TimeOfDay(hour: h.clamp(0, 23), minute: m.clamp(0, 59));
  }

  String _formatDaysSummary(List<int> days) {
    final sorted = [...days]..sort();
    if (sorted.length == 7) return 'Every Day';
    if (sorted.length == 5 &&
        sorted.first == 1 &&
        sorted.last == 5) {
      return 'Weekdays';
    }
    if (sorted.length == 2 && sorted.contains(6) && sorted.contains(7)) {
      return 'Weekends';
    }
    return sorted.map((d) => _dayLabels[d - 1]).join(', ');
  }

  Future<void> _toggleSchedule(ScheduleModel item, bool value) async {
    final updated = item.copyWith(isEnabled: value);
    setState(() {
      final idx =
          _schedules.indexWhere((s) => s.idSchedule == item.idSchedule);
      if (idx != -1) _schedules[idx] = updated;
    });

    try {
      await FirebaseService.instance.saveSchedule(updated);
    } catch (_) {
      _showSnack('Failed to update schedule status.', isError: true);
    }
  }

  Future<void> _deleteSchedule(ScheduleModel item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColor.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
        title: const Text(
          'Delete Schedule?',
          style: TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          'Remove automatic ON/OFF schedule for "${item.deviceName}"?',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.7),
            fontSize: 13.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              'Cancel',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.65)),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            child: const Text(
              'Delete',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await FirebaseService.instance.deleteSchedule(
        userId: _userId,
        idSchedule: item.idSchedule,
      );
      if (!mounted) return;
      setState(() {
        _schedules.removeWhere((s) => s.idSchedule == item.idSchedule);
      });
      _showSnack('Schedule removed.');
    } catch (_) {
      _showSnack('Failed to delete schedule.', isError: true);
    }
  }

  Future<void> _openScheduleEditor({ScheduleModel? existing}) async {
    if (_devices.isEmpty) {
      _showSnack('Add a device first before creating a schedule.', isError: true);
      return;
    }

    DeviceModel selectedDevice = _devices.firstWhere(
      (d) => d.idDevice == existing?.idDevice,
      orElse: () => _devices.first,
    );
    TimeOfDay timeOn =
        existing != null ? _parseTimeOfDay(existing.timeOn) : const TimeOfDay(hour: 18, minute: 0);
    TimeOfDay timeOff =
        existing != null ? _parseTimeOfDay(existing.timeOff) : const TimeOfDay(hour: 6, minute: 0);
    final selectedDays = <int>{...(existing?.days ?? [1, 2, 3, 4, 5, 6, 7])};
    bool isSaving = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColor.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            Future<void> pickTime({required bool isOnTime}) async {
              final picked = await showTimePicker(
                context: ctx,
                initialTime: isOnTime ? timeOn : timeOff,
              );
              if (picked == null) return;
              setSheetState(() {
                if (isOnTime) {
                  timeOn = picked;
                } else {
                  timeOff = picked;
                }
              });
            }

            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                18,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    existing == null ? 'New Schedule' : 'Edit Schedule',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Device Dropdown
                  Text(
                    'Target Device',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.75),
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: AppColor.background.withValues(alpha: 0.75),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.08),
                      ),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<DeviceModel>(
                        value: selectedDevice,
                        isExpanded: true,
                        dropdownColor: AppColor.surface,
                        iconEnabledColor: AppColor.primary,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                        items: _devices.map((dev) {
                          return DropdownMenuItem<DeviceModel>(
                            value: dev,
                            child: Text(dev.nameDevice),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setSheetState(() => selectedDevice = val);
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Time ON & Time OFF Pickers
                  Row(
                    children: [
                      Expanded(
                        child: _TimePickerBox(
                          label: 'Turn ON',
                          timeText: _formatTimeOfDay(timeOn),
                          icon: Icons.power_settings_new_rounded,
                          accentColor: AppColor.primary,
                          onTap: () => pickTime(isOnTime: true),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _TimePickerBox(
                          label: 'Turn OFF',
                          timeText: _formatTimeOfDay(timeOff),
                          icon: Icons.power_off_rounded,
                          accentColor: Colors.orangeAccent,
                          onTap: () => pickTime(isOnTime: false),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Repeat Days
                  Text(
                    'Repeat Days',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.75),
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(7, (idx) {
                      final dayNum = idx + 1;
                      final active = selectedDays.contains(dayNum);
                      return GestureDetector(
                        onTap: () {
                          setSheetState(() {
                            if (active && selectedDays.length > 1) {
                              selectedDays.remove(dayNum);
                            } else {
                              selectedDays.add(dayNum);
                            }
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          width: 40,
                          height: 40,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: active
                                ? AppColor.primary.withValues(alpha: 0.16)
                                : AppColor.background.withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(11),
                            border: Border.all(
                              color: active
                                  ? AppColor.primary
                                  : Colors.white.withValues(alpha: 0.08),
                            ),
                          ),
                          child: Text(
                            _dayLabels[idx],
                            style: TextStyle(
                              color: active
                                  ? AppColor.primary
                                  : Colors.white.withValues(alpha: 0.65),
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 22),

                  // Save Button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: isSaving
                          ? null
                          : () async {
                              setSheetState(() => isSaving = true);
                              try {
                                final id = existing?.idSchedule ??
                                    'sched_${DateTime.now().millisecondsSinceEpoch}';
                                final model = ScheduleModel(
                                  idSchedule: id,
                                  userId: _userId,
                                  idDevice: selectedDevice.idDevice,
                                  deviceName: selectedDevice.nameDevice,
                                  timeOn: _formatTimeOfDay(timeOn),
                                  timeOff: _formatTimeOfDay(timeOff),
                                  days: selectedDays.toList()..sort(),
                                  isEnabled: existing?.isEnabled ?? true,
                                );

                                await FirebaseService.instance
                                    .saveSchedule(model);

                                if (!mounted) return;
                                setState(() {
                                  final idx = _schedules.indexWhere(
                                    (s) => s.idSchedule == id,
                                  );
                                  if (idx != -1) {
                                    _schedules[idx] = model;
                                  } else {
                                    _schedules.add(model);
                                  }
                                });

                                if (sheetCtx.mounted) {
                                  Navigator.of(sheetCtx).pop();
                                }
                                _showSnack('Schedule saved to Firebase.');
                              } catch (_) {
                                setSheetState(() => isSaving = false);
                                _showSnack(
                                  'Failed to save schedule.',
                                  isError: true,
                                );
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColor.primary,
                        foregroundColor: AppColor.surface,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: isSaving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: AppColor.surface,
                              ),
                            )
                          : const Text(
                              'Save Schedule',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.background,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openScheduleEditor(),
        backgroundColor: AppColor.primary,
        foregroundColor: AppColor.surface,
        icon: const Icon(Icons.add_alarm_rounded),
        label: const Text(
          'Add Schedule',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: ElensapAmbientBackground(
        child: SafeArea(
          child: Column(
            children: [
              // Top Bar
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => context.pop(),
                      style: IconButton.styleFrom(
                        backgroundColor: AppColor.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: Colors.white.withValues(alpha: 0.08),
                          ),
                        ),
                      ),
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'SMART TIMER',
                            style: TextStyle(
                              color: AppColor.primary,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1.2,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Automation Schedule',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Schedule List
              Expanded(
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColor.primary,
                        ),
                      )
                    : _schedules.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 32),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.schedule_rounded,
                                    size: 52,
                                    color: AppColor.primary.withValues(
                                      alpha: 0.55,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  const Text(
                                    'No Schedules Yet',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 17,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Tap "Add Schedule" below to automate when your devices turn ON and OFF.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.6),
                                      fontSize: 13.5,
                                      height: 1.45,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : ListView.separated(
                            physics: const ClampingScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
                            itemCount: _schedules.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final item = _schedules[index];
                              return GestureDetector(
                                onTap: () =>
                                    _openScheduleEditor(existing: item),
                                child: Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: AppColor.surface,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: item.isEnabled
                                          ? AppColor.primary.withValues(
                                              alpha: 0.3,
                                            )
                                          : Colors.white.withValues(
                                              alpha: 0.08,
                                            ),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              item.deviceName,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 15.5,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                          Switch(
                                            value: item.isEnabled,
                                            activeThumbColor: AppColor.primary,
                                            onChanged: (val) =>
                                                _toggleSchedule(item, val),
                                          ),
                                          IconButton(
                                            onPressed: () =>
                                                _deleteSchedule(item),
                                            icon: Icon(
                                              Icons.delete_outline_rounded,
                                              color: Colors.redAccent.withValues(
                                                alpha: 0.85,
                                              ),
                                              size: 20,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      Row(
                                        children: [
                                          _TimeBadge(
                                            label: 'ON',
                                            time: item.timeOn,
                                            color: AppColor.primary,
                                          ),
                                          const SizedBox(width: 10),
                                          _TimeBadge(
                                            label: 'OFF',
                                            time: item.timeOff,
                                            color: Colors.orangeAccent,
                                          ),
                                          const Spacer(),
                                          Text(
                                            _formatDaysSummary(item.days),
                                            style: TextStyle(
                                              color: Colors.white.withValues(
                                                alpha: 0.65,
                                              ),
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimePickerBox extends StatelessWidget {
  final String label;
  final String timeText;
  final IconData icon;
  final Color accentColor;
  final VoidCallback onTap;

  const _TimePickerBox({
    required this.label,
    required this.timeText,
    required this.icon,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColor.background.withValues(alpha: 0.75),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 16, color: accentColor),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.65),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              timeText,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimeBadge extends StatelessWidget {
  final String label;
  final String time;
  final Color color;

  const _TimeBadge({
    required this.label,
    required this.time,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            time,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}