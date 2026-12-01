import 'package:flutter/material.dart';

import '../theme/colors.dart';

/// Small pill chip. `active` => ink fill, else pale.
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: active ? CareSyncColors.ink : CareSyncColors.pale,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'InterTight',
          fontWeight: FontWeight.w600,
          fontSize: 10.5,
          color: active ? CareSyncColors.surface : CareSyncColors.inkMuted,
        ),
      ),
    );
    if (onTap == null) return chip;
    return GestureDetector(onTap: onTap, child: chip);
  }
}
