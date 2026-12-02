import 'package:app/core/app_color.dart';
import 'package:app/core/app_router.dart';
import 'package:app/data/list/category_list.dart';
import 'package:app/data/list/room_list.dart';
import 'package:app/data/model/device_model.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class DeviceGridSection extends StatelessWidget {
  final List<DeviceModel> devices;
  final int selectedRoomId;
  final ValueChanged<DeviceModel> onToggleDevice;
  final ValueChanged<DeviceModel> onEditDevice;
  final ValueChanged<DeviceModel> onDeleteDevice;

  const DeviceGridSection({
    super.key,
    required this.devices,
    required this.selectedRoomId,
    required this.onToggleDevice,
    required this.onEditDevice,
    required this.onDeleteDevice,
  });

  List<DeviceModel> get _filteredDevices {
    if (selectedRoomId == 1) return devices;
    return devices
        .where((d) => d.roomId == selectedRoomId || d.roomId == 1)
        .toList();
  }

  IconData _resolveCategoryIcon(int catId) {
    for (final cat in categoryList) {
      if (cat.idCat == catId) return cat.iconCat;
    }
    return Icons.devices_other_rounded;
  }

  String _resolveRoomName(int roomId) {
    for (final room in roomList) {
      if (room.idRoom == roomId) return room.nameRoom;
    }
    return 'All';
  }

  Future<void> _confirmDelete(BuildContext context, DeviceModel device) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColor.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
        title: const Text(
          'Delete Device?',
          style: TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          'Remove "${device.nameDevice}" from your device list?',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.7),
            fontSize: 13.5,
            height: 1.45,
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
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text(
              'Delete',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      onDeleteDevice(device);
    }
  }

  Widget _buildEmptyState(BuildContext context) {
    final isAllRoom = selectedRoomId == 1;
    final roomName = _resolveRoomName(selectedRoomId);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 34, horizontal: 22),
      decoration: BoxDecoration(
        color: AppColor.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AppColor.primary.withValues(alpha: 0.16),
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColor.primary.withValues(alpha: 0.12),
              border: Border.all(
                color: AppColor.primary.withValues(alpha: 0.28),
              ),
            ),
            child: const Icon(
              Icons.devices_other_rounded,
              size: 28,
              color: AppColor.primary,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            isAllRoom ? 'No Devices Found' : 'No Devices in $roomName',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            isAllRoom
                ? 'You haven’t added any smart devices yet. Tap below to add your first device.'
                : 'There are no devices assigned to $roomName yet.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.55),
              fontSize: 12.5,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: () => context.push(AppRouter.add),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColor.primary,
              side: BorderSide(
                color: AppColor.primary.withValues(alpha: 0.55),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(13),
              ),
            ),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text(
              'Add Device',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _filteredDevices;
    final activeCount = items.where((d) => d.isActive).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const Text(
                  'Devices',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2.5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColor.primary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColor.primary.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Text(
                    '${items.length}',
                    style: const TextStyle(
                      color: AppColor.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            Text(
              '$activeCount active',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.55),
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Grid / Empty State
        if (items.isEmpty)
          _buildEmptyState(context)
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.96,
            ),
            itemBuilder: (context, index) {
              final device = items[index];
              final isOn = device.isActive;

              return AnimatedContainer(
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColor.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isOn
                        ? AppColor.primary.withValues(alpha: 0.52)
                        : Colors.white.withValues(alpha: 0.08),
                    width: isOn ? 1.4 : 1.0,
                  ),
                  boxShadow: isOn
                      ? [
                          BoxShadow(
                            color: AppColor.primary.withValues(alpha: 0.12),
                            blurRadius: 16,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : null,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Top Row: Icon Kategori + Menu Edit/Delete
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 240),
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isOn
                                ? AppColor.primary.withValues(alpha: 0.16)
                                : Colors.white.withValues(alpha: 0.06),
                          ),
                          child: Icon(
                            _resolveCategoryIcon(device.catId),
                            size: 20,
                            color: isOn
                                ? AppColor.primary
                                : Colors.white.withValues(alpha: 0.55),
                          ),
                        ),
                        PopupMenuButton<String>(
                          padding: EdgeInsets.zero,
                          iconSize: 19,
                          color: AppColor.background,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(
                              color: Colors.white.withValues(alpha: 0.1),
                            ),
                          ),
                          icon: Icon(
                            Icons.more_vert_rounded,
                            color: Colors.white.withValues(alpha: 0.6),
                          ),
                          onSelected: (action) {
                            if (action == 'edit') {
                              onEditDevice(device);
                            } else if (action == 'delete') {
                              _confirmDelete(context, device);
                            }
                          },
                          itemBuilder: (context) => [
                            const PopupMenuItem(
                              value: 'edit',
                              height: 38,
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.edit_outlined,
                                    size: 17,
                                    color: AppColor.primary,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Edit',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'delete',
                              height: 38,
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.delete_outline_rounded,
                                    size: 17,
                                    color: Colors.redAccent,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Delete',
                                    style: TextStyle(
                                      color: Colors.redAccent,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    // Middle: Nama Device + Ruangan + Sensor Value (jika ada)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          device.nameDevice,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                _resolveRoomName(device.roomId),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.5),
                                  fontSize: 11.5,
                                ),
                              ),
                            ),
                            if (device.hasSensorValue)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 1.5,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColor.primary.withValues(
                                    alpha: 0.12,
                                  ),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  '${device.value}',
                                  style: const TextStyle(
                                    color: AppColor.primary,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),

                    // Bottom Row: Status Text + Toggle Switch
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isOn ? 'ON' : 'OFF',
                          style: TextStyle(
                            color: isOn
                                ? AppColor.primary
                                : Colors.white.withValues(alpha: 0.42),
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                          ),
                        ),
                        SizedBox(
                          height: 28,
                          child: Switch.adaptive(
                            value: isOn,
                            activeTrackColor: AppColor.primary,
                            activeThumbColor: AppColor.surface,
                            onChanged: (_) => onToggleDevice(device),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }
}