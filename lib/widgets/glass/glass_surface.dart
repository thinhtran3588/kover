import 'dart:ui';

import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:kover/riverpod/providers/theme.dart' hide Theme;
import 'package:kover/utils/constants/layout_constants.dart';
import 'package:kover/utils/safe_platform.dart';
import 'package:material_ui/material_ui.dart';

/// A floating "liquid glass" surface: blurred backdrop, translucent tint, thin
/// light rim and soft shadow. Only meant for floating navigation and control
/// layers, never for content.
///
/// With [edge] it is a full-width bar edge instead: no radius, rim or shadow.
///
/// Falls back to a solid surface when transparency is reduced, in high
/// contrast, in the black theme, or in the outlined theme.
class GlassSurface extends ConsumerWidget {
  // Lighter blur on Android, where backdrop filters are costlier.
  static double get _sigma => SafePlatform.isAndroid ? 20.0 : 30.0;
  static const double _defaultTintAlpha = 0.35;
  static const double _edgeTintAlpha = 0.6;

  // Saturation 1.8 colour matrix.
  static const List<double> _saturate = [
    1.6276, -0.5724, -0.0552, 0, 0, //
    -0.1716, 1.2284, -0.0568, 0, 0, //
    -0.1716, -0.5724, 1.744, 0, 0, //
    0, 0, 0, 1, 0, //
  ];

  final Widget child;
  final BorderRadius borderRadius;

  /// A full-width bar edge: no radius, rim or shadow.
  final bool edge;

  /// How opaque the tint over the blur is. Raise it for surfaces that hold
  /// text over arbitrary content, such as dialogs and sheets.
  final double tintAlpha;

  const GlassSurface({
    super.key,
    required this.child,
    this.edge = false,
    this.tintAlpha = _defaultTintAlpha,
    this.borderRadius = const BorderRadius.all(
      Radius.circular(LayoutConstants.smallBorderRadius),
    ),
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final borderRadius = edge ? BorderRadius.zero : this.borderRadius;
    // Ink splashes of the content must paint above the glass.
    final child = Material(type: MaterialType.transparency, child: this.child);
    final colors = Theme.of(context).colorScheme;
    final theme = ref.watch(themeProvider.select((value) => value.value));
    final solid =
        (theme?.reduceTransparency ?? false) ||
        (theme?.outlined ?? false) ||
        theme?.mode == KoverThemeMode.black ||
        MediaQuery.highContrastOf(context);

    if (solid) {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: edge ? colors.surface : colors.surfaceContainer,
          borderRadius: borderRadius,
          border: (theme?.outlined ?? false) && !edge
              ? Border.all(color: colors.outline, width: 2.0)
              : null,
        ),
        child: ClipRRect(borderRadius: borderRadius, child: child),
      );
    }

    final dark = Theme.of(context).brightness == Brightness.dark;
    final tint = colors.surface.withValues(
      alpha: edge ? _edgeTintAlpha : tintAlpha,
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: edge
            ? null
            : [
                BoxShadow(
                  color: colors.shadow.withValues(alpha: dark ? 0.4 : 0.18),
                  blurRadius: 24.0,
                  offset: const Offset(0, 8),
                ),
              ],
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter.grouped(
          // Blur plus a saturation boost, like Apple's vibrant materials.
          filter: ImageFilter.compose(
            outer: const ColorFilter.matrix(_saturate),
            inner: ImageFilter.blur(sigmaX: _sigma, sigmaY: _sigma),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: borderRadius,
              // Specular highlight fading from the top edge.
              gradient: edge
                  ? null
                  : LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color.alphaBlend(
                          Colors.white.withValues(alpha: dark ? 0.08 : 0.35),
                          tint,
                        ),
                        tint,
                      ],
                    ),
              color: edge ? tint : null,
              border: edge
                  ? null
                  : Border.all(
                      color: Colors.white.withValues(alpha: dark ? 0.18 : 0.6),
                      width: 1.0,
                    ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
