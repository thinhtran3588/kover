import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:kover/generated/l10n/app_localizations.dart';
import 'package:kover/riverpod/providers/local_library.dart';
import 'package:kover/riverpod/providers/reader.dart';
import 'package:kover/riverpod/providers/router.dart';
import 'package:kover/riverpod/providers/tts/tts_engine.dart';
import 'package:kover/utils/constants/kover_icons.dart';
import 'package:kover/utils/constants/layout_constants.dart';
import 'package:kover/utils/extensions/int.dart';
import 'package:kover/widgets/cards/cover_image.dart';
import 'package:kover/widgets/details/detail_app_bar.dart';
import 'package:kover/widgets/glass/glass_surface.dart';
import 'package:kover/widgets/util/async_value.dart';
import 'package:material_ui/material_ui.dart';

/// A floating button resuming the book read most recently, with a shortcut to
/// read it aloud. Shows nothing until a book has been started.
class ResumeReadingButton extends ConsumerWidget {
  const ResumeReadingButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final book = ref.watch(lastReadBookProvider).value;
    if (book == null) return const SizedBox.shrink();

    final l = AppLocalizations.of(context);
    final isLocal = book.seriesId.isLocalBook;
    final enabled =
        isLocal ||
        (ref.watch(canReadSeriesProvider(book.seriesId)).value ?? false);

    void open({bool readAloud = false}) => ReaderRoute(
      seriesId: book.seriesId,
      chapterId: book.chapterId,
      readingListId: null,
      readAloud: readAloud,
    ).push(context);

    return GlassSurface(
      borderRadius: const BorderRadius.all(Radius.circular(28.0)),
      child: Padding(
        padding: const EdgeInsets.all(LayoutConstants.smallPadding),
        child: Column(
          mainAxisSize: .min,
          spacing: LayoutConstants.smallPadding,
          children: [
            Row(
              mainAxisSize: .min,
              children: [
                Tooltip(
                  message: '${l.continueReading}: ${book.title}',
                  child: InkWell(
                    borderRadius: BorderRadius.circular(
                      LayoutConstants.smallBorderRadius,
                    ),
                    onTap: enabled ? open : null,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(
                        LayoutConstants.smallBorderRadius,
                      ),
                      child: SizedBox.square(
                        dimension: 48,
                        child: ContinueButtonImage(
                          enabled: enabled,
                          image: isLocal
                              ? Async(
                                  asyncValue: ref.watch(
                                    localBookCoverProvider(
                                      book.seriesId.localBookId,
                                    ),
                                  ),
                                  data: (image) =>
                                      PlaceholderCoverImage(image: image),
                                  loading: () => const LoadingCover(),
                                )
                              : ChapterCoverImage(chapterId: book.chapterId),
                        ),
                      ),
                    ),
                  ),
                ),
                if (enabled && book.format == .epub && ttsSupported)
                  IconButton(
                    icon: const Icon(KoverIcons.readAloud),
                    tooltip: l.readAloud,
                    onPressed: () => open(readAloud: true),
                  ),
              ],
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 160),
              child: Text(
                book.title,
                maxLines: 1,
                overflow: .ellipsis,
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
