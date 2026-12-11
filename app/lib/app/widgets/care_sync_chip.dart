import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/colors.dart';

/// Small pill chip. `active` => periwinkle fill with navy text; otherwise a
/// white chip with a soft highlight border.
class CareSyncChip extends StatelessWidget {
  const CareSyncChip({
    super.key,
    required this.label,
    this.active = false,
    this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      decoration: BoxDecoration(
        color: active ? CareSyncColors.periwinkle : CareSyncColors.surface,
        borderRadius: BorderRadius.circular(999),
        border: active ? null : Border.all(color: CareSyncColors.accentPale),
      ),
      child: Text(
        label,
        style: CareSyncTypography.chip.copyWith(
          color: active ? CareSyncColors.ink : CareSyncColors.inkMuted,
        ),
      ),
    );
    if (onTap == null) return chip;
    return GestureDetector(onTap: onTap, child: chip);
  }
}
