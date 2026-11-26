import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Fondo datar dengan satu aksen hijau muda.
/// Fotografi tidak mengganggu pembacaan kartu dan status data.
class FarmBackground extends StatelessWidget {
  const FarmBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(color: AppColors.canvas);
  }
}
