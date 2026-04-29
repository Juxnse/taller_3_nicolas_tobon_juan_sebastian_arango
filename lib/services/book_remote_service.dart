import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/book_model.dart';
import 'app_logger.dart';

class BookRemoteService {
  static const String _collectionName = 'biblioteca_nicolas_juansebastian';

  final CollectionReference<Map<String, dynamic>> _booksRef =
      FirebaseFirestore.instance.collection(_collectionName);

  Future<void> upsertBook(BookModel book) async {
    if (book.id == null) {
      AppLogger.warning(
        'No se puede sincronizar un libro sin id local',
      );
      return;
    }

    AppLogger.debug('Guardando libro en Firebase: ${book.id}');

    try {
      await _booksRef.doc(book.id.toString()).set(book.toFirestore());

      AppLogger.info('Libro guardado en Firebase: ${book.id}');
    } on FirebaseException catch (error, stackTrace) {
      AppLogger.error(
        'FirebaseException guardando libro remoto',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    } on SocketException catch (error, stackTrace) {
      AppLogger.error(
        'Error de red guardando libro remoto',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    } catch (error, stackTrace) {
      AppLogger.error(
        'Error inesperado guardando libro remoto',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  Future<List<BookModel>> fetchBooks() async {
    AppLogger.debug('Consultando libros desde Firebase');

    try {
      final snapshot = await _booksRef.get();

      AppLogger.info(
        'Libros obtenidos desde Firebase: ${snapshot.docs.length}',
      );

      return snapshot.docs
          .map((doc) {
            final id = int.tryParse(doc.id);
            if (id == null) {
              AppLogger.warning(
                'Documento ignorado: id no numérico (${doc.id})',
              );
              return null;
            }
            return BookModel.fromFirestore(doc.data(), id: id);
          })
          .whereType<BookModel>()
          .toList();
    } on FirebaseException catch (error, stackTrace) {
      AppLogger.error(
        'FirebaseException consultando libros remotos',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    } on SocketException catch (error, stackTrace) {
      AppLogger.error(
        'Error de red consultando libros remotos',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    } catch (error, stackTrace) {
      AppLogger.error(
        'Error inesperado consultando libros remotos',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }
}
