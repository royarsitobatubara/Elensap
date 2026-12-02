import 'package:app/core/app_color.dart';
import 'package:flutter/material.dart';

class ConnectHeaderPulse extends StatelessWidget {
  final Animation<double> pulseAnimation;

  const ConnectHeaderPulse({
    super.key,
    required this.pulseAnimation,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColor.primary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'ESP PROVISIONING',
                    style: TextStyle(
                      color: AppColor.primary.withValues(alpha: 0.9),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.3,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              const Text(
                'Connect Device',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.4,
                ),
              ),
            ],
          ),
        ),
        ScaleTransition(
          scale: pulseAnimation,
          child: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColor.surface,
              border: Border.all(
                color: AppColor.primary.withValues(alpha: 0.45),
                width: 1.4,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColor.primary.withValues(alpha: 0.2),
                  blurRadius: 16,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: const Icon(
              Icons.wifi_tethering_rounded,
              color: AppColor.primary,
              size: 24,
            ),
          ),
        ),
      ],
    );
  }
}