import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'pressable_scale.dart';

enum PillStyle { primary, glass, white }

class PillButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback onTap;
  final PillStyle style;
  final bool expand;

  const PillButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.style = PillStyle.primary,
    this.expand = true,
  });

  @override
  Widget build(BuildContext context) {
    final Color fg;
    final BoxDecoration deco;

    if (style == PillStyle.primary) {
      fg = const Color(0xFF04140D);
      deco = BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primaryDark),
      );
    } else if (style == PillStyle.white) {
      fg = const Color(0xFF081C13);
      deco = BoxDecoration(
        color: const Color(0xFFE6F4ED),
        borderRadius: BorderRadius.circular(16),
      );
    } else {
      // Glass button di dark mode
      fg = AppColors.primaryDark;
      deco = BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line, width: 1),
      );
    }

    return PressableScale(
      onTap: onTap,
      child: Container(
        height: 58,
        width: expand ? double.infinity : null,
        padding: const EdgeInsets.symmetric(horizontal: 26),
        decoration: deco,
        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, color: fg, size: 22),
              const SizedBox(width: 10),
            ],
            Text(
              label,
              style: TextStyle(
                color: fg,
                fontSize: 16,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
