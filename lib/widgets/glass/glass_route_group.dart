import 'package:material_ui/material_ui.dart';

/// A [BackdropGroup] that keeps the same [BackdropKey] across rebuilds, so the
/// glass layers below it share one backdrop read.
///
/// Overlapping glass layers must not share a group, so use one per route or
/// overlay layer, never one for the whole app.
class GlassBackdropGroup extends StatefulWidget {
  final Widget child;

  const GlassBackdropGroup({super.key, required this.child});

  @override
  State<GlassBackdropGroup> createState() => _GlassBackdropGroupState();
}

class _GlassBackdropGroupState extends State<GlassBackdropGroup> {
  final _key = BackdropKey();

  @override
  Widget build(BuildContext context) {
    return BackdropGroup(backdropKey: _key, child: widget.child);
  }
}

/// Wraps the page of every route in its own [GlassBackdropGroup], then applies
/// the [inner] platform transition.
class GlassRouteTransitionsBuilder extends PageTransitionsBuilder {
  final PageTransitionsBuilder inner;

  const GlassRouteTransitionsBuilder(this.inner);

  /// Wraps every builder of [theme].
  static PageTransitionsTheme wrap(PageTransitionsTheme theme) {
    return PageTransitionsTheme(
      builders: {
        for (final entry in theme.builders.entries)
          entry.key: GlassRouteTransitionsBuilder(entry.value),
      },
    );
  }

  @override
  bool operator ==(Object other) =>
      other is GlassRouteTransitionsBuilder && other.inner == inner;

  @override
  int get hashCode => inner.hashCode;

  @override
  DelegatedTransitionBuilder? get delegatedTransition =>
      inner.delegatedTransition;

  @override
  Duration get transitionDuration => inner.transitionDuration;

  @override
  Duration get reverseTransitionDuration => inner.reverseTransitionDuration;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return inner.buildTransitions(
      route,
      context,
      animation,
      secondaryAnimation,
      GlassBackdropGroup(child: child),
    );
  }
}
