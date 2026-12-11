import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/colors.dart';

/// Card surface style, measured from the Penpot file.
///
/// * [standard] — solid white, 20px radius, soft navy shadow (week/critical cards).
/// * [raised] — white -> #F7FAFE gradient, 22px radius, stronger shadow
///   ("Today's schedule", other featured list cards).
/// * [hero] — same gradient, 28px radius, deepest shadow (Home "Next dose").
enum CareSyncCardStyle { standard, raised, hero }

/// White rounded card used across CareSync.
///
/// "Floating" card: the Penpot shadow (navy #1A2E44, never black), a slight
/// lift + stronger shadow on hover (web/desktop), and `InkWell` press feedback
/// on tap. [margin] defaults to zero — spacing is applied by the caller.
class CareSyncCard extends StatefulWidget {
  const CareSyncCard({
    super.key,
    required this.child,
    this.padding,
    this.margin = EdgeInsets.zero,
    this.onTap,
    this.color,
    this.radius,
    this.hoverable = true,
    this.style = CareSyncCardStyle.standard,
  });

  /// Featured list card: gradient surface, 22px radius, raised shadow.
  const CareSyncCard.raised({
    super.key,
    required this.child,
    this.margin = EdgeInsets.zero,
    this.onTap,
    this.color,
    this.hoverable = true,
  })  : padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        radius = CareSyncRadius.raised,
        style = CareSyncCardStyle.raised;

  /// The Home "Next dose" hero: gradient surface, 28px radius, deep shadow.
  const CareSyncCard.hero({
    super.key,
    required this.child,
    this.margin = EdgeInsets.zero,
    this.onTap,
    this.color,
    this.hoverable = true,
  })  : padding = const EdgeInsets.all(24),
        radius = CareSyncRadius.hero,
        style = CareSyncCardStyle.hero;

  final Widget child;

  /// Overrides the style's default padding when provided.
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry margin;
  final VoidCallback? onTap;

  /// Overrides the style's surface when provided (solid color, no gradient).
  final Color? color;

  /// Overrides the style's default radius when provided.
  final double? radius;

  /// Set false for dense/embedded cards that shouldn't lift on hover.
  final bool hoverable;
  final CareSyncCardStyle style;

  @override
  State<CareSyncCard> createState() => _CareSyncCardState();
}

class _CareSyncCardState extends State<CareSyncCard> {
  bool _hovered = false;

  EdgeInsetsGeometry get _padding => switch (widget.style) {
        CareSyncCardStyle.hero => const EdgeInsets.all(24),
        _ => const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      };

  double get _radius => switch (widget.style) {
        CareSyncCardStyle.standard => CareSyncRadius.card,
        CareSyncCardStyle.raised => CareSyncRadius.raised,
        CareSyncCardStyle.hero => CareSyncRadius.hero,
      };

  List<BoxShadow> get _shadows => switch (widget.style) {
        CareSyncCardStyle.standard => CareSyncShadow.standard,
        CareSyncCardStyle.raised => CareSyncShadow.raised,
        CareSyncCardStyle.hero => CareSyncShadow.hero,
      };

  List<BoxShadow> get _hoverShadows => switch (widget.style) {
        CareSyncCardStyle.standard => CareSyncShadow.raised,
        CareSyncCardStyle.raised => CareSyncShadow.hero,
        CareSyncCardStyle.hero => const [
            BoxShadow(color: Color(0x331A2E44), blurRadius: 34, offset: Offset(0, 12)),
          ],
      };

  @override
  Widget build(BuildContext context) {
    final BorderRadius borderRadius = BorderRadius.circular(widget.radius ?? _radius);
    final bool lifted = widget.hoverable && _hovered;
    final bool hasGradient = widget.color == null && widget.style != CareSyncCardStyle.standard;

    final Widget inner = Padding(
      padding: widget.padding ?? _padding,
      child: widget.child,
    );

    // `Ink` paints the fill into the Material layer so the InkWell splash
    // stays visible above both solid and gradient surfaces.
    Widget card = Material(
      type: MaterialType.transparency,
      child: Ink(
        decoration: BoxDecoration(
          color: hasGradient ? null : (widget.color ?? CareSyncColors.surface),
          gradient: hasGradient ? CareSyncGradients.heroSurface : null,
          borderRadius: borderRadius,
        ),
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: borderRadius,
          splashColor: CareSyncColors.accentPale,
          hoverColor: CareSyncColors.accentPale.withOpacity(0.35),
          child: inner,
        ),
      ),
    );

    // "Floating": Penpot resting shadow + a subtle lift on hover.
    card = AnimatedContainer(
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOut,
      transform: Matrix4.translationValues(0, lifted ? -2 : 0, 0),
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: lifted ? _hoverShadows : _shadows,
      ),
      child: card,
    );

    // Handle negative margins (Padding doesn't support negative values).
    // Split margin into positive (Padding) and negative (Transform.translate) components.
    final EdgeInsetsGeometry margin = widget.margin;
    final EdgeInsets resolvedMargin = margin.resolve(Directionality.of(context));
    final bool hasNegativeMargin =
        resolvedMargin.top < 0 ||
        resolvedMargin.bottom < 0 ||
        resolvedMargin.left < 0 ||
        resolvedMargin.right < 0;

    Widget result = card;

    if (hasNegativeMargin) {
      // Apply negative margin via Transform.translate
      result = Transform.translate(
        offset: Offset(
          resolvedMargin.left < 0 ? resolvedMargin.left : 0,
          resolvedMargin.top < 0 ? resolvedMargin.top : 0,
        ),
        child: result,
      );
      // Apply remaining positive margin via Padding
      final EdgeInsets positiveMargin = EdgeInsets.only(
        top: resolvedMargin.top > 0 ? resolvedMargin.top : 0,
        bottom: resolvedMargin.bottom > 0 ? resolvedMargin.bottom : 0,
        left: resolvedMargin.left > 0 ? resolvedMargin.left : 0,
        right: resolvedMargin.right > 0 ? resolvedMargin.right : 0,
      );
      result = Padding(padding: positiveMargin, child: result);
    } else {
      result = Padding(padding: margin, child: result);
    }

    return MouseRegion(
      onEnter: (_) {
        if (widget.hoverable && mounted) setState(() => _hovered = true);
      },
      onExit: (_) {
        if (widget.hoverable && mounted) setState(() => _hovered = false);
      },
      child: result,
    );
  }
}
