import 'package:app/core/app_color.dart';
import 'package:app/core/app_router.dart';
import 'package:app/data/app_preferences.dart';
import 'package:app/data/device_sync_service.dart';
import 'package:app/data/elensap_database.dart';
import 'package:app/data/firebase_service.dart';
import 'package:app/data/model/account_model.dart';
import 'package:app/presentation/widget/app_button.dart';
import 'package:app/presentation/widget/app_text_field.dart';
import 'package:app/presentation/widget/elensap_ambient_background.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();

  AccountModel? _activeAccount;
  List<AccountModel> _savedAccounts = [];
  String _userId = AppPreferences.userId;
  bool _isLoadingAccount = true;
  bool _isSaving = false;
  bool _isSwitchingAccount = false;

  @override
  void initState() {
    super.initState();
    _loadAccountData();
  }

  Future<void> _loadAccountData() async {
    final activeAcc = await ElensapDatabase.instance.getActiveAccount();
    final allAccounts = await ElensapDatabase.instance.getAllAccounts();
    if (!mounted) return;

    setState(() {
      _activeAccount = activeAcc;
      _savedAccounts = allAccounts;
      _userId = activeAcc?.userId.trim().isNotEmpty == true
          ? activeAcc!.userId.trim()
          : AppPreferences.userId;
      _usernameController.text = activeAcc?.username.trim().isNotEmpty == true
          ? activeAcc!.username.trim()
          : AppPreferences.username;
      _isLoadingAccount = false;
    });
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    super.dispose();
  }

  void _showMessage(String message, {bool isError = true}) {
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

  Future<void> _copyUserId() async {
    final id = _userId.trim();
    if (id.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: id));
    _showMessage('User ID "$id" copied to clipboard.', isError: false);
  }

  Future<void> _handleSwapAccount(AccountModel target) async {
    if (_isSwitchingAccount) return;
    if (target.userId == _userId) return;

    setState(() => _isSwitchingAccount = true);

    try {
      await DeviceSyncService.instance.stopListening();
      await ElensapDatabase.instance.switchActiveAccount(target.userId);

      await AppPreferences.setUserId(target.userId);
      await AppPreferences.setUsername(target.username);
      await AppPreferences.setPassword(target.password);
      await AppPreferences.setFirstLaunch(false);

      try {
        await DeviceSyncService.instance.syncOnceFromServer(target.userId);
      } catch (_) {}

      if (!mounted) return;
      context.go(AppRouter.home);
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSwitchingAccount = false);
      _showMessage('Failed to switch account.');
    }
  }

  Future<void> _handleLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColor.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
        title: const Text(
          'Sign Out?',
          style: TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          'Your account stays saved on this device so you can quickly switch back anytime.',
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
              'Sign Out',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    await DeviceSyncService.instance.stopListening();
    await ElensapDatabase.instance.clearActiveSession();
    await AppPreferences.setUserId('');
    await AppPreferences.setUsername('User');
    await AppPreferences.setPassword('-');

    if (!mounted) return;
    context.go(AppRouter.signIn);
  }

  Future<void> _handleSaveProfile() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_isSaving) return;

    final userId = _userId.trim();
    if (userId.isEmpty) {
      _showMessage('Active account not found.');
      return;
    }

    final currentPasswordStored =
        _activeAccount?.password ?? AppPreferences.password;
    final currentPasswordInput = _currentPasswordController.text;
    final newPasswordInput = _newPasswordController.text;
    final isChangingPassword = newPasswordInput.isNotEmpty;

    if (isChangingPassword) {
      if (currentPasswordInput.isEmpty) {
        _showMessage('Enter your current password to set a new password.');
        return;
      }
      if (currentPasswordInput != currentPasswordStored) {
        _showMessage('Current password is incorrect.');
        return;
      }
    }

    setState(() => _isSaving = true);

    try {
      final finalUsername = _usernameController.text.trim();
      final finalPassword =
          isChangingPassword ? newPasswordInput : currentPasswordStored;

      final updated = await FirebaseService.instance.updateUserProfile(
        userId: userId,
        username: finalUsername,
        password: finalPassword,
        gender: _activeAccount?.gender ?? '',
        isActive: true,
      );

      await AppPreferences.setUserId(updated.userId);
      await AppPreferences.setUsername(updated.username);
      await AppPreferences.setPassword(updated.password);

      final refreshedAccounts =
          await ElensapDatabase.instance.getAllAccounts();

      if (!mounted) return;
      setState(() {
        _activeAccount = updated;
        _savedAccounts = refreshedAccounts;
        _currentPasswordController.clear();
        _newPasswordController.clear();
      });

      _showMessage('Profile updated.', isError: false);
    } catch (_) {
      _showMessage('Failed to update profile. Check your connection.');
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final avatarPath = AppPreferences.avatar.trim();

    return Scaffold(
      backgroundColor: AppColor.background,
      body: ElensapAmbientBackground(
        child: SafeArea(
          child: _isLoadingAccount
              ? const Center(
                  child: CircularProgressIndicator(color: AppColor.primary),
                )
              : Stack(
                  children: [
                    SingleChildScrollView(
                      physics: const ClampingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Top Navigation Bar
                          Row(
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
                                      'ACCOUNT & SESSION',
                                      style: TextStyle(
                                        color: AppColor.primary,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 1.2,
                                      ),
                                    ),
                                    SizedBox(height: 2),
                                    Text(
                                      'Profile',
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
                              IconButton(
                                onPressed: _handleLogout,
                                tooltip: 'Sign Out',
                                style: IconButton.styleFrom(
                                  backgroundColor:
                                      Colors.redAccent.withValues(alpha: 0.12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    side: BorderSide(
                                      color: Colors.redAccent
                                          .withValues(alpha: 0.35),
                                    ),
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.logout_rounded,
                                  color: Colors.redAccent,
                                  size: 20,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 22),

                          // Hero Identity Card
                          Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  const Color(0xFF1D2830),
                                  AppColor.surface,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: AppColor.primary.withValues(alpha: 0.3),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color:
                                      AppColor.primary.withValues(alpha: 0.08),
                                  blurRadius: 18,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 60,
                                  height: 60,
                                  padding: const EdgeInsets.all(2.5),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AppColor.primary,
                                      width: 1.8,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColor.primary
                                            .withValues(alpha: 0.25),
                                        blurRadius: 12,
                                      ),
                                    ],
                                  ),
                                  child: ClipOval(
                                    child: avatarPath.isEmpty
                                        ? const Icon(
                                            Icons.person_rounded,
                                            color: AppColor.primary,
                                            size: 28,
                                          )
                                        : Image.asset(
                                            avatarPath,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, _, _) =>
                                                const Icon(
                                              Icons.person_rounded,
                                              color: AppColor.primary,
                                              size: 28,
                                            ),
                                          ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        _usernameController.text.trim().isEmpty
                                            ? 'Elensap User'
                                            : _usernameController.text.trim(),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 17.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      GestureDetector(
                                        onTap: _copyUserId,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColor.primary
                                                .withValues(alpha: 0.14),
                                            borderRadius:
                                                BorderRadius.circular(9),
                                            border: Border.all(
                                              color: AppColor.primary
                                                  .withValues(alpha: 0.35),
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                'ID: ${_userId.isEmpty ? '-' : _userId}',
                                                style: const TextStyle(
                                                  color: AppColor.primary,
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w700,
                                                  letterSpacing: 0.4,
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              const Icon(
                                                Icons.copy_rounded,
                                                size: 13,
                                                color: AppColor.primary,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 22),

                          // Swap Account Section (Saved Accounts in SQLite)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'SAVED ACCOUNTS (${_savedAccounts.length})',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.55),
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.1,
                                ),
                              ),
                              GestureDetector(
                                onTap: () => context.push(AppRouter.signIn),
                                child: const Row(
                                  children: [
                                    Icon(
                                      Icons.person_add_alt_1_rounded,
                                      size: 15,
                                      color: AppColor.primary,
                                    ),
                                    SizedBox(width: 5),
                                    Text(
                                      'Add Account',
                                      style: TextStyle(
                                        color: AppColor.primary,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColor.surface,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.08),
                              ),
                            ),
                            child: _savedAccounts.isEmpty
                                ? Padding(
                                    padding: const EdgeInsets.all(8),
                                    child: Text(
                                      'No saved accounts found on this device.',
                                      style: TextStyle(
                                        color:
                                            Colors.white.withValues(alpha: 0.6),
                                        fontSize: 13,
                                      ),
                                    ),
                                  )
                                : Column(
                                    children: _savedAccounts.map((acc) {
                                      final isCurrent = acc.userId == _userId;
                                      return Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 8),
                                        child: InkWell(
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          onTap: isCurrent
                                              ? null
                                              : () => _handleSwapAccount(acc),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 10,
                                            ),
                                            decoration: BoxDecoration(
                                              color: isCurrent
                                                  ? AppColor.primary
                                                      .withValues(alpha: 0.12)
                                                  : AppColor.background
                                                      .withValues(alpha: 0.65),
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                              border: Border.all(
                                                color: isCurrent
                                                    ? AppColor.primary
                                                        .withValues(alpha: 0.45)
                                                    : Colors.white
                                                        .withValues(alpha: 0.06),
                                              ),
                                            ),
                                            child: Row(
                                              children: [
                                                CircleAvatar(
                                                  radius: 18,
                                                  backgroundColor: AppColor
                                                      .primary
                                                      .withValues(alpha: 0.16),
                                                  child: Text(
                                                    acc.username.isNotEmpty
                                                        ? acc.username[0]
                                                            .toUpperCase()
                                                        : 'U',
                                                    style: const TextStyle(
                                                      color: AppColor.primary,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 12),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        acc.username,
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: const TextStyle(
                                                          color: Colors.white,
                                                          fontSize: 13.5,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                        ),
                                                      ),
                                                      const SizedBox(height: 2),
                                                      Text(
                                                        acc.userId,
                                                        style: TextStyle(
                                                          color: Colors.white
                                                              .withValues(
                                                            alpha: 0.55,
                                                          ),
                                                          fontSize: 11.5,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                if (isCurrent)
                                                  Container(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                      horizontal: 10,
                                                      vertical: 4,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: AppColor.primary,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                        8,
                                                      ),
                                                    ),
                                                    child: const Text(
                                                      'Active',
                                                      style: TextStyle(
                                                        color: AppColor.surface,
                                                        fontSize: 11,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                      ),
                                                    ),
                                                  )
                                                else
                                                  Row(
                                                    children: [
                                                      Text(
                                                        'Switch',
                                                        style: TextStyle(
                                                          color: AppColor
                                                              .primary
                                                              .withValues(
                                                            alpha: 0.9,
                                                          ),
                                                          fontSize: 12,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                        ),
                                                      ),
                                                      const SizedBox(width: 4),
                                                      const Icon(
                                                        Icons
                                                            .swap_horiz_rounded,
                                                        size: 18,
                                                        color: AppColor.primary,
                                                      ),
                                                    ],
                                                  ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                          ),
                          const SizedBox(height: 22),

                          // Edit Credentials Section
                          Text(
                            'EDIT CREDENTIALS',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.55),
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.1,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: AppColor.surface,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.08),
                              ),
                            ),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  AppTextField(
                                    controller: _usernameController,
                                    label: 'Username',
                                    hint: 'Enter your username',
                                    prefixIcon: Icons.person_outline_rounded,
                                    textInputAction: TextInputAction.next,
                                    validator: (value) {
                                      if (value == null ||
                                          value.trim().isEmpty) {
                                        return 'Username is required';
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 18),
                                  AppTextField(
                                    controller: _currentPasswordController,
                                    label: 'Current Password',
                                    hint:
                                        'Enter current password to change password',
                                    prefixIcon: Icons.lock_outline_rounded,
                                    isPassword: true,
                                    textInputAction: TextInputAction.next,
                                    validator: (value) {
                                      final newPass =
                                          _newPasswordController.text;
                                      final curPass = value ?? '';
                                      if (newPass.isNotEmpty &&
                                          curPass.isEmpty) {
                                        return 'Current password is required';
                                      }
                                      if (curPass.isNotEmpty &&
                                          _activeAccount?.password != null &&
                                          curPass != _activeAccount!.password) {
                                        return 'Current password does not match';
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 18),
                                  AppTextField(
                                    controller: _newPasswordController,
                                    label: 'New Password',
                                    hint:
                                        'Leave blank to keep current password',
                                    prefixIcon: Icons.lock_reset_rounded,
                                    isPassword: true,
                                    textInputAction: TextInputAction.done,
                                    validator: (value) {
                                      final newPass = value ?? '';
                                      if (newPass.isEmpty) return null;
                                      if (newPass.length < 6) {
                                        return 'New password must be at least 6 characters';
                                      }
                                      if (newPass ==
                                          _currentPasswordController.text) {
                                        return 'New password must differ from current password';
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 26),
                                  _isSaving
                                      ? const SizedBox(
                                          height: 48,
                                          child: Center(
                                            child: CircularProgressIndicator(
                                              color: AppColor.primary,
                                              strokeWidth: 2.5,
                                            ),
                                          ),
                                        )
                                      : AppButton(
                                          label: 'Save Changes',
                                          onPressed: _handleSaveProfile,
                                        ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),

                          // Full-width Sign Out Button
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: OutlinedButton.icon(
                              onPressed: _handleLogout,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.redAccent,
                                backgroundColor:
                                    Colors.redAccent.withValues(alpha: 0.08),
                                side: BorderSide(
                                  color:
                                      Colors.redAccent.withValues(alpha: 0.38),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              icon: const Icon(Icons.logout_rounded, size: 19),
                              label: const Text(
                                'Sign Out',
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_isSwitchingAccount)
                      Container(
                        color: Colors.black.withValues(alpha: 0.55),
                        child: const Center(
                          child: CircularProgressIndicator(
                            color: AppColor.primary,
                          ),
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}