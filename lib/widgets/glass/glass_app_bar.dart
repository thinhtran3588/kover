import 'package:kover/utils/constants/layout_constants.dart';
import 'package:kover/widgets/glass/glass_surface.dart';
import 'package:material_ui/material_ui.dart';

/// The `flexibleSpace` of an [AppBar] on a tab page: glass once the tab's
/// content is scrolled under the bar, nothing while it rests at the top.
///
/// The [Scaffold] must have `extendBodyBehindAppBar` so there is content to
/// blur, and the tab body must pad its top by the app bar height.
class GlassScrolledUnderBackground extends StatefulWidget {
  /// Which scrollables count. Tabs sit in a horizontal page view, so their own
  /// list is at depth 1.
  final ScrollNotificationPredicate notificationPredicate;

  const GlassScrolledUnderBackground({
    super.key,
    this.notificationPredicate = _depthOne,
  });

  static bool _depthOne(ScrollNotification notification) =>
      notification.depth == 1;

  @override
  State<GlassScrolledUnderBackground> createState() =>
      _GlassScrolledUnderBackgroundState();
}

class _GlassScrolledUnderBackgroundState
    extends State<GlassScrolledUnderBackground> {
  ScrollNotificationObserverState? _observer;
  bool _scrolledUnder = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _observer?.removeListener(_onScroll);
    _observer = ScrollNotificationObserver.maybeOf(context)
      ?..addListener(_onScroll);
  }

  @override
  void dispose() {
    _observer?.removeListener(_onScroll);
    super.dispose();
  }

  void _onScroll(ScrollNotification notification) {
    final metrics = notification.metrics;
    if (notification is! ScrollUpdateNotification ||
        !widget.notificationPredicate(notification) ||
        metrics.axis != Axis.vertical) {
      return;
    }

    final scrolledUnder = metrics.extentBefore > 0;
    if (scrolledUnder != _scrolledUnder) {
      setState(() => _scrolledUnder = scrolledUnder);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_scrolledUnder) return const SizedBox.shrink();
    return const GlassSurface(edge: true, child: SizedBox.expand());
  }
}

/// The glass behind a [SliverAppBar], shown once content scrolls under it. Put
/// it in a [Stack] below the [FlexibleSpaceBar] in `flexibleSpace`.
class GlassSliverBackground extends StatelessWidget {
  const GlassSliverBackground({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context
        .dependOnInheritedWidgetOfExactType<FlexibleSpaceBarSettings>();
    if (!(settings?.isScrolledUnder ?? false)) return const SizedBox.shrink();
    return const GlassSurface(edge: true, child: SizedBox.expand());
  }
}

/// A pinned [SliverAppBar] with a title that is large while expanded, and glass
/// once content scrolls under it. [SliverAppBar.large] can't be used, as it
/// draws its title in the slot the glass needs.
class GlassLargeSliverAppBar extends StatelessWidget {
  final Widget title;
  final List<Widget>? actions;

  const GlassLargeSliverAppBar({super.key, required this.title, this.actions});

  // The default leading width, and the width of an icon button action.
  static const double _leadingWidth = 72.0;
  static const double _actionWidth = 48.0;

  @override
  Widget build(BuildContext context) {
    final canPop = ModalRoute.canPopOf(context) ?? false;
    final actionsWidth =
        (actions?.length ?? 0) * _actionWidth +
        2 * LayoutConstants.smallPadding;

    return SliverAppBar(
      pinned: true,
      expandedHeight: 112.0,
      actionsPadding: const EdgeInsets.symmetric(
        horizontal: LayoutConstants.smallPadding,
      ),
      actions: actions,
      flexibleSpace: Stack(
        fit: StackFit.expand,
        children: [
          const GlassSliverBackground(),
          FlexibleSpaceBar(
            centerTitle: false,
            titlePadding: EdgeInsetsDirectional.only(
              start: canPop ? _leadingWidth : LayoutConstants.mediumPadding,
              end: LayoutConstants.mediumPadding + actionsWidth,
              bottom: LayoutConstants.mediumPadding,
            ),
            title: DefaultTextStyle.merge(
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              child: title,
            ),
          ),
        ],
      ),
    );
  }
}
