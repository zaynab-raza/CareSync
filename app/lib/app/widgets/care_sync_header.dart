import 'package:flutter/material.dart';

import '../theme/colors.dart';

/// Dark navy app header (Penpot `header` / `home-header`), title in Manrope 800.
class CareSyncHeader extends StatelessWidget implements PreferredSizeWidget {
  const CareSyncHeader({
    super.key,
    required this.title,
    this.leading,
    this.trailing,
    this.titleSize = 20,
  });

  final String title;
  final Widget? leading;
  final Widget? trailing;
  final double titleSize;

  /// Required for `Scaffold.appBar`.
  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: CareSyncColors.ink,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 12)],
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontWeight: FontWeight.w800,
                fontSize: titleSize,
                color: CareSyncColors.surface,
              ),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}
