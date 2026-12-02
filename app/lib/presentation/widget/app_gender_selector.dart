import 'package:app/core/app_color.dart';
import 'package:flutter/material.dart';

class AppGenderSelector extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;
  final String label;

  const AppGenderSelector({
    super.key,
    required this.value,
    required this.onChanged,
    this.label = 'Gender',
  });

  static const Color _maleColor = Color(0xFF38BDF8);
  static const Color _femaleColor = Color(0xFFF472B6);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.85),
            fontSize: 13.5,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _GenderItem(
                label: 'Male',
                icon: Icons.male_rounded,
                activeColor: _maleColor,
                isSelected: value == 'Male',
                onTap: () => onChanged('Male'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _GenderItem(
                label: 'Female',
                icon: Icons.female_rounded,
                activeColor: _femaleColor,
                isSelected: value == 'Female',
                onTap: () => onChanged('Female'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _GenderItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color activeColor;
  final bool isSelected;
  final VoidCallback onTap;

  const _GenderItem({
    required this.label,
    required this.icon,
    required this.activeColor,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const duration = Duration(milliseconds: 280);
    const curve = Curves.easeInOutCubic;

    final Color targetContentColor =
        isSelected ? activeColor : Colors.white.withValues(alpha: 0.72);

    return GestureDetector(
      onTap: onTap,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: isSelected ? 1.0 : 0.0),
        duration: duration,
        curve: curve,
        builder: (context, t, child) {
          return Transform.scale(
            scale: 0.985 + (0.015 * t),
            child: child,
          );
        },
        child: AnimatedContainer(
          duration: duration,
          curve: curve,
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: isSelected
                ? activeColor.withValues(alpha: 0.14)
                : AppColor.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected
                  ? activeColor.withValues(alpha: 0.85)
                  : Colors.white.withValues(alpha: 0.08),
              width: isSelected ? 1.4 : 1.0,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedSwitcher(
                duration: duration,
                switchInCurve: curve,
                switchOutCurve: curve,
                transitionBuilder: (child, animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: ScaleTransition(
                      scale: Tween<double>(begin: 0.85, end: 1.0)
                          .animate(animation),
                      child: child,
                    ),
                  );
                },
                child: Icon(
                  icon,
                  key: ValueKey<bool>(isSelected),
                  size: 20,
                  color: targetContentColor,
                ),
              ),
              const SizedBox(width: 8),
              AnimatedDefaultTextStyle(
                duration: duration,
                curve: curve,
                style: TextStyle(
                  color: targetContentColor,
                  fontSize: 14.5,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                ),
                child: Text(label),
              ),
            ],
          ),
        ),
      ),
    );
  }
}