import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';

class _TabItem {
  final IconData icon;
  final IconData selectedIcon;
  final String label;

  const _TabItem(this.icon, this.selectedIcon, this.label);
}

class GlassTabBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  const GlassTabBar({
    super.key,
    required this.selectedIndex,
    required this.onChanged,
  });

  static const _items = <_TabItem>[
    _TabItem(Icons.home_outlined, Icons.home_rounded, 'Beranda'),
    _TabItem(
      Icons.document_scanner_outlined,
      Icons.document_scanner_rounded,
      'Deteksi',
    ),
    _TabItem(Icons.insights_outlined, Icons.insights_rounded, 'Riwayat'),
    _TabItem(Icons.eco_outlined, Icons.eco_rounded, 'Mitigasi'),
    _TabItem(Icons.smart_toy_outlined, Icons.smart_toy_rounded, 'FusaBot'),
    _TabItem(Icons.person_outline_rounded, Icons.person_rounded, 'Profil'),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.line),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF183229).o(0.10),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final showLabels = constraints.maxWidth >= 390;
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  for (var i = 0; i < _items.length; i++)
                    _TabButton(
                      item: _items[i],
                      selected: i == selectedIndex,
                      showLabel: showLabels,
                      onTap: () {
                        if (i != selectedIndex) {
                          HapticFeedback.selectionClick();
                          onChanged(i);
                        }
                      },
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  final _TabItem item;
  final bool selected;
  final bool showLabel;
  final VoidCallback onTap;

  const _TabButton({
    required this.item,
    required this.selected,
    required this.showLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.symmetric(
            horizontal: selected && showLabel ? 12 : 8,
            vertical: 11,
          ),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary.o(0.12) : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                selected ? item.selectedIcon : item.icon,
                size: 24,
                color: selected ? AppColors.primary : AppColors.muted,
              ),
              if (showLabel)
                AnimatedSize(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  child: selected
                      ? Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: Text(
                            item.label,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
