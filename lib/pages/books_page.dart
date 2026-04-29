import 'package:flutter/material.dart';

import '../models/book_model.dart';
import '../services/app_logger.dart';
import '../services/book_repository.dart';
import '../widgets/book_form_dialog.dart';
import '../widgets/book_tile.dart';

class BooksPage extends StatefulWidget {
  final BookRepository repository;

  const BooksPage({
    super.key,
    required this.repository,
  });

  @override
  State<BooksPage> createState() => _BooksPageState();
}

class _BooksPageState extends State<BooksPage> {
  bool _loadingInitialData = true;
  String? _initialErrorMessage;

  @override
  void initState() {
    super.initState();
    AppLogger.info('BooksPage abierta');
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    setState(() {
      _loadingInitialData = true;
      _initialErrorMessage = null;
    });

    try {
      await widget.repository.loadInitialData();
    } catch (error, stackTrace) {
      AppLogger.error(
        'Error cargando datos iniciales',
        error: error,
        stackTrace: stackTrace,
      );
      _initialErrorMessage =
          'No se pudieron cargar los datos iniciales. Intenta nuevamente.';
    } finally {
      if (!mounted) return;
      setState(() {
        _loadingInitialData = false;
      });
    }
  }

  Future<void> _openCreateDialog() async {
    final result = await showDialog<BookFormResult>(
      context: context,
      builder: (_) => const BookFormDialog(),
    );

    if (result == null) return;

    try {
      await widget.repository.addBook(
        title: result.title,
        author: result.author,
        year: result.year,
        pages: result.pages,
      );
      _showMessage('Libro agregado correctamente.');
    } catch (error, stackTrace) {
      AppLogger.error(
        'Error creando libro',
        error: error,
        stackTrace: stackTrace,
      );
      _showMessage('No se pudo agregar el libro.');
    }
  }

  Future<void> _toggleRead(BookModel book) async {
    try {
      await widget.repository.toggleRead(book);
    } catch (error, stackTrace) {
      AppLogger.error(
        'Error cambiando estado de lectura',
        error: error,
        stackTrace: stackTrace,
      );
      _showMessage('No se pudo actualizar el libro.');
    }
  }

  Future<void> _changeRating(BookModel book, int rating) async {
    try {
      await widget.repository.updateRating(book, rating);
    } catch (error, stackTrace) {
      AppLogger.error(
        'Error actualizando calificación',
        error: error,
        stackTrace: stackTrace,
      );
      _showMessage('No se pudo actualizar la calificación.');
    }
  }

  Future<void> _refreshFromRemote() async {
    try {
      await widget.repository.refreshFromRemote();
      _showMessage('Datos actualizados desde Firebase.');
    } catch (error, stackTrace) {
      AppLogger.error(
        'Error actualizando desde Firebase',
        error: error,
        stackTrace: stackTrace,
      );
      _showMessage('No se pudieron actualizar los datos.');
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loadingInitialData) {
      return Scaffold(
        appBar: AppBar(title: const Text('Mi Biblioteca')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_initialErrorMessage != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Mi Biblioteca')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 56),
                const SizedBox(height: 12),
                Text(
                  _initialErrorMessage!,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _loadInitialData,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Reintentar'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Biblioteca'),
        actions: [
          IconButton(
            tooltip: 'Actualizar desde Firebase',
            onPressed: _refreshFromRemote,
            icon: const Icon(Icons.cloud_download_outlined),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateDialog,
        icon: const Icon(Icons.add),
        label: const Text('Nuevo libro'),
      ),
      body: StreamBuilder<List<BookModel>>(
        stream: widget.repository.watchBooks(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            AppLogger.error(
              'Error en StreamBuilder de libros',
              error: snapshot.error,
              stackTrace: snapshot.stackTrace,
            );
            return const Center(
              child: Text('No se pudieron cargar los libros locales.'),
            );
          }

          final books = snapshot.data ?? [];

          if (books.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.library_books_outlined, size: 56),
                    const SizedBox(height: 12),
                    const Text(
                      'Tu biblioteca está vacía.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _openCreateDialog,
                      icon: const Icon(Icons.add),
                      label: const Text('Agregar primer libro'),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            itemCount: books.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final book = books[index];
              return BookTile(
                book: book,
                onToggleRead: () => _toggleRead(book),
                onRatingChanged: (rating) => _changeRating(book, rating),
              );
            },
          );
        },
      ),
    );
  }
}
