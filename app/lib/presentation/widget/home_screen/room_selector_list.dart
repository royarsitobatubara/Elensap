import 'package:app/core/app_color.dart';
import 'package:app/data/model/room_model.dart';
import 'package:flutter/material.dart';

class RoomSelectorList extends StatelessWidget {
  final List<RoomModel> rooms;
  final int selectedRoomId;
  final ValueChanged<RoomModel> onSelected;

  const RoomSelectorList({
    super.key,
    required this.rooms,
    required this.selectedRoomId,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    const double cardSize = 116;

    final activeRoom = rooms.firstWhere(
      (r) => r.idRoom == selectedRoomId,
      orElse: () => rooms.first,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header section dengan badge jumlah & status ruangan terpilih
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const Text(
                  'Rooms',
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
                    '${rooms.length}',
                    style: const TextStyle(
                      color: AppColor.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: Text(
                activeRoom.nameRoom,
                key: ValueKey<int>(activeRoom.idRoom),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.55),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Horizontal room cards
        SizedBox(
          height: cardSize + 10,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const ClampingScrollPhysics(),
            clipBehavior: Clip.none,
            padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 5),
            itemCount: rooms.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final room = rooms[index];
              final isSelected = room.idRoom == selectedRoomId;

              return GestureDetector(
                onTap: () => onSelected(room),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeInOutCubic,
                  width: cardSize,
                  height: cardSize,
                  decoration: BoxDecoration(
                    color: AppColor.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isSelected
                          ? AppColor.primary
                          : Colors.white.withValues(alpha: 0.08),
                      width: isSelected ? 1.6 : 1.0,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: AppColor.primary.withValues(alpha: 0.2),
                              blurRadius: 12,
                              spreadRadius: 0,
                            ),
                          ]
                        : null,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16.5),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        // Foto ruangan
                        Image.asset(
                          room.iconRoom,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(
                            color: AppColor.surface,
                            child: Icon(
                              Icons.meeting_room_outlined,
                              color: Colors.white.withValues(alpha: 0.35),
                              size: 28,
                            ),
                          ),
                        ),

                        // Overlay dinamis
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 240),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: isSelected
                                  ? [
                                      Colors.black.withValues(alpha: 0.05),
                                      Colors.black.withValues(alpha: 0.72),
                                    ]
                                  : [
                                      Colors.black.withValues(alpha: 0.32),
                                      Colors.black.withValues(alpha: 0.84),
                                    ],
                            ),
                          ),
                        ),

                        // Status indikator pojok kanan atas
                        Positioned(
                          top: 9,
                          right: 9,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isSelected
                                  ? AppColor.primary
                                  : Colors.black.withValues(alpha: 0.45),
                              border: Border.all(
                                color: isSelected
                                    ? AppColor.primary
                                    : Colors.white.withValues(alpha: 0.2),
                                width: 1,
                              ),
                            ),
                            child: Icon(
                              isSelected ? Icons.check_rounded : Icons.circle,
                              size: isSelected ? 10 : 5,
                              color: isSelected
                                  ? AppColor.surface
                                  : Colors.white.withValues(alpha: 0.45),
                            ),
                          ),
                        ),

                        // Label nama ruangan di bagian bawah
                        Positioned(
                          left: 8,
                          right: 8,
                          bottom: 8,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColor.surface.withValues(
                                alpha: isSelected ? 0.88 : 0.72,
                              ),
                              borderRadius: BorderRadius.circular(11),
                              border: Border.all(
                                color: isSelected
                                    ? AppColor.primary.withValues(alpha: 0.35)
                                    : Colors.white.withValues(alpha: 0.06),
                              ),
                            ),
                            child: Row(
                              children: [
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 220),
                                  width: isSelected ? 3 : 0,
                                  height: 12,
                                  margin: EdgeInsets.only(
                                    right: isSelected ? 6 : 0,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColor.primary,
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    room.nameRoom,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: isSelected
                                          ? AppColor.primary
                                          : Colors.white.withValues(alpha: 0.9),
                                      fontSize: 12,
                                      fontWeight: isSelected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      letterSpacing: -0.1,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}