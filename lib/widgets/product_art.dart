import 'package:flutter/material.dart';

import '../models/product.dart';

class ProductArt extends StatelessWidget {
  const ProductArt({super.key, required this.product, this.size = 88});

  final Product product;
  final double size;

  static IconData iconFor(Product p) {
    const icons = [
      Icons.headphones,
      Icons.backpack,
      Icons.local_cafe,
      Icons.directions_run,
      Icons.water_drop,
      Icons.lightbulb_outline,
      Icons.watch,
      Icons.checkroom,
    ];
    return icons[p.iconDataIndex % icons.length];
  }

  static List<Color> colorsFor(Product p) {
    const palettes = [
      [Color(0xFF5C6BC0), Color(0xFF7986CB)],
      [Color(0xFF6D4C41), Color(0xFF8D6E63)],
      [Color(0xFF00897B), Color(0xFF4DB6AC)],
      [Color(0xFFE53935), Color(0xFFEF5350)],
      [Color(0xFF039BE5), Color(0xFF29B6F6)],
      [Color(0xFFFDD835), Color(0xFFFFEE58)],
      [Color(0xFF3949AB), Color(0xFF5C6BC0)],
      [Color(0xFF6A1B9A), Color(0xFF8E24AA)],
    ];
    final i = p.iconDataIndex % palettes.length;
    return palettes[i];
  }

  @override
  Widget build(BuildContext context) {
    final c = colorsFor(product);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: LinearGradient(
          colors: c,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Icon(
        iconFor(product),
        color: Colors.white.withValues(alpha: 0.92),
        size: size * 0.45,
      ),
    );
  }
}
