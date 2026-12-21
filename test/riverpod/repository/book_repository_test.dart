import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kover/database/app_database.dart';
import 'package:kover/database/dao/book_dao.dart';
import 'package:kover/riverpod/repository/book_repository.dart';
import 'package:kover/sync/book_sync_operations.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

@GenerateNiceMocks([
  MockSpec<AppDatabase>(),
  MockSpec<BookDao>(),
  MockSpec<BookSyncOperations>(),
])
import 'book_repository_test.mocks.dart';

BookChaptersTableCompanion _entry(int chapterId) => BookChaptersTableCompanion(
  chapterId: Value(chapterId),
  title: Value('Chapter $chapterId'),
  page: const Value(0),
  parentPage: const Value(null),
);

void main() {
  late MockAppDatabase mockDb;
  late MockBookDao mockBookDao;
  late MockBookSyncOperations mockClient;
  late BookRepository repo;

  setUp(() {
    mockDb = MockAppDatabase();
    mockBookDao = MockBookDao();
    mockClient = MockBookSyncOperations();

    when(mockDb.bookDao).thenReturn(mockBookDao);
    repo = BookRepository(mockDb, mockClient);
  });

  group('fetchMissingChaptersTocs', () {
    test('skips a chapter whose TOC fails and syncs the rest', () async {
      when(mockBookDao.getMissingTocChapterIds())
          .thenAnswer((_) async => [1, 2, 3]);
      when(mockClient.getBookChapters(1)).thenAnswer((_) async => [_entry(1)]);
      when(mockClient.getBookChapters(2))
          .thenThrow(Exception('Failed to load book chapters: broken NCX'));
      when(mockClient.getBookChapters(3)).thenAnswer((_) async => [_entry(3)]);

      await repo.fetchMissingChaptersTocs();

      final upserted =
          verify(mockBookDao.upsertTocBatch(captureAny)).captured.single
              as Iterable<BookChaptersTableCompanion>;
      expect(upserted.map((e) => e.chapterId.value), [1, 3]);
    });

    test('does not retry a failed chapter in the same session', () async {
      when(mockBookDao.getMissingTocChapterIds()).thenAnswer((_) async => [2]);
      when(mockClient.getBookChapters(2))
          .thenThrow(Exception('Failed to load book chapters: broken NCX'));

      await repo.fetchMissingChaptersTocs();
      await repo.fetchMissingChaptersTocs();

      verify(mockClient.getBookChapters(2)).called(1);
      verifyNever(mockBookDao.upsertTocBatch(any));
    });
  });
}
