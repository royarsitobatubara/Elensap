import 'dart:async';
import 'package:app/core/app_color.dart';
import 'package:app/core/app_router.dart';
import 'package:app/data/app_preferences.dart';
import 'package:app/data/elensap_database.dart';
import 'package:app/presentation/widget/splash_screen/initial.dart';
import 'package:app/presentation/widget/splash_screen/starting.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;
  final List<Widget> _screen = <Widget>[const Initial(), const Starting()];
  int _screenIndex = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1500), _navigateNext);
  }

  Future<void> _navigateNext() async {
    if (!mounted) return;

    final activeAccount = await ElensapDatabase.instance.getActiveAccount();
    final savedUserId = AppPreferences.userId.trim();
    final isLoggedIn =
        (activeAccount != null && activeAccount.userId.trim().isNotEmpty) ||
            savedUserId.isNotEmpty;

    if (!mounted) return;

    if (isLoggedIn) {
      if (AppPreferences.isFirstLaunch) {
        await AppPreferences.setFirstLaunch(false);
      }
      if (!mounted) return;
      context.go(AppRouter.home);
      return;
    }

    if (AppPreferences.isFirstLaunch) {
      setState(() => _screenIndex = 1);
    } else {
      context.go(AppRouter.signIn);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.background,
      body: _screen[_screenIndex],
    );
  }
}