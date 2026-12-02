import 'package:app/core/app_image.dart';
import 'package:flutter/material.dart';

class Initial extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Image.asset(
        AppImage.logo,
        width: 180,
        height: 180,
      ),
    );
  }
}