import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:kover/generated/l10n/app_localizations.dart';
import 'package:kover/riverpod/providers/settings/oneoffs.dart';
import 'package:kover/riverpod/providers/theme.dart' hide Theme;
import 'package:kover/widgets/util/breakpoints.dart';
import 'package:kover/widgets/util/navigator_container.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pumpShell(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    StatefulShellBranch branch(String path) => StatefulShellBranch(
      routes: [GoRoute(path: path, builder: (_, _) => Text(path))],
    );

    final router = GoRouter(
      initialLocation: '/library',
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (_, _, shell) => NavigatorContainer(navigationShell: shell),
          branches: [
            branch('/library'),
            branch('/favorites'),
            branch('/settings'),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          oneOffsProvider.overrideWithBuild(
            (_, _) async => const OneOffsState(
              onboardingShown: true,
              monitoringOptOutPopupShown: true,
            ),
          ),
          themeProvider.overrideWithBuild(
            (_, _) async => const ThemeModel(reduceAnimations: true),
          ),
        ],
        // Mirror the app root so width-based breakpoints are live too.
        child: BreakpointsWatcher(
          child: MaterialApp.router(
            routerConfig: router,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  void expectRail(WidgetTester tester, {required bool rail}) {
    expect(find.byType(NavigationRail), rail ? findsOneWidget : findsNothing);
    expect(find.byType(NavigationBar), rail ? findsNothing : findsOneWidget);
  }

  group('NavigatorContainer layout', () {
    final cases = <String, (Size, bool)>{
      'portrait phone': (const Size(390, 844), false),
      'landscape phone': (const Size(844, 390), true),
      'landscape short tablet': (const Size(960, 540), true),
      'portrait tablet': (const Size(820, 1180), false),
      'landscape tall tablet': (const Size(1180, 820), false),
      'desktop window': (const Size(1920, 1080), false),
      'square-ish short window': (const Size(500, 500), false),
    };

    for (final MapEntry(key: name, value: (size, rail)) in cases.entries) {
      testWidgets('$name ${size.width}x${size.height} '
          '-> ${rail ? 'side rail' : 'bottom bar'}', (tester) async {
        await pumpShell(tester, size);
        expectRail(tester, rail: rail);
      });
    }

    testWidgets('bottom bar stays compact on wide screens', (tester) async {
      await pumpShell(tester, const Size(1920, 1080));
      final width = tester.getSize(find.byType(NavigationBar)).width;
      expect(width, lessThanOrEqualTo(600));
    });

    testWidgets('the side rail only shows the destinations', (tester) async {
      await pumpShell(tester, const Size(844, 390));
      expect(
        find.descendant(
          of: find.byType(NavigationRail),
          matching: find.byType(IconButton),
        ),
        findsNothing,
      );
    });

    testWidgets('switches when rotating a phone', (tester) async {
      await pumpShell(tester, const Size(390, 844));
      expectRail(tester, rail: false);

      tester.view.physicalSize = const Size(844, 390);
      await tester.pumpAndSettle();
      expectRail(tester, rail: true);
    });
  });
}
