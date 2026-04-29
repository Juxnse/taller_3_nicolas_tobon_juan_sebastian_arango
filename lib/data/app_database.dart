import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

import '../models/book_model.dart';

part 'app_database.g.dart';

class Books extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get author => text()();
  IntColumn get year => integer()();
  IntColumn get pages => integer()();
  IntColumn get rating => integer().withDefault(const Constant(0))();
  BoolColumn get read => boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAt => dateTime()();
  BoolColumn get pendingSync => boolean().withDefault(const Constant(true))();
}

@DriftDatabase(tables: [Books])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  static QueryExecutor _openConnection() {
    return driftDatabase(
      name: 'my_library_db',
      native: const DriftNativeOptions(
        databaseDirectory: getApplicationSupportDirectory,
      ),
      web: DriftWebOptions(
        sqlite3Wasm: Uri.parse('sqlite3.wasm'),
        driftWorker: Uri.parse('drift_worker.dart.js'),
      ),
    );
  }

  BookModel _mapBookToModel(Book row) {
    return BookModel(
      id: row.id,
      title: row.title,
      author: row.author,
      year: row.year,
      pages: row.pages,
      rating: row.rating,
      read: row.read,
      updatedAt: row.updatedAt,
      pendingSync: row.pendingSync,
    );
  }

  Stream<List<BookModel>> watchBooks() {
    final query = select(books)
      ..orderBy([
        (b) => OrderingTerm.desc(b.updatedAt),
      ]);

    return query.watch().map(
      (rows) => rows.map(_mapBookToModel).toList(),
    );
  }

  Future<List<BookModel>> getAllBooks() async {
    final rows = await select(books).get();
    return rows.map(_mapBookToModel).toList();
  }

  Future<BookModel> insertBook(BookModel book) async {
    final insertedId = await into(books).insert(
      BooksCompanion.insert(
        title: book.title,
        author: book.author,
        year: book.year,
        pages: book.pages,
        rating: Value(book.rating),
        read: Value(book.read),
        updatedAt: book.updatedAt,
        pendingSync: Value(book.pendingSync),
      ),
    );

    return book.copyWith(id: insertedId);
  }

  Future<void> updateBook(BookModel book) async {
    if (book.id == null) return;

    await update(books).replace(
      Book(
        id: book.id!,
        title: book.title,
        author: book.author,
        year: book.year,
        pages: book.pages,
        rating: book.rating,
        read: book.read,
        updatedAt: book.updatedAt,
        pendingSync: book.pendingSync,
      ),
    );
  }

  Future<void> toggleRead({
    required int id,
    required bool read,
  }) async {
    await (update(books)..where((b) => b.id.equals(id))).write(
      BooksCompanion(
        read: Value(read),
        updatedAt: Value(DateTime.now()),
        pendingSync: const Value(true),
      ),
    );
  }

  Future<void> updateRating({
    required int id,
    required int rating,
  }) async {
    await (update(books)..where((b) => b.id.equals(id))).write(
      BooksCompanion(
        rating: Value(rating),
        updatedAt: Value(DateTime.now()),
        pendingSync: const Value(true),
      ),
    );
  }

  Future<List<BookModel>> getPendingBooks() async {
    final rows = await (select(books)..where((b) => b.pendingSync.equals(true))).get();
    return rows.map(_mapBookToModel).toList();
  }

  Future<void> markAsSynced(int id) async {
    await (update(books)..where((b) => b.id.equals(id))).write(
      const BooksCompanion(
        pendingSync: Value(false),
      ),
    );
  }

  Future<void> upsertFromRemote(BookModel book) async {
    if (book.id == null) return;

    final localBook =
        await (select(books)..where((b) => b.id.equals(book.id!)))
            .getSingleOrNull();

    if (localBook != null && localBook.pendingSync) {
      return;
    }

    await into(books).insertOnConflictUpdate(
      BooksCompanion(
        id: Value(book.id!),
        title: Value(book.title),
        author: Value(book.author),
        year: Value(book.year),
        pages: Value(book.pages),
        rating: Value(book.rating),
        read: Value(book.read),
        updatedAt: Value(book.updatedAt),
        pendingSync: const Value(false),
      ),
    );
  }
}
