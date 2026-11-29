import 'package:flutter_test/flutter_test.dart';
import 'package:kover/riverpod/providers/theme.dart' hide Theme;
import 'package:kover/widgets/glass/glass_route_group.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  double dialogAlpha(ThemeModel model) =>
      model.lightTheme.dialogTheme.backgroundColor!.a;

  test('uses capsule controls and rounded cards', () {
    final theme = const ThemeModel().lightTheme;

    expect(theme.chipTheme.shape, isA<StadiumBorder>());
    expect(theme.floatingActionButtonTheme.shape, isA<StadiumBorder>());
    expect(theme.segmentedButtonTheme.style?.shape, isNull);
    expect(theme.appBarTheme.backgroundColor, Colors.transparent);
  });

  test('floating surfaces are translucent by default', () {
    expect(dialogAlpha(const ThemeModel()), lessThan(1.0));
  });

  test('floating surfaces are opaque when it must be solid', () {
    expect(dialogAlpha(const ThemeModel(outlined: true)), 1.0);
    expect(dialogAlpha(const ThemeModel(reduceTransparency: true)), 1.0);
    expect(
      const ThemeModel(mode: KoverThemeMode.black)
          .blackTheme
          .dialogTheme
          .backgroundColor!
          .a,
      1.0,
    );
  });

  test('every platform transition is wrapped in a backdrop group', () {
    for (final model in const [
      ThemeModel(),
      ThemeModel(reduceAnimations: true),
    ]) {
      for (final theme in [model.lightTheme, model.darkTheme]) {
        expect(
          theme.pageTransitionsTheme.builders.values,
          everyElement(isA<GlassRouteTransitionsBuilder>()),
        );
      }
    }
  });
}
