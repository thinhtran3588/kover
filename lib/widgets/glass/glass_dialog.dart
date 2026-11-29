import 'package:kover/utils/constants/layout_constants.dart';
import 'package:kover/widgets/glass/glass_route_group.dart';
import 'package:kover/widgets/glass/glass_surface.dart';
import 'package:material_ui/material_ui.dart';

/// Shows a [GlassDialog] built by [builder] over a dimmed barrier.
Future<T?> showGlassDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool useRootNavigator = true,
}) {
  return showDialog<T>(
    context: context,
    useRootNavigator: useRootNavigator,
    builder: builder,
  );
}

/// An alert dialog drawn on a [GlassSurface], so the page behind it shows
/// through blurred.
class GlassDialog extends StatelessWidget {
  static const double _minWidth = 280.0;
  static const double _maxWidth = 560.0;
  static const double _radius = 28.0;
  static const double _padding = 24.0;
  static const double _tintAlpha = 0.8;

  final Widget? title;
  final Widget? content;
  final List<Widget> actions;

  const GlassDialog({
    super.key,
    this.title,
    this.content,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GlassBackdropGroup(
      child: Padding(
        padding:
            const EdgeInsets.symmetric(
              horizontal: LayoutConstants.largePadding,
              vertical: LayoutConstants.mediumPadding,
            ).copyWith(
              bottom:
                  LayoutConstants.mediumPadding +
                  MediaQuery.viewInsetsOf(context).bottom,
            ),
        child: Center(
          child: Semantics(
            scopesRoute: true,
            namesRoute: true,
            explicitChildNodes: true,
            label: MaterialLocalizations.of(context).alertDialogLabel,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: _minWidth,
                maxWidth: _maxWidth,
              ),
              child: IntrinsicWidth(
                child: GlassSurface(
                  tintAlpha: _tintAlpha,
                  borderRadius: const BorderRadius.all(
                    Radius.circular(_radius),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(_padding),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (title != null)
                            DefaultTextStyle(
                              style: theme.textTheme.headlineSmall!,
                              child: title!,
                            ),
                          if (title != null && content != null)
                            const SizedBox(height: 16.0),
                          if (content != null)
                            DefaultTextStyle(
                              style: theme.textTheme.bodyMedium!.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                              child: content!,
                            ),
                          if (actions.isNotEmpty) ...[
                            const SizedBox(height: 24.0),
                            Align(
                              alignment: Alignment.centerRight,
                              child: OverflowBar(
                                alignment: MainAxisAlignment.end,
                                spacing: 8.0,
                                overflowSpacing: 8.0,
                                children: actions,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
