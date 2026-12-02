import 'package:app/presentation/screen/action_screen.dart';
import 'package:app/presentation/screen/automation_schedule_screen.dart';
import 'package:app/presentation/screen/error_screen.dart';
import 'package:app/presentation/screen/home_screen.dart';
import 'package:app/presentation/screen/profile_screen.dart';
import 'package:app/presentation/screen/sign_in_screen.dart';
import 'package:app/presentation/screen/sign_up_screen.dart';
import 'package:app/presentation/screen/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppRouter {
  AppRouter._();

  static const String splash     = '/';
  static const String signIn     = '/auth/sign_in';
  static const String signUp     = '/auth/sign_up';
  static const String home       = '/home';
  static const String add        = '/action/add';
  static const String edit       = '/action/edit';
  static const String profile    = '/profile';
  static const String monitoring = '/monitoring';
  static const String schedule   = '/schedule';
  static const String sensors    = '/sensors';

  static CustomTransitionPage<void> _slideRightToLeftPage({
    required GoRouterState state,
    required Widget child,
  }) {
    return CustomTransitionPage<void>(
      key: state.pageKey,
      child: child,
      transitionDuration: const Duration(milliseconds: 320),
      reverseTransitionDuration: const Duration(milliseconds: 280),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );

        // Sedikit geser halaman sebelumnya ke kiri agar transisinya terasa berlapis dan smooth
        final secondarySlide = Tween<Offset>(
          begin: Offset.zero,
          end: const Offset(-0.18, 0.0),
        ).animate(
          CurvedAnimation(
            parent: secondaryAnimation,
            curve: Curves.easeOutCubic,
          ),
        );

        return SlideTransition(
          position: secondarySlide,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1.0, 0.0),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  static final GoRouter router = GoRouter(
    initialLocation: splash,
    routes: [
      GoRoute(
        path: splash,
        name: 'splash_screen',
        pageBuilder: (context, state) => _slideRightToLeftPage(
          state: state,
          child: const SplashScreen(),
        ),
      ),
      GoRoute(
        path: home,
        name: 'home_screen',
        pageBuilder: (context, state) => _slideRightToLeftPage(
          state: state,
          child: const HomeScreen(),
        ),
      ),
      GoRoute(
        path: signIn,
        name: 'sign_in_screen',
        pageBuilder: (context, state) => _slideRightToLeftPage(
          state: state,
          child: const SignInScreen(),
        ),
      ),
      GoRoute(
        path: signUp,
        name: 'sign_up_screen',
        pageBuilder: (context, state) => _slideRightToLeftPage(
          state: state,
          child: const SignUpScreen(),
        ),
      ),
      GoRoute(
        path: add,
        name: 'add_screen',
        pageBuilder: (context, state) => _slideRightToLeftPage(
          state: state,
          child: const ActionScreen(isEditMode: false),
        ),
      ),
      GoRoute(
        path: edit,
        name: 'edit_screen',
        pageBuilder: (context, state) => _slideRightToLeftPage(
          state: state,
          child: const ActionScreen(isEditMode: true),
        ),
      ),
      GoRoute(
        path: profile,
        name: 'profile_screen',
        pageBuilder: (context, state) => _slideRightToLeftPage(
          state: state,
          child: const ProfileScreen(),
        ),
      ),
      GoRoute(
        path: schedule,
        name: 'schedule_screen',
        pageBuilder: (context, state) => _slideRightToLeftPage(
          state: state,
          child: const AutomationScheduleScreen(),
        ),
      ),
    ],
    errorBuilder: (context, state) => const ErrorScreen(),
  );
}