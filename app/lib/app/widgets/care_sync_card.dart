import 'package:flutter/material.dart';

import '../theme/colors.dart';

/// White rounded card, 18px radius, no shadow (matches Penpot).
///
/// Uses Material [Card] + [InkWell] so it clips its contents and sits in any
/// parent (Column, Row+Expanded, ListView) without overflow. [margin] defaults
/// to zero — spacing is applied by the caller.
class CareSyncCard extends StatelessWidget {
  const CareSyncCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin = EdgeInsets.zero,
    this.onTap,
    this.color = CareSyncColors.surface,
    this.radius = 18,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final VoidCallback? onTap;
  final Color color;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final BorderRadius borderRadius = BorderRadius.circular(radius);

    final Widget inner = Padding(padding: padding, child: child);

    final Widget card = Card(
      margin: margin,
      elevation: 0,
      color: color,
      shadowColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: borderRadius),
      clipBehavior: Clip.antiAlias,
      child: onTap == null
          ? inner
          : InkWell(
              onTap: onTap,
              borderRadius: borderRadius,
              child: inner,
            ),
    );

    return card;
  }
}
