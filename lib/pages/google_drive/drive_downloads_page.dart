import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:kover/generated/l10n/app_localizations.dart';
import 'package:kover/riverpod/providers/google_drive.dart';
import 'package:kover/utils/constants/kover_icons.dart';
import 'package:kover/utils/constants/layout_constants.dart';
import 'package:kover/widgets/glass/glass_app_bar.dart';
import 'package:kover/widgets/lists/cover_list_entry.dart';
import 'package:kover/widgets/util/sliver_adaptive_padding.dart';
import 'package:kover/widgets/util/sliver_bottom_padding.dart';
import 'package:material_ui/material_ui.dart';

/// The Google Drive downloads in flight or failed. Downloaded books are listed
/// in the Google Drive tab of the library.
class DriveDownloadsPage extends ConsumerWidget {
  const DriveDownloadsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final downloads = ref.watch(driveDownloadsProvider);
    final notifier = ref.read(driveDownloadsProvider.notifier);
    final hasFailed = downloads.values.any((s) => s is DriveDownloadFailed);
    final empty = downloads.isEmpty;

    return Scaffold(
      body: CustomScrollView(
        physics: empty ? const NeverScrollableScrollPhysics() : null,
        slivers: [
          GlassLargeSliverAppBar(
            title: Text(l.downloadQueue),
            actions: [
              if (hasFailed)
                TextButton(
                  onPressed: () {
                    for (final id in downloads.keys) {
                      notifier.retry(id);
                    }
                  },
                  child: Text(l.retryAll),
                ),
              if (downloads.isNotEmpty)
                TextButton(
                  onPressed: notifier.cancelAll,
                  child: Text(l.cancelAll),
                ),
            ],
          ),
          if (empty)
            SliverFillRemaining(
              child: Center(child: Text(l.noDownloadsInQueue)),
            )
          else
            SliverSafeArea(
              top: false,
              bottom: false,
              sliver: SliverAdaptivePadding(
                sliver: SliverList.list(
                  children: [
                    for (final state in downloads.values) ...[
                      _DownloadEntry(state: state),
                      const SizedBox(height: LayoutConstants.listSpacing),
                    ],
                  ],
                ),
              ),
            ),
          const SliverBottomPadding(),
        ],
      ),
    );
  }
}

class _DownloadEntry extends ConsumerWidget {
  final DriveDownloadState state;

  const _DownloadEntry({required this.state});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final notifier = ref.read(driveDownloadsProvider.notifier);
    final (item, progress, failed) = switch (state) {
      DriveDownloading(:final item, :final progress) => (item, progress, false),
      DriveDownloadFailed(:final item) => (item, null, true),
    };

    return CoverListEntry(
      cover: const AspectRatio(
        aspectRatio: 1,
        child: Icon(KoverIcons.unknownFormat),
      ),
      title: item.name,
      subtitle: failed ? l.downloadFailed : null,
      progress: progress,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (failed)
            IconButton(
              tooltip: l.retry,
              onPressed: () => notifier.retry(item.id),
              icon: const Icon(KoverIcons.retry),
            ),
          IconButton(
            tooltip: l.cancel,
            onPressed: () => notifier.cancel(item.id),
            icon: const Icon(KoverIcons.cancel),
          ),
        ],
      ),
    );
  }
}
