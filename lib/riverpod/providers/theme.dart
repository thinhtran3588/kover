import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:kover/riverpod/repository/storage_repository.dart';
import 'package:kover/utils/instant_transition_builder.dart';
import 'package:kover/utils/constants/layout_constants.dart';
import 'package:kover/utils/logging.dart';
import 'package:kover/widgets/glass/glass_route_group.dart';
import 'package:kover/utils/theme.dart';
import 'package:riverpod_annotation/experimental/json_persist.dart';
import 'package:riverpod_annotation/experimental/persist.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'theme.freezed.dart';
part 'theme.g.dart';

final CardThemeData cardThemeData = const CardThemeData();

final _theme = MaterialTheme(
  Typography.material2021().black,
);

final _lightBase = _theme.light();
final _darkBase = _theme.dark();

final _lightBorderSide = BorderSide(
  color: _lightBase.colorScheme.outline,
  width: 2.0,
);

final _darkBorderSide = BorderSide(
  color: _darkBase.colorScheme.outline,
  width: 2.0,
);

const _cardRadius = 20.0;

final _cardTheme = const CardThemeData(
  elevation: 0,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(_cardRadius)),
  ),
);
final _outlinedLightCardTheme = _cardTheme.copyWith(
  shape: RoundedRectangleBorder(
    side: _lightBorderSide,
    borderRadius: BorderRadius.circular(_cardRadius),
  ),
);

final _outlinedDarkCardTheme = _cardTheme.copyWith(
  shape: RoundedRectangleBorder(
    side: _darkBorderSide,
    borderRadius: BorderRadius.circular(_cardRadius),
  ),
);

final _progressIndicatorTheme = const ProgressIndicatorThemeData(
  strokeCap: .round,
);

final _navigationBarTheme = const NavigationBarThemeData(
  height: 64.0,
  backgroundColor: Colors.transparent,
  elevation: 0,
  surfaceTintColor: Colors.transparent,
  labelBehavior: .alwaysHide,
);

/// The liquid glass look shared by every theme: rounded capsule controls and
/// translucent floating surfaces. [translucent] is off for the outlined and
/// black themes and when transparency is reduced, which makes them opaque.
ThemeData _liquid(
  ThemeData base, {
  required bool translucent,
  bool outlined = false,
}) {
  final colors = base.colorScheme;
  final surface = translucent
      ? colors.surfaceContainerHigh.withValues(alpha: 0.92)
      : colors.surfaceContainerHigh;
  final scrim = colors.scrim.withValues(alpha: 0.3);
  const smaller = BorderRadius.all(
    Radius.circular(LayoutConstants.smallerBorderRadius),
  );
  const menuRadius = BorderRadius.all(
    Radius.circular(LayoutConstants.mediumBorderRadius),
  );
  final menuShape = RoundedRectangleBorder(
    borderRadius: menuRadius,
    side: outlined ? BorderSide(color: colors.outline) : BorderSide.none,
  );
  final fieldBorder = OutlineInputBorder(
    borderRadius: smaller,
    borderSide: BorderSide(color: colors.outlineVariant),
  );

  return base.copyWith(
    chipTheme: const ChipThemeData(shape: StadiumBorder()),
    inputDecorationTheme: InputDecorationTheme(
      border: fieldBorder,
      enabledBorder: fieldBorder,
      focusedBorder: OutlineInputBorder(
        borderRadius: smaller,
        borderSide: BorderSide(color: colors.primary, width: 2.0),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: smaller,
        borderSide: BorderSide(color: colors.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: smaller,
        borderSide: BorderSide(color: colors.error, width: 2.0),
      ),
      isDense: true,
    ),
    searchBarTheme: const SearchBarThemeData(
      elevation: WidgetStatePropertyAll(0),
      shape: WidgetStatePropertyAll(StadiumBorder()),
    ),
    tabBarTheme: TabBarThemeData(
      indicatorSize: .tab,
      dividerHeight: 0,
      // Clip the tap ripple to the same capsule as the indicator.
      splashBorderRadius: const BorderRadius.all(Radius.circular(100)),
      indicatorColor: colors.secondaryContainer,
      labelColor: colors.onSecondaryContainer,
      indicator: ShapeDecoration(
        color: colors.secondaryContainer,
        shape: const StadiumBorder(),
      ),
    ),
    appBarTheme: AppBarThemeData(
      // A transparent bar can't infer status bar icon brightness.
      systemOverlayStyle:
          (base.brightness == Brightness.dark
                  ? SystemUiOverlayStyle.light
                  : SystemUiOverlayStyle.dark)
              .copyWith(statusBarColor: Colors.transparent),
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      barrierColor: scrim,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      modalElevation: 0,
      modalBarrierColor: scrim,
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: menuShape,
    ),
    menuTheme: MenuThemeData(
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(surface),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        elevation: const WidgetStatePropertyAll(0),
        shape: WidgetStatePropertyAll(menuShape),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: .floating,
      backgroundColor: translucent
          ? colors.inverseSurface.withValues(alpha: 0.9)
          : colors.inverseSurface,
      elevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(_cardRadius)),
      ),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: translucent
            ? colors.inverseSurface.withValues(alpha: 0.9)
            : colors.inverseSurface,
        borderRadius: smaller,
      ),
    ),
    listTileTheme: const ListTileThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(
          Radius.circular(LayoutConstants.smallBorderRadius),
        ),
      ),
    ),
    navigationRailTheme: const NavigationRailThemeData(
      backgroundColor: Colors.transparent,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      shape: StadiumBorder(),
      elevation: 0,
      focusElevation: 0,
      hoverElevation: 0,
      highlightElevation: 0,
    ),
  );
}

