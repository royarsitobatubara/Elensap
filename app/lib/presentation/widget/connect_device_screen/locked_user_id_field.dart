import 'package:app/core/app_color.dart';
import 'package:flutter/material.dart';

class LockedUserIdField extends StatelessWidget {
  final String userId;

  const LockedUserIdField({
    super.key,
    required this.userId,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      initialValue: userId,
      readOnly: true,
      canRequestFocus: false,
      style: TextStyle(
        color: Colors.white.withValues(alpha: 0.75),
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        labelText: 'User ID (Logged In)',
        labelStyle: TextStyle(
          color: Colors.white.withValues(alpha: 0.55),
          fontSize: 13.5,
        ),
        prefixIcon: Icon(
          Icons.badge_outlined,
          color: AppColor.primary.withValues(alpha: 0.75),
          size: 20,
        ),
        suffixIcon: Icon(
          Icons.lock_outline_rounded,
          color: Colors.white.withValues(alpha: 0.35),
          size: 18,
        ),
        filled: true,
        fillColor: AppColor.background.withValues(alpha: 0.45),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: Colors.white.withValues(alpha: 0.06),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: Colors.white.withValues(alpha: 0.12),
          ),
        ),
      ),
    );
  }
}