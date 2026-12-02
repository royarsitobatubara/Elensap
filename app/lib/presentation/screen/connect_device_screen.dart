import 'package:app/core/app_color.dart';
import 'package:app/data/app_preferences.dart';
import 'package:app/data/elensap_database.dart';
import 'package:app/data/esp_provisioning_service.dart';
import 'package:app/presentation/widget/connect_device_screen/connect_header_pulse.dart';
import 'package:app/presentation/widget/connect_device_screen/connect_submit_button.dart';
import 'package:app/presentation/widget/connect_device_screen/esp_wifi_guide_card.dart';
import 'package:app/presentation/widget/connect_device_screen/locked_user_id_field.dart';
import 'package:flutter/material.dart';

class ConnectDeviceScreen extends StatefulWidget {
  final String? loggedInUserId;
  final Future<void> Function(String ssid, String password, String userId)?
      onConnectSubmit;

  const ConnectDeviceScreen({
    super.key,
    this.loggedInUserId,
    this.onConnectSubmit,
  });

  @override
  State<ConnectDeviceScreen> createState() => _ConnectDeviceScreenState();
}

class _ConnectDeviceScreenState extends State<ConnectDeviceScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _ssidController = TextEditingController();
  final _passwordController = TextEditingController();

  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;

  String _activeUserId = AppPreferences.userId;
  bool _obscurePassword = true;
  bool _isConnecting = false;
  bool _isSent = false;

  String get _resolvedUserId {
    final custom = widget.loggedInUserId?.trim() ?? '';
    if (custom.isNotEmpty) return custom;
    return _activeUserId.trim();
  }

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.92, end: 1.08).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: Curves.easeInOutSine,
      ),
    );

    _loadActiveUserId();
  }

  Future<void> _loadActiveUserId() async {
    final activeAcc = await ElensapDatabase.instance.getActiveAccount();
    if (!mounted || activeAcc == null) return;

    final dbUserId = activeAcc.userId.trim();
    if (dbUserId.isNotEmpty) {
      await AppPreferences.setUserId(dbUserId);
      if (!mounted) return;
      setState(() {
        _activeUserId = dbUserId;
      });
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _ssidController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _handleConnect() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final userId = _resolvedUserId;
    if (userId.isEmpty) {
      _showError('Active User ID not found. Please sign in again.');
      return;
    }

    setState(() {
      _isConnecting = true;
      _isSent = false;
    });

    try {
      final ssid = _ssidController.text.trim();
      final password = _passwordController.text;

      if (widget.onConnectSubmit != null) {
        await widget.onConnectSubmit!(ssid, password, userId);
      } else {
        await EspProvisioningService.instance.sendCredentials(
          ssid: ssid,
          password: password,
          userId: userId,
        );
      }

      if (!mounted) return;
      setState(() {
        _isConnecting = false;
        _isSent = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isConnecting = false);
      _showError(
        'Failed to send credentials to ESP. Make sure you are connected to the ESP Wi-Fi.',
      );
    }
  }

  InputDecoration _buildInputDecoration({
    required String label,
    required String hint,
    required IconData prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: TextStyle(
        color: Colors.white.withValues(alpha: 0.72),
        fontSize: 13.5,
      ),
      hintStyle: TextStyle(
        color: Colors.white.withValues(alpha: 0.3),
        fontSize: 13.5,
      ),
      prefixIcon: Icon(
        prefixIcon,
        color: AppColor.primary.withValues(alpha: 0.85),
        size: 20,
      ),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: AppColor.background.withValues(alpha: 0.75),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColor.primary, width: 1.4),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.redAccent.withValues(alpha: 0.8)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ConnectHeaderPulse(pulseAnimation: _pulseAnimation),
          const SizedBox(height: 18),
          const EspWifiGuideCard(),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColor.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Network & Account Credentials',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _ssidController,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                    textInputAction: TextInputAction.next,
                    decoration: _buildInputDecoration(
                      label: 'Wi-Fi SSID',
                      hint: 'Enter your home Wi-Fi name',
                      prefixIcon: Icons.router_outlined,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Wi-Fi SSID is required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                    textInputAction: TextInputAction.done,
                    decoration: _buildInputDecoration(
                      label: 'Wi-Fi Password',
                      hint: 'Enter your Wi-Fi password',
                      prefixIcon: Icons.lock_outline_rounded,
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() => _obscurePassword = !_obscurePassword);
                        },
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: Colors.white.withValues(alpha: 0.55),
                          size: 20,
                        ),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Wi-Fi password is required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  LockedUserIdField(userId: _resolvedUserId),
                  const SizedBox(height: 22),
                  ConnectSubmitButton(
                    isConnecting: _isConnecting,
                    isSent: _isSent,
                    onPressed: _handleConnect,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}