import 'package:app/core/app_color.dart';
import 'package:flutter/material.dart';

class HomeBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const HomeBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const List<_NavItemData> _items = [
    _NavItemData(
      icon: Icons.home_rounded,
      outlinedIcon: Icons.home_outlined,
    ),
    _NavItemData(
      icon: Icons.add_rounded,
      outlinedIcon: Icons.add_rounded,
      isCenterAction: true,
    ),
    _NavItemData(
      icon: Icons.wifi_tethering_rounded,
      outlinedIcon: Icons.wifi_tethering_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(44, 0, 44, 16),
        child: Container(
          height: 66,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: AppColor.surface,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.09),
              width: 1.1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.45),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
              BoxShadow(
                color: AppColor.primary.withValues(alpha: 0.08),
                blurRadius: 16,
                spreadRadius: 0.5,
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(_items.length, (index) {
              final item = _items[index];
              final isSelected = currentIndex == index;

              if (item.isCenterAction) {
                return _CenterAddButton(
                  isSelected: isSelected,
                  onTap: () => onTap(index),
                );
              }

              return _NavIconButton(
                icon: isSelected ? item.icon : item.outlinedIcon,
                isSelected: isSelected,
                onTap: () => onTap(index),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavIconButton extends StatelessWidget {
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavIconButton({
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 56,
        height: 56,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedScale(
              scale: isSelected ? 1.18 : 1.0,
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOutBack,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 240),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected
                      ? AppColor.primary.withValues(alpha: 0.14)
                      : Colors.transparent,
                ),
                child: Icon(
                  icon,
                  size: 24,
                  color: isSelected
                      ? AppColor.primary
                      : Colors.white.withValues(alpha: 0.55),
                ),
              ),
            ),
            const SizedBox(height: 2),
            AnimatedContainer(
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOutCubic,
              width: isSelected ? 14 : 0,
              height: 3,
              decoration: BoxDecoration(
                color: AppColor.primary,
                borderRadius: BorderRadius.circular(4),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: AppColor.primary.withValues(alpha: 0.75),
                          blurRadius: 6,
                        ),
                      ]
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CenterAddButton extends StatelessWidget {
  final bool isSelected;
  final VoidCallback onTap;

  const _CenterAddButton({
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedScale(
        scale: isSelected ? 1.08 : 1.0,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutBack,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 240),
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColor.primary,
            boxShadow: [
              BoxShadow(
                color: AppColor.primary.withValues(alpha: isSelected ? 0.55 : 0.32),
                blurRadius: isSelected ? 18 : 12,
                spreadRadius: isSelected ? 1.5 : 0,
              ),
            ],
          ),
          child: AnimatedRotation(
            turns: isSelected ? 0.125 : 0.0,
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutBack,
            child: const Icon(
              Icons.add_rounded,
              color: AppColor.surface,
              size: 26,
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItemData {
  final IconData icon;
  final IconData outlinedIcon;
  final bool isCenterAction;

  const _NavItemData({
    required this.icon,
    required this.outlinedIcon,
    this.isCenterAction = false,
  });
}