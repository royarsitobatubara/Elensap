import 'package:app/core/app_color.dart';
import 'package:flutter/material.dart';

class ConnectSubmitButton extends StatelessWidget {
  final bool isConnecting;
  final bool isSent;
  final VoidCallback onPressed;

  const ConnectSubmitButton({
    super.key,
    required this.isConnecting,
    required this.isSent,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: isConnecting ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: isSent ? const Color(0xFF10B981) : AppColor.primary,
          disabledBackgroundColor: AppColor.primary.withValues(alpha: 0.45),
          foregroundColor: AppColor.surface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 240),
          child: isConnecting
              ? const Row(
                  key: ValueKey('loading'),
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: AppColor.surface,
                      ),
                    ),
                    SizedBox(width: 10),
                    Text(
                      'Sending to ESP...',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                )
              : isSent
                  ? const Row(
                      key: ValueKey('sent'),
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          size: 20,
                          color: Colors.white,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Configuration Sent',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    )
                  : const Row(
                      key: ValueKey('idle'),
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.send_rounded,
                          size: 19,
                          color: AppColor.surface,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Connect & Configure',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
        ),
      ),
    );
  }
}