final _reduceAnimationsPageTransitionsTheme = PageTransitionsTheme(
  builders: {
    for (final platform in TargetPlatform.values)
      platform: const InstantPageTransitionsBuilder(),
  },
);

enum KoverThemeMode {
  light,
  dark,
  black,
  system,
}

@freezed
sealed class ThemeModel with _$ThemeModel {
  const ThemeModel._();
  const factory ThemeModel({
    @Default(KoverThemeMode.system) KoverThemeMode mode,
    @Default(false) bool outlined,
    @Default(false) bool reduceAnimations,
    @Default(false) bool reduceTransparency,
  }) = _ThemeModel;

  factory ThemeModel.fromJson(Map<String, Object?> json) =>
      _$ThemeModelFromJson(json);

  ThemeData get _lightTheme => _lightBase.copyWith(
    cardTheme: _cardTheme,
    sliderTheme: SliderThemeData(
      inactiveTrackColor: _lightBase.colorScheme.onSurface.withAlpha(0x55),
      inactiveTickMarkColor: _lightBase.colorScheme.onSurface,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return _lightBase.colorScheme.surfaceContainer.withValues(
              alpha: 0.5,
            );
          }
          return null;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return _lightBase.colorScheme.onSurface.withValues(alpha: 0.5);
          }
          return null;
        }),
      ),
    ),
    progressIndicatorTheme: _progressIndicatorTheme,
    navigationBarTheme: _navigationBarTheme,
  );

  ThemeData get _outlinedLightTheme => _lightTheme.copyWith(
    cardTheme: _outlinedLightCardTheme,
  );

  /// Applies the liquid glass look and the glass page transitions to [theme].
  ThemeData _finish(ThemeData theme, {bool black = false}) {
    final liquid = _liquid(
      theme,
      translucent: !outlined && !reduceTransparency && !black,
      outlined: outlined,
    );
    return liquid.copyWith(
      pageTransitionsTheme: GlassRouteTransitionsBuilder.wrap(
        reduceAnimations
            ? _reduceAnimationsPageTransitionsTheme
            : liquid.pageTransitionsTheme,
      ),
    );
  }

  ThemeData get lightTheme =>
      _finish(outlined ? _outlinedLightTheme : _lightTheme);

  ThemeData get _darkTheme => _darkBase.copyWith(
    cardTheme: _cardTheme,
    sliderTheme: SliderThemeData(
      inactiveTrackColor: _darkBase.colorScheme.onSurface.withAlpha(0x55),
      inactiveTickMarkColor: _darkBase.colorScheme.onSurface,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return _darkBase.colorScheme.surfaceContainer.withValues(
              alpha: 0.5,
            );
          }
          return null;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return _darkBase.colorScheme.onSurface.withValues(alpha: 0.5);
          }
          return null;
        }),
      ),
    ),
    progressIndicatorTheme: _progressIndicatorTheme,
    navigationBarTheme: _navigationBarTheme,
  );

  ThemeData get _outlinedDarkTheme => _darkTheme.copyWith(
    cardTheme: _outlinedDarkCardTheme,
  );

  ThemeData get darkTheme {
    if (mode == .black) {
      return blackTheme;
    }

    return _finish(outlined ? _outlinedDarkTheme : _darkTheme);
  }

  ThemeData get sepiaTheme {
    final sepiaScheme = _lightTheme.colorScheme.copyWith(
      surface: const Color(0xFFF4ECD8),
      surfaceDim: const Color(0xFFBFA06A),
      surfaceContainer: const Color(0xFFBFA06A),
      onSurface: const Color(0xFF3B2F1B),
    );

    return _finish(
      _lightTheme.copyWith(
        colorScheme: sepiaScheme,
        scaffoldBackgroundColor: sepiaScheme.surface,
      ),
    );
  }

  ThemeData get blackTheme {
    final baseTheme = outlined ? _outlinedDarkTheme : _darkTheme;
    final blackScheme = baseTheme.colorScheme.copyWith(
      surface: const Color(0xff000000),
      surfaceDim: const Color(0xff000000),
      surfaceBright: const Color(0xff363a35),
      surfaceContainerLowest: const Color(0xff0b0f0b),
      surfaceContainerLow: const Color(0xff181d18),
      surfaceContainer: const Color(0xff1c211c),
      surfaceContainerHigh: const Color(0xff262b26),
      surfaceContainerHighest: const Color(0xff313631),
      onSurface: const Color(0xffdfe4dc),
      onSurfaceVariant: const Color(0xffc0c9c1),
      outline: const Color(0xff8a938c),
      outlineVariant: const Color(0xff404943),
    );
    return _finish(
      baseTheme.copyWith(
        colorScheme: blackScheme,
        scaffoldBackgroundColor: blackScheme.surface,
      ),
      black: true,
    );
  }

  ThemeData get theme {
    return switch (mode) {
      .light => lightTheme,
      .dark => darkTheme,
      .black => blackTheme,
      .system =>
        WidgetsBinding.instance.platformDispatcher.platformBrightness == .dark
            ? darkTheme
            : lightTheme,
    };
  }
}

