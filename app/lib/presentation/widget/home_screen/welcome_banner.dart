import 'package:app/core/app_color.dart';
import 'package:flutter/material.dart';

class WelcomeBanner extends StatelessWidget {
  final String username;
  final String time;
  const WelcomeBanner({super.key, required this.username, required this.time});

  @override
  Widget build(BuildContext context) {
    return Column(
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
              time.toUpperCase(),
              style: TextStyle(
                color: AppColor.primary.withValues(alpha: 0.9),
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.3,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        RichText(
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          text: TextSpan(
            style: const TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
              height: 1.15,
            ),
            children: [
              const TextSpan(text: 'Welcome, '),
              TextSpan(
                text: username,
                style: const TextStyle(
                  color: AppColor.primary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}