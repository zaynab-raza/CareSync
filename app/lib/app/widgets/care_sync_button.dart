import 'package:flutter/material.dart';

import '../theme/colors.dart';

enum CareSyncButtonVariant { filled, outline }

/// CareSync button: filled ink or outline pill.
class CareSyncButton extends StatelessWidget {
  const CareSyncButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = CareSyncButtonVariant.filled,
    this.expanded = false,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final CareSyncButtonVariant variant;
  final bool expanded;
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    final bool filled = variant == CareSyncButtonVariant.filled;

    Widget content = Row(
      mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[icon!, const SizedBox(width: 8)],
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Manrope',
            fontWeight: FontWeight.w700,
            fontSize: 12.5,
            color: filled ? CareSyncColors.surface : CareSyncColors.ink,
          ),
        ),
      ],
    );

    final button = GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        constraints: const BoxConstraints(minHeight: 44),
        decoration: BoxDecoration(
          color: filled ? CareSyncColors.ink : CareSyncColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: filled ? null : Border.all(color: CareSyncColors.accentSoft),
        ),
        child: content,
      ),
    );

    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}
