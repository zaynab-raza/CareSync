import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/colors.dart';

enum CareSyncButtonVariant { filled, outline }

/// CareSync button: dark gradient pill or white outline pill (Penpot).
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
          style: CareSyncTypography.button.copyWith(
            color: filled ? CareSyncColors.surface : CareSyncColors.ink,
          ),
        ),
      ],
    );

    final button = SizedBox(
      height: 46,
      child: Material(
        color: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(CareSyncRadius.pill)),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: BoxDecoration(
            color: filled ? null : CareSyncColors.surface,
            gradient: filled ? CareSyncGradients.darkAction : null,
            borderRadius: BorderRadius.circular(CareSyncRadius.pill),
            border: filled ? null : Border.all(color: CareSyncColors.background),
          ),
          child: InkWell(
            onTap: onPressed,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: content,
            ),
          ),
        ),
      ),
    );

    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}
