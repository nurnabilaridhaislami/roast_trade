import 'dart:convert';

import 'package:flutter/material.dart';

import 'file_image_stub.dart'
    if (dart.library.io) 'file_image_io.dart';

class ProductImageOption {
  const ProductImageOption(this.label, this.assetPath);

  final String label;
  final String assetPath;
}

const List<ProductImageOption> kAvailableProductImages = [
  ProductImageOption('Espresso For Milk', 'assets/images/espresso_for_milk.jpeg'),
  ProductImageOption('Pattimura', 'assets/images/pattimura.jpeg'),
  ProductImageOption('Siliwangi', 'assets/images/siliwangi.jpeg'),
  ProductImageOption('Rancidang Wanoja', 'assets/images/rancidang_wanoja.jpeg'),
  ProductImageOption('Flores Bajawa', 'assets/images/flores_bajawa.jpeg'),
  ProductImageOption('Generative Mix', 'assets/images/generative_mix.jpeg'),
  ProductImageOption('Regular Mix', 'assets/images/regular_mix.jpeg'),
  ProductImageOption('Advanced Mix', 'assets/images/advanced_mix.jpeg'),
  ProductImageOption('Gayo Fullwash', 'assets/images/gayo.jpeg'),
  ProductImageOption('Procative Mix', 'assets/images/procative_mix.jpeg'),
  ProductImageOption('Kamojang Natural', 'assets/images/kamojang.jpeg'),
  ProductImageOption('Gayo Avatara', 'assets/images/gayo_avatara.jpeg'),
  ProductImageOption('Pangalengan Natural', 'assets/images/pangalengan.jpeg'),
  ProductImageOption(
    'Manglayang Karlina',
    'assets/images/manglayang_karlina.jpeg',
  ),
  ProductImageOption('Crimson Bloom', 'assets/images/crimson_bloom.jpeg'),
];

class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.backgroundColor = const Color(0xFFEDE3D9),
    this.fallbackIconSize = 44,
  });

  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final Color backgroundColor;
  final double fallbackIconSize;

  @override
  Widget build(BuildContext context) {
    final cleanUrl = imageUrl.trim();
    Widget child;
    if (cleanUrl.isEmpty) {
      child = _fallback();
    } else if (cleanUrl.startsWith('http://') ||
        cleanUrl.startsWith('https://')) {
      child = Image.network(
        cleanUrl,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, _, _) => _fallback(),
      );
    } else if (cleanUrl.startsWith('data:image/')) {
      final commaIndex = cleanUrl.indexOf(',');
      if (commaIndex != -1) {
        try {
          final bytes = base64Decode(cleanUrl.substring(commaIndex + 1));
          child = Image.memory(
            bytes,
            width: width,
            height: height,
            fit: fit,
            errorBuilder: (_, _, _) => _fallback(),
          );
        } catch (_) {
          child = _fallback();
        }
      } else {
        child = _fallback();
      }
    } else if (cleanUrl.startsWith('assets/')) {
      child = Image.asset(
        cleanUrl,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, _, _) => _fallback(),
      );
    } else {
      child = buildLocalFileImage(
        cleanUrl,
        width: width,
        height: height,
        fit: fit,
        fallback: _fallback,
      );
    }

    final container = Container(
      width: width,
      height: height,
      color: backgroundColor,
      child: child,
    );

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: container);
    }
    return container;
  }

  Widget _fallback() {
    return Center(
      child: Icon(
        Icons.coffee,
        size: fallbackIconSize,
        color: const Color(0xFF2B1610),
      ),
    );
  }
}
