import 'package:flutter/material.dart';

import '../services/app_logger.dart';

class BookFormResult {
  final String title;
  final String author;
  final int year;
  final int pages;

  const BookFormResult({
    required this.title,
    required this.author,
    required this.year,
    required this.pages,
  });
}

class BookFormDialog extends StatefulWidget {
  const BookFormDialog({super.key});

  @override
  State<BookFormDialog> createState() => _BookFormDialogState();
}

class _BookFormDialogState extends State<BookFormDialog> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _authorController = TextEditingController();
  final TextEditingController _yearController = TextEditingController();
  final TextEditingController _pagesController = TextEditingController();

  String? _formError;

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _yearController.dispose();
    _pagesController.dispose();
    super.dispose();
  }

  void _save() {
    final title = _titleController.text.trim();
    final author = _authorController.text.trim();
    final yearText = _yearController.text.trim();
    final pagesText = _pagesController.text.trim();

    AppLogger.debug('Validando formulario de libro');

    if (title.isEmpty || author.isEmpty) {
      setState(() {
        _formError = 'Título y autor son obligatorios.';
      });
      return;
    }

    final year = int.tryParse(yearText);
    final pages = int.tryParse(pagesText);

    if (year == null || pages == null) {
      setState(() {
        _formError = 'Año y páginas deben ser números válidos.';
      });
      return;
    }

    Navigator.of(context).pop(
      BookFormResult(
        title: title,
        author: author,
        year: year,
        pages: pages,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nuevo libro'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Título'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _authorController,
              decoration: const InputDecoration(labelText: 'Autor'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _yearController,
              decoration: const InputDecoration(labelText: 'Año'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _pagesController,
              decoration: const InputDecoration(labelText: 'Páginas'),
              keyboardType: TextInputType.number,
            ),
            if (_formError != null) ...[
              const SizedBox(height: 12),
              Text(
                _formError!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _save,
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}
