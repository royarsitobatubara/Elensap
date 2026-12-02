import 'package:app/core/app_color.dart';
import 'package:app/core/app_router.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class HeaderHome extends StatelessWidget {
  final double size;
  final String avatar;
  final GlobalKey<ScaffoldState> keyScaffold;

  const HeaderHome({
    super.key,
    this.size = 50,
    required this.keyScaffold,
    required this.avatar
  });

  static const Color _blueFrame = Color(0xFF38BDF8);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => context.push(AppRouter.profile),
            customBorder: const CircleBorder(),
            child: Container(
              width: size,
              height: size,
              padding: const EdgeInsets.all(2.5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColor.surface,
                border: Border.all(
                  color: _blueFrame,
                  width: 2.0,
                ),
                boxShadow: [
                  BoxShadow(
                    color: _blueFrame.withValues(alpha: 0.25),
                    blurRadius: 10,
                    spreadRadius: 0.5,
                  ),
                ],
              ),
              child: Container(
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColor.background,
                ),
                child: ClipOval(
                  child: Image.asset(
                    avatar,
                    width: size,
                    height: size,
                    cacheWidth: 96,
                  ),
                ),
              ),
            ),
          ),
        ),
        IconButton(
          onPressed: () => keyScaffold.currentState?.openDrawer(),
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
            Icons.menu_rounded,
            color: Colors.white,
            size: 22,
          ),
        ),
      ],
    );
  }
}