@riverpod
@JsonPersist()
class Theme extends _$Theme {
  @override
  Future<ThemeModel> build() async {
    await persist(
      ref.watch(storageProvider.future),
      options: const StorageOptions(cacheTime: StorageCacheTime.unsafe_forever),
    ).future;

    return state.value ?? const ThemeModel();
  }

  Future<void> setMode(KoverThemeMode mode) async {
    final current = await future;

    state = AsyncData(current.copyWith(mode: mode));
    log.info(
      'set theme mode',
      attributes: {'value': mode},
    );
  }

  Future<void> setOutlined(bool value) async {
    final current = await future;

    state = AsyncData(current.copyWith(outlined: value));
    log.info(
      'set outlined theme',
      attributes: {'value': value},
    );
  }

  Future<void> setReduceAnimations(bool value) async {
    final current = await future;

    state = AsyncData(current.copyWith(reduceAnimations: value));
    log.info(
      'set reduce animations',
      attributes: {'value': value},
    );
  }

  Future<void> setReduceTransparency(bool value) async {
    final current = await future;

    state = AsyncData(current.copyWith(reduceTransparency: value));
    log.info(
      'set reduce transparency',
      attributes: {'value': value},
    );
  }

  void reset() {
    state = const AsyncData(ThemeModel());
    log.info('reset theme to default');
  }
}
