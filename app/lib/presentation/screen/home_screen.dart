import 'package:app/core/app_color.dart';
import 'package:app/core/app_router.dart';
import 'package:app/data/app_preferences.dart';
import 'package:app/data/device_sync_service.dart';
import 'package:app/data/elensap_database.dart';
import 'package:app/data/list/room_list.dart';
import 'package:app/data/model/account_model.dart';
import 'package:app/data/model/device_model.dart';
import 'package:app/presentation/screen/connect_device_screen.dart';
import 'package:app/presentation/widget/elensap_ambient_background.dart';
import 'package:app/presentation/widget/home_screen/device_grid_section.dart';
import 'package:app/presentation/widget/home_screen/header_home.dart';
import 'package:app/presentation/widget/home_screen/home_bottom_nav.dart';
import 'package:app/presentation/widget/home_screen/home_drawer.dart';
import 'package:app/presentation/widget/home_screen/room_selector_list.dart';
import 'package:app/presentation/widget/home_screen/welcome_banner.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedRoomId = 1;
  int _navIndex = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  static const ValueKey<String> _homeKey = ValueKey<String>('home_view');
  static const ValueKey<String> _connectKey = ValueKey<String>('connect_view');

  String _activeUserId = 'RA426784';
  String _activeUsername = AppPreferences.username;
  List<DeviceModel> _devices = [];

  @override
  void initState() {
    super.initState();
    _initSessionAndSync();
  }

  @override
  void dispose() {
    DeviceSyncService.instance.stopListening();
    super.dispose();
  }

  Future<void> _initSessionAndSync() async {
    final activeAcc = await ElensapDatabase.instance.getActiveAccount();
    if (activeAcc != null) {
      _activeUserId = activeAcc.userId;
      _activeUsername = activeAcc.username.isNotEmpty
          ? activeAcc.username
          : AppPreferences.username;
    } else {
      final fallbackUserId = AppPreferences.username.trim().isNotEmpty
          ? AppPreferences.username.trim()
          : _activeUserId;
      _activeUserId = fallbackUserId;
      await ElensapDatabase.instance.upsertAccount(
        AccountModel(
          userId: _activeUserId,
          username: AppPreferences.username,
          isActive: true,
        ),
        setActive: true,
      );
    }

    await _reloadFromLocalDb();

    try {
      await DeviceSyncService.instance.syncOnceFromServer(_activeUserId);
      await _reloadFromLocalDb();
    } catch (_) {}

    await DeviceSyncService.instance.startListening(
      _activeUserId,
      onLocalDataUpdated: _reloadFromLocalDb,
    );
  }

  Future<void> _reloadFromLocalDb() async {
    final localDevices =
        await ElensapDatabase.instance.getDevicesByUser(_activeUserId);
    if (!mounted) return;
    setState(() {
      _devices = localDevices;
    });
  }

  Future<void> switchAccount(String targetUserId) async {
    final cleanId = targetUserId.trim();
    if (cleanId.isEmpty) return;

    await DeviceSyncService.instance.stopListening();

    final loggedAcc = await DeviceSyncService.instance.loginWithUserId(cleanId);
    await ElensapDatabase.instance.switchActiveAccount(cleanId);

    if (!mounted) return;
    setState(() {
      _activeUserId = cleanId;
      _activeUsername = (loggedAcc?.username.isNotEmpty ?? false)
          ? loggedAcc!.username
          : cleanId;
    });

    await _reloadFromLocalDb();
    await DeviceSyncService.instance.startListening(
      _activeUserId,
      onLocalDataUpdated: _reloadFromLocalDb,
    );
  }

  Future<void> _openAddDevice() async {
    await context.push(AppRouter.add);
    await _reloadFromLocalDb();
  }

  Future<void> _editDevice(DeviceModel target) async {
    await context.push(AppRouter.edit, extra: target);
    await _reloadFromLocalDb();
  }

  Future<void> _toggleDevice(DeviceModel target) async {
    final updated = target.copyWith(isOn: target.isActive ? 0 : 1);
    await DeviceSyncService.instance.saveDevice(updated);
    await _reloadFromLocalDb();
  }

  Future<void> _deleteDevice(DeviceModel target) async {
    await DeviceSyncService.instance.deleteDevice(
      _activeUserId,
      target.idDevice,
    );
    await _reloadFromLocalDb();
  }

  String _greetingByTime() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 18) return 'Good afternoon';
    return 'Good evening';
  }

  void _onNavTap(int index) {
    if (index == 1) {
      _openAddDevice();
      return;
    }

    if (index == _navIndex) return;

    setState(() {
      _navIndex = index;
    });
  }

  Widget _buildHomeContent() {
    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HeaderHome(
            keyScaffold: _scaffoldKey,
            avatar: AppPreferences.avatar,
          ),
          const SizedBox(height: 22),
          WelcomeBanner(
            username: _activeUsername,
            time: _greetingByTime(),
          ),
          const SizedBox(height: 24),
          RoomSelectorList(
            rooms: roomList,
            selectedRoomId: _selectedRoomId,
            onSelected: (room) {
              setState(() => _selectedRoomId = room.idRoom);
            },
          ),
          const SizedBox(height: 22),
          DeviceGridSection(
            devices: _devices,
            selectedRoomId: _selectedRoomId,
            onToggleDevice: _toggleDevice,
            onEditDevice: _editDevice,
            onDeleteDevice: _deleteDevice,
          ),
        ],
      ),
    );
  }

  Widget _buildSlideTransition(Widget child, Animation<double> animation) {
    final isHome = child.key == _homeKey;
    final offscreenOffset =
        isHome ? const Offset(-1.0, 0.0) : const Offset(1.0, 0.0);

    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeInOutCubic,
    );

    return SlideTransition(
      position: Tween<Offset>(
        begin: offscreenOffset,
        end: Offset.zero,
      ).animate(curved),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isConnectActive = _navIndex == 2;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColor.background,
      extendBody: true,
      drawer: const HomeDrawer(),
      bottomNavigationBar: HomeBottomNav(
        currentIndex: _navIndex,
        onTap: _onNavTap,
      ),
      body: ElensapAmbientBackground(
        child: SafeArea(
          bottom: false,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 450),
            transitionBuilder: _buildSlideTransition,
            layoutBuilder: (currentChild, previousChildren) {
              return Stack(
                fit: StackFit.expand,
                children: [
                  ...previousChildren,
                  ?currentChild,
                ],
              );
            },
            child: isConnectActive
              ? KeyedSubtree(
                  key: _connectKey,
                  child: ConnectDeviceScreen(loggedInUserId: _activeUserId),
                )
              : KeyedSubtree(
                  key: _homeKey,
                  child: _buildHomeContent(),
                ),
          ),
        ),
      ),
    );
  }
}