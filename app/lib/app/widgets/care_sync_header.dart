import 'package:flutter/material.dart';

import '../theme/colors.dart';

/// Light screen header from Penpot: navy title on the pale screen background,
/// with optional 36px circular icon buttons on either side.
///
/// The dark navy treatment in the design is used only on Home, which uses its
/// own custom header in `features/home/home_screen.dart`.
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

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    return Padding(
      // The status bar overlays the app; push header content below it.
      padding: EdgeInsets.only(top: MediaQuery.viewPaddingOf(context).top),
      child: Container(
        color: Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Row(
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 12)],
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontWeight: FontWeight.w800,
                  fontSize: titleSize,
                  color: CareSyncColors.ink,
                ),
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}

/// 36px circular header button. `filled` uses Penpot's dark gradient
/// (add buttons); otherwise a white circle with a navy icon.
class CareSyncIconButton extends StatelessWidget {
  const CareSyncIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.filled = false,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final bool filled;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final Widget button = SizedBox(
      width: 36,
      height: 36,
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: filled ? null : CareSyncColors.surface,
            gradient: filled
                ? const LinearGradient(
                    colors: [CareSyncColors.actionStart, CareSyncColors.actionEnd],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
          ),
          child: InkWell(
            onTap: onPressed,
            child: Icon(
              icon,
              size: 17,
              color: filled ? CareSyncColors.surface : CareSyncColors.ink,
            ),
          ),
        ),
      ),
    );

    return tooltip == null ? button : Tooltip(message: tooltip!, child: button);
  }
}
