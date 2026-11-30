import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:kover/generated/l10n/app_localizations.dart';
import 'package:kover/models/drive_item_model.dart';
import 'package:kover/pages/google_drive/drive_downloads_page.dart';
import 'package:kover/riverpod/providers/google_drive.dart';
import 'package:kover/riverpod/providers/theme.dart' hide Theme;
import 'package:kover/utils/constants/kover_icons.dart';
import 'package:material_ui/material_ui.dart';

const _running = DriveItemModel(id: 'a', name: 'Running.epub', isFolder: false);
const _broken = DriveItemModel(id: 'b', name: 'Broken.epub', isFolder: false);

class _FakeDownloads extends DriveDownloads {
  final Map<String, DriveDownloadState> initial;

  _FakeDownloads(this.initial);

  @override
  Map<String, DriveDownloadState> build() => initial;
}

void main() {
  Future<void> pumpPage(
    WidgetTester tester, {
    Map<String, DriveDownloadState> downloads = const {},
  }) async {
    tester.view.physicalSize = const Size(600, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          driveDownloadsProvider.overrideWith(() => _FakeDownloads(downloads)),
          themeProvider.overrideWithBuild(
            (_, _) async => const ThemeModel(reduceAnimations: true),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: DriveDownloadsPage(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('shows an empty state without downloads', (tester) async {
    await pumpPage(tester);

    expect(find.text('No downloads in queue'), findsOneWidget);
  });

  testWidgets('lists the running and failed downloads', (tester) async {
    await pumpPage(
      tester,
      downloads: {
        'a': const .downloading(_running, 0.5),
        'b': const .failed(_broken, 'boom'),
      },
    );

    expect(find.text('Download Queue'), findsOneWidget);
    expect(find.text('Running.epub'), findsOneWidget);
    expect(find.text('Broken.epub'), findsOneWidget);
    expect(find.text('Download failed'), findsOneWidget);
    expect(find.byIcon(KoverIcons.retry), findsOneWidget);
    expect(find.text('Retry All'), findsOneWidget);
    expect(find.text('Cancel All'), findsOneWidget);
  });

  testWidgets('cancel all clears the downloads', (tester) async {
    await pumpPage(
      tester,
      downloads: {'b': const .failed(_broken, 'boom')},
    );

    await tester.tap(find.text('Cancel All'));
    await tester.pump();

    expect(find.text('Broken.epub'), findsNothing);
    expect(find.text('No downloads in queue'), findsOneWidget);
  });
}
