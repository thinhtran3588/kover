import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:kover/riverpod/providers/theme.dart' hide Theme;
import 'package:kover/widgets/glass/glass_app_bar.dart';
import 'package:kover/widgets/glass/glass_dialog.dart';
import 'package:kover/widgets/glass/glass_route_group.dart';
import 'package:kover/widgets/glass/glass_sheet.dart';
import 'package:kover/widgets/glass/glass_surface.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pump(
    WidgetTester tester, {
    ThemeModel model = const ThemeModel(),
    bool highContrast = false,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [themeProvider.overrideWithBuild((_, _) async => model)],
        child: MediaQuery(
          data: MediaQueryData(highContrast: highContrast),
          child: const MaterialApp(
            home: Scaffold(body: GlassSurface(child: Text('x'))),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('blurs the backdrop by default', (tester) async {
    await pump(tester);
    expect(find.byType(BackdropFilter), findsOneWidget);
  });

  for (final reduced in [false, true]) {
    testWidgets('gives its content a Material to paint ink on '
        '(reduced: $reduced)', (tester) async {
      await pump(tester, model: ThemeModel(reduceTransparency: reduced));
      final material = find.ancestor(
        of: find.text('x'),
        matching: find.byWidgetPredicate(
          (w) => w is Material && w.type == MaterialType.transparency,
        ),
      );
      expect(material, findsOneWidget);
    });
  }

  testWidgets('is solid when transparency is reduced', (tester) async {
    await pump(tester, model: const ThemeModel(reduceTransparency: true));
    expect(find.byType(BackdropFilter), findsNothing);
    expect(find.text('x'), findsOneWidget);
  });

  testWidgets('is solid in high contrast', (tester) async {
    await pump(tester, highContrast: true);
    expect(find.byType(BackdropFilter), findsNothing);
  });

  for (final reduced in [false, true]) {
    testWidgets(
      'the edge variant ${reduced ? 'is solid when reduced' : 'blurs'}',
      (
        tester,
      ) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              themeProvider.overrideWithBuild(
                (_, _) async => ThemeModel(reduceTransparency: reduced),
              ),
            ],
            child: const MaterialApp(
              home: Scaffold(
                body: GlassSurface(edge: true, child: SizedBox.expand()),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(BackdropFilter), reduced ? findsNothing : findsOne);
      },
    );
  }

  testWidgets('shares a group with other glass layers', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          themeProvider.overrideWithBuild((_, _) async => const ThemeModel()),
        ],
        child: const MaterialApp(
          home: GlassBackdropGroup(
            child: Column(
              children: [
                GlassSurface(child: Text('a')),
                GlassSurface(edge: true, child: Text('b')),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(BackdropFilter), findsNWidgets(2));
  });

  testWidgets('the sheet helper shows one blurred sheet', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          themeProvider.overrideWithBuild((_, _) async => const ThemeModel()),
        ],
        child: MaterialApp(
          home: Consumer(
            builder: (context, ref, _) => TextButton(
              onPressed: () => showGlassBottomSheet<void>(
                context: context,
                ref: ref,
                builder: (_) => const Text('sheet'),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('sheet'), findsOneWidget);
    expect(find.byType(BackdropFilter), findsOneWidget);
  });

  testWidgets('the dialog helper shows one blurred dialog', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          themeProvider.overrideWithBuild((_, _) async => const ThemeModel()),
        ],
        child: MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => showGlassDialog<void>(
                context: context,
                builder: (_) => const GlassDialog(
                  title: Text('title'),
                  content: Text('content'),
                  actions: [Text('ok')],
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('title'), findsOneWidget);
    expect(find.text('content'), findsOneWidget);
    expect(find.byType(BackdropFilter), findsOneWidget);
  });

  testWidgets('the tab app bar turns to glass once scrolled under', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          themeProvider.overrideWithBuild((_, _) async => const ThemeModel()),
        ],
        child: MaterialApp(
          home: DefaultTabController(
            length: 1,
            child: Scaffold(
              extendBodyBehindAppBar: true,
              appBar: AppBar(
                flexibleSpace: const GlassScrolledUnderBackground(),
              ),
              body: TabBarView(
                children: [
                  ListView(
                    children: [
                      for (var i = 0; i < 50; i++) Text('row $i'),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(BackdropFilter), findsNothing);

    await tester.drag(find.byType(ListView), const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(find.byType(BackdropFilter), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(find.byType(BackdropFilter), findsNothing);
  });
}
