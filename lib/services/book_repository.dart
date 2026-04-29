import '../data/app_database.dart';
import '../models/book_model.dart';
import 'app_logger.dart';
import 'book_remote_service.dart';

class BookRepository {
  final AppDatabase localDb;
  final BookRemoteService remoteService;

  BookRepository({
    required this.localDb,
    required this.remoteService,
  });

  Stream<List<BookModel>> watchBooks() {
    AppLogger.debug('Escuchando libros desde Drift');
    return localDb.watchBooks();
  }

  Future<void> loadInitialData() async {
    AppLogger.info('Cargando datos iniciales');

    await refreshFromRemote();
    await syncPendingBooks();
  }

  Future<void> addBook({
    required String title,
    required String author,
    required int year,
    required int pages,
  }) async {
    AppLogger.info('Creando libro local');

    final localBook = BookModel(
      title: title,
      author: author,
      year: year,
      pages: pages,
      rating: 0,
      read: false,
      updatedAt: DateTime.now(),
      pendingSync: true,
    );

    final insertedBook = await localDb.insertBook(localBook);

    AppLogger.info('Libro creado localmente con id: ${insertedBook.id}');

    try {
      await remoteService.upsertBook(insertedBook);

      if (insertedBook.id != null) {
        await localDb.markAsSynced(insertedBook.id!);
        AppLogger.info('Libro sincronizado: ${insertedBook.id}');
      }
    } catch (error, stackTrace) {
      AppLogger.warning(
        'El libro quedó local, pendiente de sincronización',
      );
      AppLogger.error(
        'Error sincronizando nuevo libro con Firebase',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> toggleRead(BookModel book) async {
    if (book.id == null) return;

    AppLogger.info('Cambiando estado de lectura del libro: ${book.id}');

    await localDb.toggleRead(
      id: book.id!,
      read: !book.read,
    );

    try {
      final updatedBook = book.copyWith(
        read: !book.read,
        updatedAt: DateTime.now(),
        pendingSync: true,
      );

      await remoteService.upsertBook(updatedBook);
      await localDb.markAsSynced(book.id!);

      AppLogger.info('Estado de lectura sincronizado: ${book.id}');
    } catch (error, stackTrace) {
      AppLogger.warning('Cambio quedó pendiente de sincronización');
      AppLogger.error(
        'Error sincronizando cambio de lectura',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> updateRating(BookModel book, int newRating) async {
    if (book.id == null) return;

    AppLogger.info('Actualizando calificación del libro: ${book.id}');

    await localDb.updateRating(
      id: book.id!,
      rating: newRating,
    );

    try {
      final updatedBook = book.copyWith(
        rating: newRating,
        updatedAt: DateTime.now(),
        pendingSync: true,
      );

      await remoteService.upsertBook(updatedBook);
      await localDb.markAsSynced(book.id!);

      AppLogger.info('Calificación sincronizada: ${book.id}');
    } catch (error, stackTrace) {
      AppLogger.warning('Calificación quedó pendiente de sincronización');
      AppLogger.error(
        'Error sincronizando calificación',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> refreshFromRemote() async {
    AppLogger.info('Refrescando libros desde Firebase');

    try {
      final remoteBooks = await remoteService.fetchBooks();

      for (final book in remoteBooks) {
        await localDb.upsertFromRemote(book);
      }

      AppLogger.info(
        'Refresco finalizado. Libros procesados: ${remoteBooks.length}',
      );
    } catch (error, stackTrace) {
      AppLogger.error(
        'Error obteniendo libros desde Firebase',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> syncPendingBooks() async {
    AppLogger.info('Sincronizando libros pendientes');

    final pendingBooks = await localDb.getPendingBooks();

    AppLogger.info('Libros pendientes: ${pendingBooks.length}');

    for (final book in pendingBooks) {
      try {
        await remoteService.upsertBook(book);

        if (book.id != null) {
          await localDb.markAsSynced(book.id!);
          AppLogger.info('Libro sincronizado: ${book.id}');
        }
      } catch (error, stackTrace) {
        AppLogger.error(
          'Error sincronizando libro pendiente: ${book.id}',
          error: error,
          stackTrace: stackTrace,
        );
      }
    }
  }
}
