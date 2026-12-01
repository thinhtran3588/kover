import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kover/database/app_database.dart';

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
  });

  tearDown(() async {
    await database.close();
  });

  Future<void> insertProgress({
    required int chapterId,
    required int seriesId,
    required int pagesRead,
    required DateTime lastModified,
  }) async {
    await database
        .into(database.readingProgress)
        .insert(
          ReadingProgressCompanion.insert(
            chapterId: Value(chapterId),
            volumeId: 0,
            seriesId: seriesId,
            libraryId: 1,
            pagesRead: Value(pagesRead),
            lastModified: Value(lastModified),
          ),
        );
  }

  group('watchLastRead', () {
    test('is null without progress', () async {
      expect(await database.readerDao.watchLastRead().first, isNull);
    });

    test('returns the newest started entry', () async {
      await insertProgress(
        chapterId: 1,
        seriesId: 10,
        pagesRead: 3,
        lastModified: DateTime(2026, 1, 1),
      );
      await insertProgress(
        chapterId: 2,
        seriesId: 20,
        pagesRead: 1,
        lastModified: DateTime(2026, 1, 2),
      );
      // Newer, but never started.
      await insertProgress(
        chapterId: 3,
        seriesId: 30,
        pagesRead: 0,
        lastModified: DateTime(2026, 1, 3),
      );

      expect(
        await database.readerDao.watchLastRead().first,
        (20, DateTime(2026, 1, 2)),
      );
    });
  });
}
