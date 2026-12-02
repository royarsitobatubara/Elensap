import 'package:app/core/app_color.dart';
import 'package:app/data/elensap_database.dart';
import 'package:app/data/firebase_service.dart';
import 'package:app/data/list/category_list.dart';
import 'package:app/data/list/room_list.dart';
import 'package:app/data/model/category_model.dart';
import 'package:app/data/model/device_model.dart';
import 'package:app/data/model/room_model.dart';
import 'package:app/presentation/widget/elensap_ambient_background.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ActionScreen extends StatefulWidget {
  final bool? isEditMode;

  const ActionScreen({
    super.key,
    this.isEditMode,
  });

  @override
  State<ActionScreen> createState() => _ActionScreenState();
}

class _ActionScreenState extends State<ActionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _deviceNameController = TextEditingController();

  late int _selectedRoomId;
  late int _selectedCategoryId;
  DeviceModel? _editingDevice;
  bool _isSaving = false;
  bool _initializedFromExtra = false;

  bool _resolveIsEdit(BuildContext context) {
    if (widget.isEditMode != null) return widget.isEditMode!;
    return GoRouterState.of(context).fullPath == '/action/edit';
  }

  @override
  void initState() {
    super.initState();
    _selectedRoomId = roomList.isNotEmpty ? roomList.first.idRoom : 1;
    _selectedCategoryId =
        categoryList.isNotEmpty ? categoryList.first.idCat : 1;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initializedFromExtra) return;
    _initializedFromExtra = true;

    final extra = GoRouterState.of(context).extra;
    if (extra is DeviceModel) {
      _editingDevice = extra;
      _deviceNameController.text = extra.nameDevice;
      _selectedRoomId = extra.roomId;
      _selectedCategoryId = extra.catId;
    }
  }

  @override
  void dispose() {
    _deviceNameController.dispose();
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

  Future<void> _handleSave() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_isSaving) return;

    setState(() => _isSaving = true);

    try {
      final isEdit = _resolveIsEdit(context);
      final name = _deviceNameController.text.trim();

      final activeAccount = await ElensapDatabase.instance.getActiveAccount();
      final userId = _editingDevice?.userId ?? activeAccount?.userId ?? 'RA426784';

      final DeviceModel targetDevice;
      if (isEdit && _editingDevice != null) {
        targetDevice = _editingDevice!.copyWith(
          nameDevice: name,
          roomId: _selectedRoomId,
          catId: _selectedCategoryId,
        );
      } else {
        final newId = await FirebaseService.instance.nextDeviceId(userId);
        targetDevice = DeviceModel(
          idDevice: newId,
          userId: userId,
          nameDevice: name,
          roomId: _selectedRoomId,
          catId: _selectedCategoryId,
          value: null,
          isOn: 1,
        );
      }

      // Kirim ke Firebase Realtime Database (<userId>/devices/<idDevice>) & simpan ke sqflite
      await FirebaseService.instance.saveDevice(targetDevice);

      if (!mounted) return;
      context.pop(targetDevice);
    } catch (_) {
      _showError('Failed to save device to Firebase.');
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  InputDecoration _fieldDecoration({
    required String label,
    required String hint,
    required IconData icon,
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
        icon,
        color: AppColor.primary.withValues(alpha: 0.85),
        size: 20,
      ),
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
    final isEdit = _resolveIsEdit(context);

    return Scaffold(
      backgroundColor: AppColor.background,
      body: ElensapAmbientBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isEdit ? 'UPDATE DEVICE' : 'NEW DEVICE',
                            style: TextStyle(
                              color: AppColor.primary.withValues(alpha: 0.9),
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isEdit ? 'Edit Device' : 'Add Device',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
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
                        TextFormField(
                          controller: _deviceNameController,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                          ),
                          decoration: _fieldDecoration(
                            label: 'Device Name',
                            hint: 'e.g. Ceiling Lamp, Smart AC',
                            icon: Icons.devices_other_rounded,
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Device name is required';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'Category',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.8),
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: categoryList.map((CategoryModel cat) {
                            final selected = cat.idCat == _selectedCategoryId;
                            return GestureDetector(
                              onTap: () {
                                setState(() => _selectedCategoryId = cat.idCat);
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 13,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? AppColor.primary.withValues(alpha: 0.14)
                                      : AppColor.background.withValues(
                                          alpha: 0.7,
                                        ),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: selected
                                        ? AppColor.primary
                                        : Colors.white.withValues(alpha: 0.08),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      cat.iconCat,
                                      size: 17,
                                      color: selected
                                          ? AppColor.primary
                                          : Colors.white.withValues(alpha: 0.65),
                                    ),
                                    const SizedBox(width: 7),
                                    Text(
                                      cat.nameCat,
                                      style: TextStyle(
                                        color: selected
                                            ? AppColor.primary
                                            : Colors.white.withValues(
                                                alpha: 0.85,
                                              ),
                                        fontSize: 12.5,
                                        fontWeight: selected
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'Room (All = Universal)',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.8),
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: roomList.map((RoomModel room) {
                            final selected = room.idRoom == _selectedRoomId;
                            return GestureDetector(
                              onTap: () {
                                setState(() => _selectedRoomId = room.idRoom);
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 13,
                                  vertical: 9,
                                ),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? AppColor.primary.withValues(alpha: 0.14)
                                      : AppColor.background.withValues(
                                          alpha: 0.7,
                                        ),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: selected
                                        ? AppColor.primary
                                        : Colors.white.withValues(alpha: 0.08),
                                  ),
                                ),
                                child: Text(
                                  room.nameRoom,
                                  style: TextStyle(
                                    color: selected
                                        ? AppColor.primary
                                        : Colors.white.withValues(alpha: 0.85),
                                    fontSize: 12.5,
                                    fontWeight: selected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: _isSaving ? null : _handleSave,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColor.primary,
                              disabledBackgroundColor:
                                  AppColor.primary.withValues(alpha: 0.45),
                              foregroundColor: AppColor.surface,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: _isSaving
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.2,
                                      color: AppColor.surface,
                                    ),
                                  )
                                : Text(
                                    isEdit ? 'Save Changes' : 'Add Device',
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                    ),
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
      ),
    );
  }
}