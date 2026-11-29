import 'package:material_ui/material_ui.dart';

/// The rounded decoration of a `flutter_context_menu` menu, taken from the
/// popup menu theme so it is translucent, opaque or outlined like the other
/// menus. The package can't blur, so this is styling only.
BoxDecoration koverMenuDecoration(BuildContext context) {
  final theme = Theme.of(context);
  final shape = theme.popupMenuTheme.shape;
  final side = shape is RoundedRectangleBorder ? shape.side : BorderSide.none;

  return BoxDecoration(
    color: theme.popupMenuTheme.color ?? theme.colorScheme.surfaceContainerHigh,
    borderRadius: const BorderRadius.all(Radius.circular(16.0)),
    border: side == BorderSide.none ? null : Border.fromBorderSide(side),
    boxShadow: [
      BoxShadow(
        color: theme.colorScheme.shadow.withValues(alpha: 0.2),
        blurRadius: 16.0,
        offset: const Offset(0, 4),
      ),
    ],
  );
}
