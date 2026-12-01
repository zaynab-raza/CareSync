import 'package:flutter/material.dart';

import '../theme/colors.dart';

/// White rounded card, 18px radius.
///
/// "Floating" card: a subtle resting shadow, a slight lift + stronger shadow
/// on hover (web/desktop), and `InkWell` press feedback on tap. Uses Material
/// [Card] + [InkWell] so it clips contents and works in any parent. [margin]
/// defaults to zero — spacing is applied by the caller.
class CareSyncCard extends StatefulWidget {
  const CareSyncCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin = EdgeInsets.zero,
    this.onTap,
    this.color = CareSyncColors.surface,
    this.radius = 18,
    this.hoverable = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final VoidCallback? onTap;
  final Color color;
  final double radius;

  /// Set false for dense/embedded cards that shouldn't lift on hover.
  final bool hoverable;

  @override
  State<CareSyncCard> createState() => _CareSyncCardState();
}

class _CareSyncCardState extends State<CareSyncCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final BorderRadius borderRadius = BorderRadius.circular(widget.radius);
    final bool lifted = widget.hoverable && _hovered;

    final Widget inner = Padding(padding: widget.padding, child: widget.child);

    Widget card = Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: widget.color,
      shadowColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: borderRadius),
      clipBehavior: Clip.antiAlias,
      child: widget.onTap == null
          ? inner
          : InkWell(
              onTap: widget.onTap,
              borderRadius: borderRadius,
              splashColor: CareSyncColors.accentPale,
              hoverColor: CareSyncColors.accentPale,
              child: inner,
            ),
    );

    // "Floating": resting shadow + lift on hover. AnimatedContainer smooths it.
    card = AnimatedContainer(
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOut,
      transform: Matrix4.translationValues(0, lifted ? -2 : 0, 0),
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: [
          BoxShadow(
            color: Color(0x1A000000),
            blurRadius: lifted ? 18 : 10,
            offset: Offset(0, lifted ? 6 : 3),
          ),
        ],
      ),
      child: card,
    );

    return Padding(
      padding: widget.margin,
      child: MouseRegion(
        onEnter: (_) { if (widget.hoverable && mounted) setState(() => _hovered = true); },
        onExit: (_) { if (widget.hoverable && mounted) setState(() => _hovered = false); },
        child: card,
      ),
    );
  }
}
