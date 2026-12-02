import 'package:app/core/app_color.dart';
import 'package:app/core/app_router.dart';
import 'package:app/data/app_preferences.dart';
import 'package:app/data/device_sync_service.dart';
import 'package:app/data/elensap_database.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class HomeDrawer extends StatefulWidget {
  final VoidCallback? onDeleteData;
  final VoidCallback? onDeleteAccount;

  const HomeDrawer({
    super.key,
    this.onDeleteData,
    this.onDeleteAccount,
  });

  @override
  State<HomeDrawer> createState() => _HomeDrawerState();
}

class _HomeDrawerState extends State<HomeDrawer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _hasAnimated = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_hasAnimated) {
        _hasAnimated = true;
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildAnimatedEntry({
    required int index,
    required Widget child,
  }) {
    final start = (index * 0.05).clamp(0.0, 0.45);
    final end = (start + 0.55).clamp(0.0, 1.0);

    final curved = CurvedAnimation(
      parent: _controller,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );

    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(-0.12, 0.0),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }

  Future<void> _showConfirmDialog({
    required String title,
    required String message,
    required String confirmLabel,
    required Future<void> Function() onConfirm,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColor.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          message,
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
            child: Text(
              confirmLabel,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await onConfirm();
    }
  }

  Future<void> _handleDeleteAllLocalData() async {
    final scaffoldState = Scaffold.maybeOf(context);
    if (scaffoldState?.isDrawerOpen ?? false) {
      Navigator.of(context).pop();
    }

    await DeviceSyncService.instance.stopListening();
    await ElensapDatabase.instance.clearAllData();
    await AppPreferences.clearAll();
    widget.onDeleteData?.call();

    if (!mounted) return;
    context.go(AppRouter.signIn);
  }

  void _navigateFromDrawer(String route) {
    final router = GoRouter.of(context);
    final scaffoldState = Scaffold.maybeOf(context);

    if (scaffoldState?.isDrawerOpen ?? false) {
      Navigator.of(context).pop();
    }

    Future.microtask(() {
      router.push(route);
    });
  }

  @override
  Widget build(BuildContext context) {
    final username = AppPreferences.username.trim().isEmpty
        ? 'Elensap User'
        : AppPreferences.username.trim();
    final avatarPath = AppPreferences.avatar.trim();

    return Drawer(
      width: 295,
      backgroundColor: AppColor.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(26)),
      ),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFF1A2228),
              AppColor.surface,
              const Color(0xFF101012),
            ],
          ),
          border: Border(
            right: BorderSide(
              color: Colors.white.withValues(alpha: 0.08),
              width: 1,
            ),
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header Profile Card
              _buildAnimatedEntry(
                index: 0,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColor.background.withValues(alpha: 0.72),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: AppColor.primary.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColor.primary,
                              width: 1.6,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColor.primary.withValues(alpha: 0.25),
                                blurRadius: 10,
                              ),
                            ],
                          ),
                          child: ClipOval(
                            child: avatarPath.isEmpty
                                ? const Icon(
                                    Icons.person_rounded,
                                    color: AppColor.primary,
                                  )
                                : Image.asset(
                                    avatarPath,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => const Icon(
                                      Icons.person_rounded,
                                      color: AppColor.primary,
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                username,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Row(
                                children: [
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppColor.primary,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Elensap Smart Hub',
                                    style: TextStyle(
                                      color: AppColor.primary.withValues(
                                        alpha: 0.85,
                                      ),
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Scrollable Menu List
              Expanded(
                child: ListView(
                  physics: const ClampingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    _buildAnimatedEntry(
                      index: 1,
                      child: const _DrawerSectionLabel(title: 'SMART CONTROL'),
                    ),
                    _buildAnimatedEntry(
                      index: 2,
                      child: _DrawerMenuTile(
                        icon: Icons.analytics_outlined,
                        title: 'Monitoring',
                        subtitle: 'Device usage & power stats',
                        onTap: () => _navigateFromDrawer(AppRouter.monitoring),
                      ),
                    ),
                    _buildAnimatedEntry(
                      index: 3,
                      child: _DrawerMenuTile(
                        icon: Icons.schedule_rounded,
                        title: 'Automation Schedule',
                        subtitle: 'Timers & smart routines',
                        onTap: () => _navigateFromDrawer(AppRouter.schedule),
                      ),
                    ),
                    _buildAnimatedEntry(
                      index: 4,
                      child: _DrawerMenuTile(
                        icon: Icons.sensors_rounded,
                        title: 'Sensors',
                        subtitle: 'Live environment telemetry',
                        onTap: () => _navigateFromDrawer(AppRouter.sensors),
                      ),
                    ),

                    const SizedBox(height: 10),
                    _buildAnimatedEntry(
                      index: 5,
                      child: const _DrawerSectionLabel(title: 'ACCOUNT'),
                    ),
                    _buildAnimatedEntry(
                      index: 6,
                      child: _DrawerMenuTile(
                        icon: Icons.person_outline_rounded,
                        title: 'Profile',
                        subtitle: 'Manage account details',
                        onTap: () => _navigateFromDrawer(AppRouter.profile),
                      ),
                    ),

                    const SizedBox(height: 10),
                    _buildAnimatedEntry(
                      index: 7,
                      child: const _DrawerSectionLabel(
                        title: 'DANGER ZONE',
                        isDanger: true,
                      ),
                    ),
                    _buildAnimatedEntry(
                      index: 8,
                      child: _DrawerMenuTile(
                        icon: Icons.cleaning_services_outlined,
                        title: 'Delete Data',
                        subtitle: 'Clear SQLite & SharedPreferences',
                        isDanger: true,
                        onTap: () {
                          _showConfirmDialog(
                            title: 'Delete All Data?',
                            message:
                                'This will remove all accounts and devices stored in SQLite as well as all saved preferences.',
                            confirmLabel: 'Delete Data',
                            onConfirm: _handleDeleteAllLocalData,
                          );
                        },
                      ),
                    ),
                    _buildAnimatedEntry(
                      index: 9,
                      child: _DrawerMenuTile(
                        icon: Icons.person_remove_outlined,
                        title: 'Delete Account',
                        subtitle: 'Permanently remove your account',
                        isDanger: true,
                        onTap: () {
                          _showConfirmDialog(
                            title: 'Delete Account?',
                            message:
                                'Your account and connected smart home data will be permanently deleted. This action cannot be undone.',
                            confirmLabel: 'Delete Account',
                            onConfirm: () async {
                              final scaffoldState = Scaffold.maybeOf(context);
                              if (scaffoldState?.isDrawerOpen ?? false) {
                                Navigator.of(context).pop();
                              }
                              widget.onDeleteAccount?.call();
                            },
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),

              // Footer Version
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'ELENSAP IOT',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.35),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.2,
                      ),
                    ),
                    Text(
                      'v1.0.0',
                      style: TextStyle(
                        color: AppColor.primary.withValues(alpha: 0.65),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DrawerSectionLabel extends StatelessWidget {
  final String title;
  final bool isDanger;

  const _DrawerSectionLabel({
    required this.title,
    this.isDanger = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 8, 6, 8),
      child: Text(
        title,
        style: TextStyle(
          color: isDanger
              ? Colors.redAccent.withValues(alpha: 0.85)
              : Colors.white.withValues(alpha: 0.45),
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class _DrawerMenuTile extends StatefulWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool isDanger;

  const _DrawerMenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.isDanger = false,
  });

  @override
  State<_DrawerMenuTile> createState() => _DrawerMenuTileState();
}

class _DrawerMenuTileState extends State<_DrawerMenuTile> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final accentColor = widget.isDanger ? Colors.redAccent : AppColor.primary;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) => setState(() => _isPressed = false),
        onTapCancel: () => setState(() => _isPressed = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _isPressed ? 0.97 : 1.0,
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOutCubic,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            decoration: BoxDecoration(
              color: _isPressed
                  ? accentColor.withValues(alpha: 0.12)
                  : AppColor.background.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: _isPressed
                    ? accentColor.withValues(alpha: 0.45)
                    : Colors.white.withValues(alpha: 0.06),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    widget.icon,
                    color: accentColor,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: TextStyle(
                          color: widget.isDanger
                              ? Colors.redAccent.shade100
                              : Colors.white,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.48),
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: Colors.white.withValues(alpha: 0.35),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}