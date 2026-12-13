import 'package:flutter/material.dart';

class RoastTradeLogo extends StatelessWidget {
  const RoastTradeLogo({super.key, this.size = 40});

  final double size;

  static const String assetPath = 'assets/images/logo_roasttrade.png';

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      assetPath,
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return Icon(
          Icons.local_cafe,
          size: size * 0.75,
          color: const Color(0xFFD98A29),
        );
      },
    );
  }
}
