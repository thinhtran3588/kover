import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:kover/riverpod/providers/theme.dart' hide Theme;
import 'package:kover/utils/constants/layout_constants.dart';
import 'package:kover/widgets/glass/glass_route_group.dart';
import 'package:kover/widgets/glass/glass_surface.dart';
import 'package:material_ui/material_ui.dart';

/// Shows [builder] in a modal bottom sheet drawn on a [GlassSurface].
///
/// Opens on the root navigator, so it covers the floating navigation, and
/// skips the animation when animations are reduced.
Future<T?> showGlassBottomSheet<T>({
  required BuildContext context,
  required WidgetRef ref,
  required WidgetBuilder builder,
  bool isScrollControlled = true,
  bool useSafeArea = true,
  BoxConstraints? constraints,
}) {
  final reduceAnimations =
      ref.read(themeProvider).value?.reduceAnimations ??
      const ThemeModel().reduceAnimations;

  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: isScrollControlled,
    useSafeArea: useSafeArea,
    constraints: constraints,
    backgroundColor: Colors.transparent,
    elevation: 0,
    showDragHandle: false,
    sheetAnimationStyle: reduceAnimations
        ? const AnimationStyle(duration: .zero, reverseDuration: .zero)
        : null,
    builder: (context) => GlassBackdropGroup(
      child: GlassSurface(
        tintAlpha: 0.8,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(28.0),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const _DragHandle(),
            Flexible(child: builder(context)),
          ],
        ),
      ),
    ),
  );
}

class _DragHandle extends StatelessWidget {
  const _DragHandle();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: LayoutConstants.smallPadding,
      ),
      child: Container(
        width: 32.0,
        height: 4.0,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(
            alpha: 0.4,
          ),
          borderRadius: BorderRadius.circular(2.0),
        ),
      ),
    );
  }
}
